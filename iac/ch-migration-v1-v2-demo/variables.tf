# ══════════════════════════════════════════════════════════════════════════════
# variables.tf
# ══════════════════════════════════════════════════════════════════════════════

variable "folder_id" {
  description = "YC folder ID"
  type        = string
}

variable "network_id" {
  description = "VPC network ID"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID для хостов ClickHouse (зона ru-central1-a)"
  type        = string
}

variable "environment" {
  description = "Окружение: dev, stage, prod"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "Допустимые значения: dev, stage, prod"
  }
}

variable "database_name" {
  description = "Имя базы данных ClickHouse"
  type        = string
  default     = "analytics"
}

variable "cluster_name" {
  description = "Имя кластера (по умолчанию: clickhouse-<environment>)"
  type        = string
  default     = ""
}

# ── Пароли пользователей ────────────────────────────────────────────────────
# Хранятся в Yandex Lockbox, передаются через прямой вызов API.
#

# ── Параметры хоста ─────────────────────────────────────────────────────────
variable "resource_preset_id" {
  description = "Пресет ресурсов хоста ClickHouse"
  type        = string
  default     = "s3-c2-m8" # 2 vCPU, 8 GB RAM — минимум для dev
}

variable "disk_size" {
  description = "Размер диска в GB"
  type        = number
  default     = 10
}

variable "disk_type_id" {
  description = "Тип диска: network-ssd, network-hdd, network-ssd-nonreplicated"
  type        = string
  default     = "network-ssd"
}


# Настройки частоты ротации для каждой роли (в днях)
variable "rotation_days_by_role" {
  description = "Через сколько дней менять пароли для пользователей каждой роли"
  type = map(number)
  default = {
    publisher = 30   # первая группа
    analyst   = 45   # вторая группа
    admin     = 60   # третья группа
  }
}

# Список внутренних CIDR, которые получат доступ к кластеру
variable "allowed_cidrs" {
  description = "List of CIDR blocks allowed to connect to ClickHouse"
  type        = list(string)
  default = [
    "10.128.0.0/24",   # default-ru-central1-a
    "10.129.0.0/24",   # default-ru-central1-b
    "10.130.0.0/24",   # default-ru-central1-d
    # Здесь должен быть CIDR вашей VPN-сети, например, "192.168.50.0/24"
    "192.168.50.0/24",  # VPN1
    "192.168.60.0/24"   # VPN2, etc
  ]
}

