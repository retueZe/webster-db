CREATE DATABASE IF NOT EXISTS webster
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE webster;

CREATE TABLE IF NOT EXISTS user (
    ip_address VARCHAR(45) NOT NULL,
    hook_urls JSON NOT NULL DEFAULT (JSON_ARRAY()),
    PRIMARY KEY (ip_address),
    CONSTRAINT chk_user_ip_address CHECK (IS_IPV4(ip_address) OR IS_IPV6(ip_address)),
    CONSTRAINT chk_users_hook_urls_string_array CHECK (
        JSON_SCHEMA_VALID(
            '{"type": "array", "items": {"type": "string"}}',
            hook_urls
        )
    )
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS outbox_event (
    id BINARY(12) NOT NULL,
    is_dead BOOLEAN NOT NULL DEFAULT FALSE,
    error TEXT NULL,
    retry_count TINYINT UNSIGNED NOT NULL DEFAULT 0,
    available_at DATETIME(3) NOT NULL DEFAULT (UTC_TIMESTAMP(3)),
    name VARCHAR(255) NOT NULL,
    payload JSON NOT NULL,
    PRIMARY KEY (id),
    INDEX idx_outbox_event_is_dead_available_at_id (is_dead, available_at, id),
    CONSTRAINT chk_outbox_event_error CHECK (is_dead = (error IS NOT NULL))
) ENGINE = InnoDB;
