# ══════════════════════════════════════════════════════════════════════════════
# users.tf
# ══════════════════════════════════════════════════════════════════════════════
#
# Все 9 пользователей создаются через один ресурс с for_each.
# local.all_users = { "publisher1" = "publisher", "analyst1" = "analyst", ... }
#
# Адресация конкретного пользователя в state:
#   yandex_mdb_clickhouse_user.main["publisher1"]
#   yandex_mdb_clickhouse_user.main["analyst2"]
#   yandex_mdb_clickhouse_user.main["admin3"]

resource "yandex_mdb_clickhouse_user" "main" {
  for_each = local.all_users  # map: username → role

  cluster_id = yandex_mdb_clickhouse_cluster_v2.main.id
  name       = each.key
  password   = random_password.user[each.key].result   # ← сгенерированный пароль (var.user_passwords[each.key] - больше не нужны)  
  

  # ── Доступ к базе данных ────────────────────────────────────────────────
  # publisher и analyst — получают permission на БД
  # admin — не получает permission; управляет паролями через TF PR

  dynamic "permission" {
    for_each = local.role_config[each.value].has_db_access ? [1] : []
    content {
      database_name = var.database_name
    }
  }

  # ── Настройки уровня пользователя ────────────────────────────────────────
  settings {
    readonly  = local.role_config[each.value].readonly
    allow_ddl = local.role_config[each.value].allow_ddl

    # Дополнительные ограничения для publisher:
    # INSERT без SELECT — ограничения на уровне SQL GRANT (grants.sql)
    # На уровне settings дополнительно ограничиваем доступ к системным таблицам
  }

  # Пользователи создаются после кластера
  depends_on = [yandex_mdb_clickhouse_cluster_v2.main]
}
