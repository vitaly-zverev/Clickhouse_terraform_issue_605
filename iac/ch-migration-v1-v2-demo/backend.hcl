# iac/bi/backend.hcl
#
# Статические параметры S3 backend для проекта ClickHouse.
# Коммитится в репо — секретов не содержит.
# Учётные данные (access_key / secret_key) передаются через
# AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY env (создаются в atlantis.yaml).

bucket                      = "tfstate-bla-bla-bla"
key                         = "iac/ch-migration-v1-v2-demo/terraform.tfstate"
endpoints                   = { s3 = "https://storage.yandexcloud.net"}
region                      = "ru-central1"
skip_region_validation      = true
skip_credentials_validation = true
skip_metadata_api_check     = true
use_path_style              = true
skip_requesting_account_id  = true