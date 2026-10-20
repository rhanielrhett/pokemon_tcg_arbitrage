PRAGMA foreign_keys = ON;

-- Money is stored in integer minor units. Dates are ISO 8601 text.
-- DECK is finished stock assembled from BULK, not a fifth core inventory category.
CREATE TABLE IF NOT EXISTS acquisition_batches (
    batch_id TEXT PRIMARY KEY,
    source TEXT NOT NULL,
    purchased_on TEXT NOT NULL,
    currency TEXT NOT NULL,
    total_cost_minor INTEGER NOT NULL CHECK (total_cost_minor >= 0),
    notes TEXT
);

CREATE TABLE IF NOT EXISTS inventory_lots (
    lot_id TEXT PRIMARY KEY,
    batch_id TEXT REFERENCES acquisition_batches(batch_id) ON DELETE RESTRICT,
    stock_kind TEXT NOT NULL CHECK (stock_kind IN ('SEALED', 'RAW_SINGLE', 'GRADED', 'BULK', 'DECK')),
    item_name TEXT NOT NULL,
    set_name TEXT,
    card_number TEXT,
    language TEXT,
    condition TEXT,
    grade_company TEXT,
    grade_value TEXT,
    grade_cert_number TEXT,
    created_on TEXT NOT NULL,
    qty_initial INTEGER NOT NULL CHECK (qty_initial > 0),
    qty_remaining INTEGER NOT NULL CHECK (qty_remaining >= 0 AND qty_remaining <= qty_initial),
    quantity_is_estimated INTEGER NOT NULL DEFAULT 0 CHECK (quantity_is_estimated IN (0, 1)),
    initial_cost_minor INTEGER NOT NULL CHECK (initial_cost_minor >= 0),
    remaining_cost_minor INTEGER NOT NULL CHECK (remaining_cost_minor >= 0 AND remaining_cost_minor <= initial_cost_minor),
    status TEXT NOT NULL CHECK (status IN ('IN_TRANSIT', 'ON_HAND', 'LISTED', 'IN_GRADING', 'CLOSED')),
    storage_location TEXT,
    notes TEXT,
    CHECK (stock_kind NOT IN ('RAW_SINGLE', 'GRADED') OR qty_initial = 1),
    CHECK (stock_kind <> 'GRADED' OR (grade_company IS NOT NULL AND grade_value IS NOT NULL)),
    UNIQUE (grade_company, grade_cert_number)
);

CREATE TABLE IF NOT EXISTS grading_jobs (
    job_id TEXT PRIMARY KEY,
    raw_lot_id TEXT NOT NULL UNIQUE REFERENCES inventory_lots(lot_id) ON DELETE RESTRICT,
    graded_lot_id TEXT UNIQUE REFERENCES inventory_lots(lot_id) ON DELETE RESTRICT,
    submitted_on TEXT NOT NULL,
    returned_on TEXT,
    outcome TEXT NOT NULL CHECK (outcome IN ('PENDING', 'GRADED', 'RETURNED_RAW', 'LOST')),
    grading_fee_minor INTEGER NOT NULL DEFAULT 0 CHECK (grading_fee_minor >= 0),
    shipping_minor INTEGER NOT NULL DEFAULT 0 CHECK (shipping_minor >= 0),
    transferred_cost_minor INTEGER NOT NULL DEFAULT 0 CHECK (transferred_cost_minor >= 0)
);

CREATE TABLE IF NOT EXISTS deck_recipes (
    recipe_id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    version INTEGER NOT NULL CHECK (version > 0),
    notes TEXT,
    UNIQUE (name, version)
);

CREATE TABLE IF NOT EXISTS deck_recipe_cards (
    recipe_id TEXT NOT NULL REFERENCES deck_recipes(recipe_id) ON DELETE RESTRICT,
    card_key TEXT NOT NULL,
    qty_per_deck INTEGER NOT NULL CHECK (qty_per_deck > 0),
    PRIMARY KEY (recipe_id, card_key)
);

CREATE TABLE IF NOT EXISTS deck_builds (
    build_id TEXT PRIMARY KEY,
    recipe_id TEXT NOT NULL REFERENCES deck_recipes(recipe_id) ON DELETE RESTRICT,
    output_lot_id TEXT NOT NULL UNIQUE REFERENCES inventory_lots(lot_id) ON DELETE RESTRICT,
    built_on TEXT NOT NULL,
    deck_count INTEGER NOT NULL CHECK (deck_count > 0),
    packaging_cost_minor INTEGER NOT NULL DEFAULT 0 CHECK (packaging_cost_minor >= 0),
    assembly_minutes INTEGER NOT NULL DEFAULT 0 CHECK (assembly_minutes >= 0)
);

CREATE TABLE IF NOT EXISTS deck_build_inputs (
    build_id TEXT NOT NULL REFERENCES deck_builds(build_id) ON DELETE RESTRICT,
    bulk_lot_id TEXT NOT NULL REFERENCES inventory_lots(lot_id) ON DELETE RESTRICT,
    cards_used INTEGER NOT NULL CHECK (cards_used > 0),
    cost_transferred_minor INTEGER NOT NULL CHECK (cost_transferred_minor >= 0),
    PRIMARY KEY (build_id, bulk_lot_id)
);

CREATE TABLE IF NOT EXISTS sales (
    sale_id TEXT PRIMARY KEY,
    sold_on TEXT NOT NULL,
    cash_received_on TEXT,
    channel TEXT,
    fees_minor INTEGER NOT NULL DEFAULT 0 CHECK (fees_minor >= 0),
    shipping_minor INTEGER NOT NULL DEFAULT 0 CHECK (shipping_minor >= 0),
    notes TEXT,
    CHECK (cash_received_on IS NULL OR cash_received_on >= sold_on)
);

CREATE TABLE IF NOT EXISTS sale_lines (
    sale_line_id TEXT PRIMARY KEY,
    sale_id TEXT NOT NULL REFERENCES sales(sale_id) ON DELETE RESTRICT,
    lot_id TEXT NOT NULL REFERENCES inventory_lots(lot_id) ON DELETE RESTRICT,
    qty_sold INTEGER NOT NULL CHECK (qty_sold > 0),
    gross_minor INTEGER NOT NULL CHECK (gross_minor >= 0),
    cost_basis_minor INTEGER NOT NULL CHECK (cost_basis_minor >= 0)
);

CREATE INDEX IF NOT EXISTS idx_inventory_lots_batch ON inventory_lots(batch_id);
CREATE INDEX IF NOT EXISTS idx_inventory_lots_kind_status ON inventory_lots(stock_kind, status);
CREATE INDEX IF NOT EXISTS idx_sale_lines_lot ON sale_lines(lot_id);
CREATE INDEX IF NOT EXISTS idx_sales_cash_received ON sales(cash_received_on);
