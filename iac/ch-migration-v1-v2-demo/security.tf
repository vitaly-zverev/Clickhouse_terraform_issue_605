# ─────────────────────────────────────────────────────────────────────────────
# 1. Группа безопасности для CH (только входящие на нужные порты)
# ─────────────────────────────────────────────────────────────────────────────
# Создаём группу безопасности для кластера ClickHouse

resource "yandex_vpc_security_group" "clickhouse_sg" {
  name        = "clickhouse-sg"
  description = "Security group for Managed ClickHouse cluster"
  network_id  = data.yandex_vpc_network.default.id

  # Правила для входящего трафика
  ingress {
    description    = "Allow native ClickHouse protocol (TCP 9440) from internal subnets and VPN"
    protocol       = "TCP"
    port           = 9440
    v4_cidr_blocks = var.allowed_cidrs # Список разрешённых подсетей
  }

  ingress {
    description    = "Allow HTTP interface (TCP 8443) from internal subnets and VPN"
    protocol       = "TCP"
    port           = 8443
    v4_cidr_blocks = var.allowed_cidrs # Список разрешённых подсетей
  }

  # Разрешаем весь исходящий трафик, чтобы кластер мог обновляться и работать
  egress {
    description = "Allow all outgoing traffic"
    protocol    = "ANY"
    port        = -1
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# 4. Data source для сети (чтобы получить ID сети по имени)
# ─────────────────────────────────────────────────────────────────────────────
data "yandex_vpc_network" "default" {
  name      = "default"   # если ваша сеть называется иначе – укажите правильное имя
  folder_id = var.folder_id
}
