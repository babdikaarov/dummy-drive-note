package domain

import "time"

// Car is the vehicle profile (identity and baseline).
type Car struct {
	ID                 string     `json:"id"`
	UserID             string     `json:"user_id"`
	VIN                string     `json:"vin"`
	Make               string     `json:"make"`
	Model              string     `json:"model"`
	Year               int        `json:"year"`
	Trim               string     `json:"trim,omitempty"`
	EngineType         string     `json:"engine_type,omitempty"`
	InitialOdometerKm  int        `json:"initial_odometer_km"`
	InitialEngineHours *float64   `json:"initial_engine_hours,omitempty"`
	PurchaseDate       *time.Time `json:"purchase_date,omitempty"`
	PurchasePrice      *float64   `json:"purchase_price,omitempty"`
	CreatedAt          time.Time  `json:"created_at"`
	UpdatedAt          time.Time  `json:"updated_at"`
}
