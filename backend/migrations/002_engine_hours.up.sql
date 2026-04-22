CREATE TABLE IF NOT EXISTS engine_hours_readings (
    id TEXT PRIMARY KEY,
    car_id TEXT NOT NULL REFERENCES cars(id) ON DELETE CASCADE,
    value REAL NOT NULL,
    recorded_at TIMESTAMPTZ NOT NULL,
    source TEXT NOT NULL,
    user_id TEXT NOT NULL,
    business_id TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_engine_hours_car_id ON engine_hours_readings(car_id);
