package api

import (
    "encoding/json"
    "net/http"
    "time"

    "github.com/kzrn/backend/internal/domain"
)

type CreateBusinessEngineHoursRequest struct {
    CarID      string  `json:"car_id"`
    Value      float64 `json:"value"`
    RecordedAt string  `json:"recorded_at"`
}

func (h *Handler) CreateBusinessEngineHours(w http.ResponseWriter, r *http.Request) {
    if r.Method != http.MethodPost {
        WriteError(w, http.StatusMethodNotAllowed, "method not allowed")
        return
    }
    businessID := currentBusinessID(r.Header.Get("X-Business-ID"))
    if businessID == "" {
        WriteError(w, http.StatusBadRequest, "X-Business-ID required")
        return
    }
    var req CreateBusinessEngineHoursRequest
    if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
        WriteError(w, http.StatusBadRequest, "invalid JSON")
        return
    }
    if req.CarID == "" || req.Value < 0 {
        WriteError(w, http.StatusBadRequest, "car_id and value >= 0 required")
        return
    }
    car, err := h.store.GetCar(r.Context(), req.CarID)
    if err != nil || car == nil {
        WriteError(w, http.StatusNotFound, "car not found")
        return
    }
    recordedAt := time.Now()
    if req.RecordedAt != "" {
        if t, err := time.Parse(time.RFC3339, req.RecordedAt); err == nil {
            recordedAt = t
        }
    }
    now := time.Now()
    reading := &domain.EngineHoursReading{
        ID:         NewID(),
        CarID:      req.CarID,
        Value:      req.Value,
        RecordedAt: recordedAt,
        Source:     domain.RecordSourceService,
        UserID:     car.UserID,
        BusinessID: businessID,
        CreatedAt:  now,
        UpdatedAt:  now,
    }
    if err := h.store.CreateEngineHours(r.Context(), reading); err != nil {
        WriteError(w, http.StatusInternalServerError, "failed to create engine hours")
        return
    }
    WriteJSON(w, http.StatusCreated, reading)
}

type CreateBusinessServiceEventRequest struct {
    CarID       string   `json:"car_id"`
    Type        string   `json:"type"`
    Date        string   `json:"date"`
    OdometerKm  int      `json:"odometer_km"`
    EngineHours *float64 `json:"engine_hours"`
    Description string   `json:"description"`
    PartsItems  string   `json:"parts_items"`
    Cost        *float64 `json:"cost"`
    ReceiptRef  string   `json:"receipt_ref"`
}

func (h *Handler) CreateBusinessServiceEvent(w http.ResponseWriter, r *http.Request) {
    if r.Method != http.MethodPost {
        WriteError(w, http.StatusMethodNotAllowed, "method not allowed")
        return
    }
    businessID := currentBusinessID(r.Header.Get("X-Business-ID"))
    if businessID == "" {
        WriteError(w, http.StatusBadRequest, "X-Business-ID required")
        return
    }
    var req CreateBusinessServiceEventRequest
    if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
        WriteError(w, http.StatusBadRequest, "invalid JSON")
        return
    }
    if req.CarID == "" || req.Type == "" || req.Date == "" {
        WriteError(w, http.StatusBadRequest, "car_id, type, and date required")
        return
    }
    eventType := domain.ServiceEventType(req.Type)
    if !isValidServiceEventType(eventType) {
        WriteError(w, http.StatusBadRequest, "invalid type")
        return
    }
    car, err := h.store.GetCar(r.Context(), req.CarID)
    if err != nil || car == nil {
        WriteError(w, http.StatusNotFound, "car not found")
        return
    }
    eventDate, err := time.Parse("2006-01-02", req.Date)
    if err != nil {
        WriteError(w, http.StatusBadRequest, "date must be YYYY-MM-DD")
        return
    }
    now := time.Now()
    ev := &domain.ServiceEvent{
        ID:          NewID(),
        CarID:       req.CarID,
        Type:        eventType,
        Date:        eventDate,
        OdometerKm:  req.OdometerKm,
        EngineHours: req.EngineHours,
        Description: req.Description,
        PartsItems:  req.PartsItems,
        Cost:        req.Cost,
        RecordedBy:  domain.RecordSourceService,
        UserID:      car.UserID,
        BusinessID:  businessID,
        ReceiptRef:  req.ReceiptRef,
        CreatedAt:   now,
        UpdatedAt:   now,
    }
    if err := h.store.CreateServiceEvent(r.Context(), ev); err != nil {
        WriteError(w, http.StatusInternalServerError, "failed to create service event")
        return
    }
    WriteJSON(w, http.StatusCreated, ev)
}

func (h *Handler) GetBusinessCar(w http.ResponseWriter, r *http.Request) {
    if r.Method != http.MethodGet {
        WriteError(w, http.StatusMethodNotAllowed, "method not allowed")
        return
    }
    businessID := currentBusinessID(r.Header.Get("X-Business-ID"))
    if businessID == "" {
        WriteError(w, http.StatusBadRequest, "X-Business-ID required")
        return
    }
    _ = businessID
    id := r.PathValue("id")
    if id == "" {
        WriteError(w, http.StatusBadRequest, "car id required")
        return
    }
    car, err := h.store.GetCar(r.Context(), id)
    if err != nil || car == nil {
        WriteError(w, http.StatusNotFound, "car not found")
        return
    }
    WriteJSON(w, http.StatusOK, car)
}
