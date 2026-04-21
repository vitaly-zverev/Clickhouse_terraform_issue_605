# ══════════════════════════════════════════════════════════════════════════════
# locals.tf
# ══════════════════════════════════════════════════════════════════════════════

locals {
  cluster_name = var.cluster_name != "" ? var.cluster_name : "ch-${var.environment}"

  # yandex_mdb_clickhouse_cluster.environment принимает только:
  # "PRODUCTION" или "PRESTABLE" — не "dev"/"staging"
  yc_environment = var.environment == "production" ? "PRODUCTION" : "PRESTABLE"

  # ── Настройки ролей (Terraform-уровень) ───────────────────────────────────
  #
  # ┌─────────────┬──────────┬───────────┬─────────────────────────────────┐
  # │ Роль        │ readonly │ allow_ddl │ Примечание                      │
  # ├─────────────┼──────────┼───────────┼─────────────────────────────────┤
  # │ publisher   │    0     │   false   │ Только INSERT — via grants.sql  │
  # │ analyst     │    2     │   false   │ Только SELECT — покрывается TF  │
  # │ admin       │    0     │   false   │ Нет DB-прав — управляет паролями│
  # │             │          │           │ через Atlantis PR (GitOps)       │
  # └─────────────┴──────────┴───────────┴─────────────────────────────────┘
  #
  # readonly = 0 : нет ограничений по типу запроса
  # readonly = 1 : только read-only запросы, можно менять non-readonly настройки
  # readonly = 2 : только read-only запросы, нельзя менять настройки
  #
  role_config = {
    publisher = {
      readonly      = 0     # INSERT требует readonly=0; SELECT блокируется SQL GRANT
      allow_ddl     = false # запрещаем CREATE/ALTER TABLE/DROP
      has_db_access = true  # нужен permission для подключения к БД
    }
    analyst = {
      readonly      = 2     # запрещает INSERT/UPDATE/DELETE/DDL на уровне настроек
      allow_ddl     = false
      has_db_access = true
    }
    admin = {
      readonly      = 0
      allow_ddl     = true # we are modeled initial state of admin role (without allow_ddl)
      # see details at yandex-cloud/terraform-provider-yandex#605
      has_db_access = false # НЕ выдаем права на БД, проверяем, что базовый дефект в релизе 0.199 провайдера исправлен и ошибка ' .permission: block set length changed from 0 to 1.' больше не воспроизводится
    }
  }

  # ── Пользователи по ролям ─────────────────────────────────────────────────
  users_by_role = {
    publisher = ["publisher1", "publisher2", "publisher3"]
    analyst   = ["analyst1",   "analyst2",   "analyst3"]
    admin     = ["admin1",     "admin2",     "admin3"]
  }

  # ── Плоский map: username → role ──────────────────────────────────────────
  # Результат: {
  #   "publisher1" = "publisher"
  #   "publisher2" = "publisher"
  #   "analyst1"   = "analyst"
  #   ...
  # }
  all_users = merge([
    for role, names in local.users_by_role : {
      for name in names : name => role
    }
  ]...)

  # Индекс пользователя внутри его группы (0,1,2)
  user_index = {
    for role, names in local.users_by_role :
    role => {
      for idx, name in names : name => idx
    }
  }
  # Плоский map username → индекс
  user_idx = merge([for role, m in local.user_index : m]...)

  # Базовая дата для каждого пользователя
  user_base_rfc3339 = {
    for username, role in local.all_users :
    username => timeadd(
      time_static.deployment_epoch.rfc3339,
      "${local.user_idx[username] * var.rotation_days_by_role[role] / 3*24}h"
    )
  }  

}
