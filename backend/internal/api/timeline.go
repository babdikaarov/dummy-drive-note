package api

import (
	"net/http"
	"sort"
	"time"

	"github.com/kzrn/backend/internal/domain"
)

type TimelineItem struct {
	Kind    string                     `json:"kind"`
	Date    time.Time                  `json:"date"`
	Source  domain.RecordSource        `json:"source"`
	CarID   string                     `json:"car_id"`
	Event   *domain.ServiceEvent       `json:"event,omitempty"`
	Reading *domain.EngineHoursReading `json:"reading,omitempty"`
}

func buildTimelineItems(carID string, events []*domain.ServiceEvent, readings []*domain.EngineHoursReading) []TimelineItem {
	items := make([]TimelineItem, 0, len(events)+len(readings))
	for _, event := range events {
		items = append(items, TimelineItem{Kind: "service_event", Date: event.Date, Source: event.RecordedBy, CarID: carID, Event: event})
	}
	for _, reading := range readings {
		items = append(items, TimelineItem{Kind: "engine_hours", Date: reading.RecordedAt, Source: reading.Source, CarID: carID, Reading: reading})
	}
	sort.Slice(items, func(i, j int) bool {
		return items[i].Date.After(items[j].Date)
	})
	return items
}

func (h *Handler) GetCarTimeline(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		WriteError(w, http.StatusMethodNotAllowed, "method not allowed")
		return
	}
	id := r.PathValue("id")
	if id == "" {
		WriteError(w, http.StatusBadRequest, "car id required")
		return
	}
	userID := currentUserID(r.Header.Get("X-User-ID"))
	car, err := h.store.GetCar(r.Context(), id)
	if err != nil || car == nil || car.UserID != userID {
		WriteError(w, http.StatusNotFound, "car not found")
		return
	}
	events, err := h.store.GetServiceEventsByCarID(r.Context(), id)
	if err != nil {
		WriteError(w, http.StatusInternalServerError, "failed to load service events")
		return
	}
	readings, err := h.store.GetEngineHoursByCarID(r.Context(), id)
	if err != nil {
		WriteError(w, http.StatusInternalServerError, "failed to load engine hours")
		return
	}
	WriteJSON(w, http.StatusOK, buildTimelineItems(id, events, readings))
}

func (h *Handler) GetBusinessCarTimeline(w http.ResponseWriter, r *http.Request) {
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
	events, err := h.store.GetServiceEventsByCarID(r.Context(), id)
	if err != nil {
		WriteError(w, http.StatusInternalServerError, "failed to load service events")
		return
	}
	readings, err := h.store.GetEngineHoursByCarID(r.Context(), id)
	if err != nil {
		WriteError(w, http.StatusInternalServerError, "failed to load engine hours")
		return
	}
	WriteJSON(w, http.StatusOK, buildTimelineItems(id, events, readings))
}
