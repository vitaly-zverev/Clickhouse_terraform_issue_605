-- ══════════════════════════════════════════════════════════════════════════
-- grants.sql
-- Применяется ОДИН РАЗ после terraform apply.
-- Требует подключения от имени admin-пользователя кластера YC.
--
-- Команда запуска (FQDN из terraform output cluster_fqdn):
--   clickhouse-client \
--     --host <FQDN> --port 9440 --secure \
--     --user admin --ask-password \
--     --multiquery < grants.sql
-- ══════════════════════════════════════════════════════════════════════════


-- ── Роль: publisher ────────────────────────────────────────────────────────
-- Может только INSERT. SELECT явно не выдан — прочитать данные нельзя.
-- allow_ddl = false в настройках TF запрещает CREATE/ALTER TABLE/DROP.

GRANT INSERT ON analytics.* TO publisher1, publisher2, publisher3;

-- Убеждаемся что SELECT не выдан (идемпотентно)
REVOKE IF EXISTS SELECT ON analytics.* FROM publisher1, publisher2, publisher3;

-- Проверка:
-- SELECT * FROM system.grants WHERE user_name IN ('publisher1','publisher2','publisher3');


-- ── Роль: analyst ──────────────────────────────────────────────────────────
-- readonly=2 в настройках TF уже запрещает INSERT/DDL.
-- GRANT SELECT нужен чтобы analyst мог читать данные.

GRANT SELECT ON analytics.* TO analyst1, analyst2, analyst3;

-- Проверка:
-- SELECT * FROM system.grants WHERE user_name IN ('analyst1','analyst2','analyst3');


-- ── Роль: admin ────────────────────────────────────────────────────────────
-- ОПЦИЯ A (рекомендуется): GitOps-подход.
--   Пароли меняются через Terraform PR → Atlantis apply.
--   admin-пользователи не имеют SQL-прав на БД.
--   SQL-блок ниже не нужен.

-- ОПЦИЯ B: SQL-уровень ALTER USER (если нужен доступ вне Terraform).
--   Требует включения sql_user_management = true в кластере.
--   Раскомментировать если выбрана Опция B:

-- GRANT ALTER USER ON *.* TO admin1, admin2, admin3;
--
-- Проверка что admin НЕ может SELECT/INSERT:
-- REVOKE IF EXISTS SELECT, INSERT ON analytics.* FROM admin1, admin2, admin3;
--
-- Тест от имени admin1:
--   SELECT * FROM analytics.some_table;  -- должен упасть с ошибкой доступа
--   ALTER USER analyst1 IDENTIFIED BY 'NewPassword123';  -- должен работать


-- ══════════════════════════════════════════════════════════════════════════
-- Проверка итоговых прав всех пользователей
-- ══════════════════════════════════════════════════════════════════════════
SELECT
    user_name,
    access_type,
    database,
    table,
    column,
    grant_option
FROM system.grants
WHERE user_name IN (
    'publisher1', 'publisher2', 'publisher3',
    'analyst1',   'analyst2',   'analyst3',
    'admin1',     'admin2',     'admin3'
)
ORDER BY user_name, access_type;
