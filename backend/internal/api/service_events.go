package api

import (
	"encoding/json"
	"net/http"
	"time"

	"github.com/kzrn/backend/internal/domain"
	"github.com/kzrn/backend/internal/store"
)

// CreateServiceEventRequest is the JSON body for creating a service event.
type CreateServiceEventRequest struct {
	CarID       string   `json:"car_id"`
	Type        string   `json:"type"`
	Date        string   `json:"date"` // ISO date
	OdometerKm  int      `json:"odometer_km"`
	EngineHours *float64 `json:"engine_hours"`
	Description string   `json:"description"`
	PartsItems  string   `json:"parts_items"`
	Cost        *float64 `json:"cost"`
	ReceiptRef  string   `json:"receipt_ref"`
}

func (h *Handler) CreateServiceEvent(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		WriteError(w, http.StatusMethodNotAllowed, "method not allowed")
		return
	}
	userID := r.Header.Get("X-User-ID")
	if userID == "" {
		userID = "anonymous"
	}
	var req CreateServiceEventRequest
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
		WriteError(w, http.StatusBadRequest, "invalid type: use oil_change, tire_change, repair, part_replacement, inspection, other")
		return
	}
	car, err := h.store.GetCar(r.Context(), req.CarID)
	if err != nil || car == nil {
		WriteError(w, http.StatusNotFound, "car not found")
		return
	}
	if car.UserID != userID {
		WriteError(w, http.StatusForbidden, "car not found")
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
		RecordedBy:  domain.RecordSourceUser,
		UserID:      userID,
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

func isValidServiceEventType(t domain.ServiceEventType) bool {
	switch t {
	case domain.ServiceEventOilChange, domain.ServiceEventTireChange, domain.ServiceEventRepair,
		domain.ServiceEventPartReplacement, domain.ServiceEventInspection, domain.ServiceEventOther:
		return true
	}
	return false
}

func (h *Handler) GetServiceEvent(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		WriteError(w, http.StatusMethodNotAllowed, "method not allowed")
		return
	}
	id := r.PathValue("id")
	if id == "" {
		WriteError(w, http.StatusBadRequest, "id required")
		return
	}
	ev, err := h.store.GetServiceEvent(r.Context(), id)
	if err != nil {
		if err == store.ErrNotFound {
			WriteError(w, http.StatusNotFound, "not found")
			return
		}
		WriteError(w, http.StatusInternalServerError, "failed to get")
		return
	}
	WriteJSON(w, http.StatusOK, ev)
}

func (h *Handler) ListServiceEvents(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		WriteError(w, http.StatusMethodNotAllowed, "method not allowed")
		return
	}
	carID := r.URL.Query().Get("car_id")
	if carID == "" {
		WriteError(w, http.StatusBadRequest, "car_id required")
		return
	}
	userID := r.Header.Get("X-User-ID")
	if userID == "" {
		userID = "anonymous"
	}
	car, err := h.store.GetCar(r.Context(), carID)
	if err != nil || car == nil || car.UserID != userID {
		WriteError(w, http.StatusNotFound, "car not found")
		return
	}
	list, err := h.store.GetServiceEventsByCarID(r.Context(), carID)
	if err != nil {
		WriteError(w, http.StatusInternalServerError, "failed to list")
		return
	}
	if list == nil {
		list = []*domain.ServiceEvent{}
	}
	WriteJSON(w, http.StatusOK, list)
}

// UpdateServiceEventRequest is the JSON body for updating (user-recorded only).
type UpdateServiceEventRequest struct {
	Date        *string  `json:"date"`
	OdometerKm  *int     `json:"odometer_km"`
	EngineHours *float64 `json:"engine_hours"`
	Description *string  `json:"description"`
	PartsItems  *string  `json:"parts_items"`
	Cost        *float64 `json:"cost"`
	ReceiptRef  *string  `json:"receipt_ref"`
}

func (h *Handler) UpdateServiceEvent(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPut && r.Method != http.MethodPatch {
		WriteError(w, http.StatusMethodNotAllowed, "method not allowed")
		return
	}
	id := r.PathValue("id")
	if id == "" {
		WriteError(w, http.StatusBadRequest, "id required")
		return
	}
	userID := r.Header.Get("X-User-ID")
	if userID == "" {
		userID = "anonymous"
	}
	existing, err := h.store.GetServiceEvent(r.Context(), id)
	if err != nil {
		if err == store.ErrNotFound {
			WriteError(w, http.StatusNotFound, "not found")
			return
		}
		WriteError(w, http.StatusInternalServerError, "failed to get")
		return
	}
	// Policy: business-recorded entries cannot be edited by user
	if existing.RecordedBy != domain.RecordSourceUser {
		WriteError(w, http.StatusForbidden, "cannot edit entry recorded by business")
		return
	}
	if existing.UserID != userID {
		WriteError(w, http.StatusForbidden, "forbidden")
		return
	}
	var req UpdateServiceEventRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		WriteError(w, http.StatusBadRequest, "invalid JSON")
		return
	}
	if req.Date != nil && *req.Date != "" {
		if t, err := time.Parse("2006-01-02", *req.Date); err == nil {
			existing.Date = t
		}
	}
	if req.OdometerKm != nil {
		existing.OdometerKm = *req.OdometerKm
	}
	if req.EngineHours != nil {
		existing.EngineHours = req.EngineHours
	}
	if req.Description != nil {
		existing.Description = *req.Description
	}
	if req.PartsItems != nil {
		existing.PartsItems = *req.PartsItems
	}
	if req.Cost != nil {
		existing.Cost = req.Cost
	}
	if req.ReceiptRef != nil {
		existing.ReceiptRef = *req.ReceiptRef
	}
	existing.UpdatedAt = time.Now()
	if err := h.store.UpdateServiceEvent(r.Context(), existing); err != nil {
		WriteError(w, http.StatusInternalServerError, "failed to update")
		return
	}
	WriteJSON(w, http.StatusOK, existing)
}

func (h *Handler) DeleteServiceEvent(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodDelete {
		WriteError(w, http.StatusMethodNotAllowed, "method not allowed")
		return
	}
	id := r.PathValue("id")
	if id == "" {
		WriteError(w, http.StatusBadRequest, "id required")
		return
	}
	userID := r.Header.Get("X-User-ID")
	if userID == "" {
		userID = "anonymous"
	}
	existing, err := h.store.GetServiceEvent(r.Context(), id)
	if err != nil {
		if err == store.ErrNotFound {
			WriteError(w, http.StatusNotFound, "not found")
			return
		}
		WriteError(w, http.StatusInternalServerError, "failed to get")
		return
	}
	// Policy: business-recorded entries cannot be deleted by user
	if existing.RecordedBy != domain.RecordSourceUser {
		WriteError(w, http.StatusForbidden, "cannot delete entry recorded by business")
		return
	}
	if existing.UserID != userID {
		WriteError(w, http.StatusForbidden, "forbidden")
		return
	}
	if err := h.store.DeleteServiceEvent(r.Context(), id); err != nil {
		WriteError(w, http.StatusInternalServerError, "failed to delete")
		return
	}
	w.WriteHeader(http.StatusNoContent)
}
