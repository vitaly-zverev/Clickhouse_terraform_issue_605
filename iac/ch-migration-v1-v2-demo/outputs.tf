# ══════════════════════════════════════════════════════════════════════════════
# outputs.tf
# ══════════════════════════════════════════════════════════════════════════════

output "cluster_id" {
  description = "ID кластера ClickHouse"
  value       = yandex_mdb_clickhouse_cluster_v2.main.id
}

output "cluster_fqdn" {
  description = "FQDN хоста ClickHouse (для подключения)"
  value       = yandex_mdb_clickhouse_cluster_v2.main.hosts.h1.fqdn
}

output "connection_native" {
  description = "Строка подключения через нативный протокол (порт 9440, TLS)"
  value       = "clickhouse-client --host ${yandex_mdb_clickhouse_cluster_v2.main.hosts.h1.fqdn} --port 9440 --secure --database ${var.database_name} --user <USER>"
}

output "connection_https" {
  description = "Строка подключения через HTTPS (порт 8443)"
  value       = "https://<USER>:<PASSWORD>@${yandex_mdb_clickhouse_cluster_v2.main.hosts.h1.fqdn}:8443/?database=${var.database_name}&ssl=true"
}

output "users_by_role" {
  description = "Список пользователей по ролям"
  value = {
    for role in keys(local.users_by_role) :
    role => [
      for name, r in local.all_users : name if r == role
    ]
  }
}

output "grants_sql_command" {
  description = "Команда для запуска grants.sql после apply"
  value       = "clickhouse-client --host ${yandex_mdb_clickhouse_cluster_v2.main.hosts.h1.fqdn} --port 9440 --secure --user admin --ask-password --multiquery < grants.sql"
}


output "password_rotation_schedule" {
  description = "Дата следующей ротации пароля для каждого пользователя ClickHouse"
  value = {
    for username, tr in time_rotating.user : username => tr.rotation_rfc3339
  }
}

output "upcoming_rotations" {
  description = "Пользователи, у которых ротация пароля наступит в ближайшие 7 дней"
  value = {
    for username, tr in time_rotating.user :
    username => tr.rotation_rfc3339
    if timecmp(tr.rotation_rfc3339, timestamp()) >= 0 && 
       timecmp(tr.rotation_rfc3339, timeadd(timestamp(), "168h")) <= 0
  }
}