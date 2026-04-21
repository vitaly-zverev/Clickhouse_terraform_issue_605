# ══════════════════════════════════════════════════════════════════════════════
# versions.tf
# ══════════════════════════════════════════════════════════════════════════════
# Используем YC зеркало провайдеров — registry.terraform.io недоступен с VM
# без NAT. Зеркало: https://terraform-mirror.yandexcloud.net

terraform {
  required_version = ">= 1.4"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.199"
    }
    time = {
      source = "registry.terraform.io/hashicorp/time"
      version = "~> 0.12"
    }

  }

  backend "s3" {
  }
}

provider "yandex" {
  folder_id = var.folder_id
}
