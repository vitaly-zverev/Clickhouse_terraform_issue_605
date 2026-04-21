# ══════════════════════════════════════════════════════════════════════════════
# main.tf
# ══════════════════════════════════════════════════════════════════════════════

# ── Кластер ClickHouse ────────────────────────────────────────────────────────

resource "yandex_mdb_clickhouse_cluster_v2" "main" {
  name        = local.cluster_name
  environment = local.yc_environment
  network_id  = var.network_id
  security_group_ids = [yandex_vpc_security_group.clickhouse_sg.id]

  # Пользователи управляются через отдельный ресурс yandex_mdb_clickhouse_user.
  # sql_user_management = false (default) — Terraform управляет пользователями.
  # Если нужен SQL ALTER USER для admin-роли: установить true и использовать
  # grants.sql после apply.

  clickhouse = {
    resources = {
      resource_preset_id = var.resource_preset_id
      disk_type_id       = var.disk_type_id
      disk_size          = var.disk_size
    }
  }

  hosts = {
      "h1" = {
          type      = "CLICKHOUSE"
          zone      = "ru-central1-a"
          subnet_id = var.subnet_id
          shard_name = "shard1"
    }
  }

  shards = {
    "shard1" = {
      weight = 100
    }
  }
  shard_group {
    name        = "single_shard_group"
    description = "Cluster configuration that contain only shard1"
    shard_names = [
      "shard1",
    ]
  }

  # Окно обслуживания
  maintenance_window {
    type = "WEEKLY"
    day  = "SAT"
    hour = 3
  }

  # Резервное копирование — начало в 02:00 UTC
  backup_window_start = {
    hours   = 2
    minutes = 0
  }

  # Защита от случайного удаления в production
  deletion_protection = var.environment == "production"

}


resource "yandex_mdb_clickhouse_database" "foo" {
  cluster_id = yandex_mdb_clickhouse_cluster_v2.main.id
  name       = var.database_name
}
