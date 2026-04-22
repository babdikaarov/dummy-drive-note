package domain

import "time"

// RecordSource indicates who/what provided the data.
type RecordSource string

const (
	RecordSourceUser    RecordSource = "user"
	RecordSourceDevice  RecordSource = "device"
	RecordSourceService RecordSource = "service"
)

// EngineHoursReading is a single engine hours reading.
type EngineHoursReading struct {
	ID         string       `json:"id"`
	CarID      string       `json:"car_id"`
	Value      float64      `json:"value"`
	RecordedAt time.Time    `json:"recorded_at"`
	Source     RecordSource `json:"source"`
	UserID     string       `json:"user_id"`
	BusinessID string       `json:"business_id,omitempty"`
	CreatedAt  time.Time    `json:"created_at"`
	UpdatedAt  time.Time    `json:"updated_at"`
}
