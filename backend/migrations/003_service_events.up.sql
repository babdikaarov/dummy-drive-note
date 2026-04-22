CREATE TABLE IF NOT EXISTS service_events (
    id TEXT PRIMARY KEY,
    car_id TEXT NOT NULL REFERENCES cars(id) ON DELETE CASCADE,
    type TEXT NOT NULL,
    date DATE NOT NULL,
    odometer_km INTEGER NOT NULL DEFAULT 0,
    engine_hours REAL,
    description TEXT,
    parts_items TEXT,
    cost REAL,
    recorded_by TEXT NOT NULL,
    user_id TEXT NOT NULL,
    business_id TEXT,
    receipt_ref TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_service_events_car_id ON service_events(car_id);
