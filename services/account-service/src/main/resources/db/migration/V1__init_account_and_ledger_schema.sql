CREATE TABLE accounts(
    id             UUID PRIMARY KEY,
    account_number VARCHAR(20)    NOT NULL UNIQUE,
    customer_id    UUID           NOT NULL,
    account_type   VARCHAR(20)    NOT NULL,
    currency       VARCHAR(3)     NOT NULL DEFAULT 'LKR',
    balance        NUMERIC(19, 4) NOT NULL DEFAULT 0.0000,
    status         VARCHAR(20)    NOT NULL DEFAULT 'ACTIVE',
    version        BIGINT         NOT NULL DEFAULT 0,
    created_at     TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
    updated_at     TIMESTAMPTZ    NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_accounts_balance_non_negative CHECK (balance >= 0),
    CONSTRAINT chk_accounts_type CHECK (account_type IN ('SAVINGS', 'CURRENT', 'FIXED_DEPOSIT')),
    CONSTRAINT chk_accounts_status CHECK (status IN ('ACTIVE', 'FROZEN', 'CLOSED'))
);

CREATE TABLE ledger_entries(
    id                    UUID PRIMARY KEY,
    transaction_reference VARCHAR(64)    NOT NULL,
    account_id            UUID           NOT NULL,
    entry_type            VARCHAR(10)    NOT NULL,
    amount                NUMERIC(19, 4) NOT NULL,
    balance_after         NUMERIC(19, 4) NOT NULL,
    currency              VARCHAR(3)     NOT NULL DEFAULT 'LKR',
    description           VARCHAR(255),
    created_at            TIMESTAMPTZ    NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_ledger_account FOREIGN KEY (account_id) REFERENCES accounts (id),
    CONSTRAINT chk_ledger_entry_type CHECK (entry_type IN ('DEBIT', 'CREDIT')),
    CONSTRAINT chk_ledger_amount_positive CHECK (amount > 0)
);

CREATE INDEX idx_accounts_customer_id ON accounts (customer_id);
CREATE INDEX idx_ledger_account_created ON ledger_entries (account_id, created_at DESC);
CREATE INDEX idx_ledger_tx_reference ON ledger_entries (transaction_reference);