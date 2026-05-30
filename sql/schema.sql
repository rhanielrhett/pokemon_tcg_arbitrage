
CREATE TABLE IF NOT EXISTS acquisitions(
    batch_id TEXT PRIMARY KEY,
    source TEXT,
    purchase_date TEXT,
    total_cost REAL
);

CREATE TABLE IF NOT EXISTS inventory(
    card_id TEXT PRIMARY KEY,
    batch_id TEXT,
    card_name TEXT,
    set_name TEXT,
    condition TEXT,
    cost_basis REAL,
    market_value REAL,
    status TEXT,
    storage_location TEXT
);

CREATE TABLE IF NOT EXISTS transactions(
    transaction_id TEXT PRIMARY KEY,
    card_id TEXT,
    sale_price REAL,
    fees REAL,
    shipping REAL,
    sale_date TEXT
);
