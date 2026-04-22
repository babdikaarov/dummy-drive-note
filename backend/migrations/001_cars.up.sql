-- Cars: vehicle profile
CREATE TABLE IF NOT EXISTS cars (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    vin TEXT NOT NULL,
    make TEXT NOT NULL,
    model TEXT NOT NULL,
    year INTEGER NOT NULL,
    trim TEXT,
    engine_type TEXT,
    initial_odometer_km INTEGER NOT NULL DEFAULT 0,
    initial_engine_hours REAL,
    purchase_date DATE,
    purchase_price REAL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_cars_user_id ON cars(user_id);
CREATE UNIQUE INDEX idx_cars_vin ON cars(vin);
