package api

import (
	"encoding/json"
	"net/http"
	"time"

	"github.com/kzrn/backend/internal/domain"
	"github.com/kzrn/backend/internal/store"
)

// CreateEngineHoursRequest is the JSON body for creating an engine hours reading.
type CreateEngineHoursRequest struct {
	CarID      string  `json:"car_id"`
	Value      float64 `json:"value"`
	RecordedAt string  `json:"recorded_at"`
}

func (h *Handler) CreateEngineHours(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		WriteError(w, http.StatusMethodNotAllowed, "method not allowed")
		return
	}
	userID := r.Header.Get("X-User-ID")
	if userID == "" {
		userID = "anonymous"
	}
	var req CreateEngineHoursRequest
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
	if car.UserID != userID {
		WriteError(w, http.StatusForbidden, "car not found")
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
		Source:     domain.RecordSourceUser,
		UserID:     userID,
		CreatedAt:  now,
		UpdatedAt:  now,
	}
	if err := h.store.CreateEngineHours(r.Context(), reading); err != nil {
		WriteError(w, http.StatusInternalServerError, "failed to create engine hours")
		return
	}
	WriteJSON(w, http.StatusCreated, reading)
}

func (h *Handler) GetEngineHours(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		WriteError(w, http.StatusMethodNotAllowed, "method not allowed")
		return
	}
	id := r.PathValue("id")
	if id == "" {
		WriteError(w, http.StatusBadRequest, "id required")
		return
	}
	reading, err := h.store.GetEngineHours(r.Context(), id)
	if err != nil {
		if err == store.ErrNotFound {
			WriteError(w, http.StatusNotFound, "not found")
			return
		}
		WriteError(w, http.StatusInternalServerError, "failed to get")
		return
	}
	WriteJSON(w, http.StatusOK, reading)
}

func (h *Handler) ListEngineHours(w http.ResponseWriter, r *http.Request) {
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
	list, err := h.store.GetEngineHoursByCarID(r.Context(), carID)
	if err != nil {
		WriteError(w, http.StatusInternalServerError, "failed to list")
		return
	}
	if list == nil {
		list = []*domain.EngineHoursReading{}
	}
	WriteJSON(w, http.StatusOK, list)
}

type UpdateEngineHoursRequest struct {
	Value      *float64 `json:"value"`
	RecordedAt *string  `json:"recorded_at"`
}

func (h *Handler) UpdateEngineHours(w http.ResponseWriter, r *http.Request) {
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
	existing, err := h.store.GetEngineHours(r.Context(), id)
	if err != nil {
		if err == store.ErrNotFound {
			WriteError(w, http.StatusNotFound, "not found")
			return
		}
		WriteError(w, http.StatusInternalServerError, "failed to get")
		return
	}
	if existing.Source != domain.RecordSourceUser {
		WriteError(w, http.StatusForbidden, "cannot edit entry recorded by business or device")
		return
	}
	if existing.UserID != userID {
		WriteError(w, http.StatusForbidden, "forbidden")
		return
	}
	var req UpdateEngineHoursRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		WriteError(w, http.StatusBadRequest, "invalid JSON")
		return
	}
	if req.Value != nil && *req.Value >= 0 {
		existing.Value = *req.Value
	}
	if req.RecordedAt != nil && *req.RecordedAt != "" {
		if t, err := time.Parse(time.RFC3339, *req.RecordedAt); err == nil {
			existing.RecordedAt = t
		}
	}
	existing.UpdatedAt = time.Now()
	if err := h.store.UpdateEngineHours(r.Context(), existing); err != nil {
		WriteError(w, http.StatusInternalServerError, "failed to update")
		return
	}
	WriteJSON(w, http.StatusOK, existing)
}

func (h *Handler) DeleteEngineHours(w http.ResponseWriter, r *http.Request) {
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
	existing, err := h.store.GetEngineHours(r.Context(), id)
	if err != nil {
		if err == store.ErrNotFound {
			WriteError(w, http.StatusNotFound, "not found")
			return
		}
		WriteError(w, http.StatusInternalServerError, "failed to get")
		return
	}
	if existing.Source != domain.RecordSourceUser {
		WriteError(w, http.StatusForbidden, "cannot delete entry recorded by business or device")
		return
	}
	if existing.UserID != userID {
		WriteError(w, http.StatusForbidden, "forbidden")
		return
	}
	if err := h.store.DeleteEngineHours(r.Context(), id); err != nil {
		WriteError(w, http.StatusInternalServerError, "failed to delete")
		return
	}
	w.WriteHeader(http.StatusNoContent)
}
