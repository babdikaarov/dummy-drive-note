package domain

import "time"

// ServiceEventType categorizes the service.
type ServiceEventType string

const (
	ServiceEventOilChange       ServiceEventType = "oil_change"
	ServiceEventTireChange      ServiceEventType = "tire_change"
	ServiceEventRepair          ServiceEventType = "repair"
	ServiceEventPartReplacement ServiceEventType = "part_replacement"
	ServiceEventInspection      ServiceEventType = "inspection"
	ServiceEventOther           ServiceEventType = "other"
)

// ServiceEvent is a diary entry: what was done, when, by whom.
type ServiceEvent struct {
	ID          string           `json:"id"`
	CarID       string           `json:"car_id"`
	Type        ServiceEventType `json:"type"`
	Date        time.Time        `json:"date"`
	OdometerKm  int              `json:"odometer_km"`
	EngineHours *float64         `json:"engine_hours,omitempty"`
	Description string           `json:"description,omitempty"`
	PartsItems  string           `json:"parts_items,omitempty"`
	Cost        *float64         `json:"cost,omitempty"`
	RecordedBy  RecordSource     `json:"recorded_by"`
	UserID      string           `json:"user_id"`
	BusinessID  string           `json:"business_id,omitempty"`
	ReceiptRef  string           `json:"receipt_ref,omitempty"` // photo ID or external ref
	CreatedAt   time.Time        `json:"created_at"`
	UpdatedAt   time.Time        `json:"updated_at"`
}
