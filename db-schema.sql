-- =========================================================
-- Fraud Detection Rule Engine - Database Schema
-- =========================================================

CREATE TABLE customer (
    id               BIGSERIAL PRIMARY KEY,
    name             VARCHAR(150) NOT NULL,
    email            VARCHAR(150) NOT NULL UNIQUE,
    account_number   VARCHAR(50)  NOT NULL UNIQUE,
    created_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE transaction (
    id                 BIGSERIAL PRIMARY KEY,
    customer_id        BIGINT NOT NULL REFERENCES customer(id),
    transaction_ref    VARCHAR(100) NOT NULL UNIQUE,
    amount             DECIMAL(18,2) NOT NULL CHECK (amount > 0),
    currency           VARCHAR(10) NOT NULL,
    merchant_id        VARCHAR(50),
    country             VARCHAR(100),
    city               VARCHAR(100),
    status             VARCHAR(20) NOT NULL DEFAULT 'PROCESSED',
    transaction_type   VARCHAR(30) NOT NULL,
    created_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version            BIGINT NOT NULL DEFAULT 0            -- optimistic locking
);

CREATE TABLE fraud_rule (
    id                BIGSERIAL PRIMARY KEY,
    rule_name         VARCHAR(150) NOT NULL,
    rule_type         VARCHAR(50)  NOT NULL,                -- HIGH_VALUE, FREQUENT_TXN, GEO_ANOMALY, REPEATED_FAILURE
    description       VARCHAR(500),
    threshold_value   DECIMAL(18,2),
    severity          VARCHAR(20)  NOT NULL,                -- LOW, MEDIUM, HIGH
    is_active         BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE fraud_result (
    id               BIGSERIAL PRIMARY KEY,
    transaction_id   BIGINT NOT NULL REFERENCES transaction(id),
    rule_id          BIGINT NOT NULL REFERENCES fraud_rule(id),
    category         VARCHAR(20)  NOT NULL,                 -- SAFE, SUSPICIOUS, FRAUD
    reason_code      VARCHAR(100) NOT NULL,
    score            DECIMAL(5,4),
    evaluated_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE idempotency_key (
    id                 BIGSERIAL PRIMARY KEY,
    idempotency_key    VARCHAR(100) NOT NULL UNIQUE,
    transaction_id     BIGINT REFERENCES transaction(id),
    status             VARCHAR(20) NOT NULL DEFAULT 'IN_PROGRESS', -- IN_PROGRESS, COMPLETED, FAILED
    created_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- Indexes for performance (frequency / geo / lookup checks)
-- =========================================================

CREATE INDEX idx_transaction_customer_created ON transaction (customer_id, created_at DESC);
CREATE INDEX idx_transaction_ref ON transaction (transaction_ref);
CREATE INDEX idx_fraud_result_transaction ON fraud_result (transaction_id);
CREATE INDEX idx_fraud_result_rule ON fraud_result (rule_id);
CREATE INDEX idx_fraud_rule_type_active ON fraud_rule (rule_type, is_active);
CREATE INDEX idx_idempotency_key ON idempotency_key (idempotency_key);
