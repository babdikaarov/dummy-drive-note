package api

import (
	"encoding/json"
	"net/http"
	"time"

	"github.com/kzrn/backend/internal/domain"
	"github.com/kzrn/backend/internal/store"
	"github.com/kzrn/backend/internal/vin"
)

// CreateCarRequest is the JSON body for creating a car.
type CreateCarRequest struct {
	VIN                string   `json:"vin"`
	Make               string   `json:"make"`
	Model              string   `json:"model"`
	Year               int      `json:"year"`
	Trim               string   `json:"trim"`
	EngineType         string   `json:"engine_type"`
	InitialOdometerKm  int      `json:"initial_odometer_km"`
	InitialEngineHours *float64 `json:"initial_engine_hours"`
	PurchaseDate       *string  `json:"purchase_date"` // ISO date
	PurchasePrice      *float64 `json:"purchase_price"`
}

func (h *Handler) CreateCar(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		WriteError(w, http.StatusMethodNotAllowed, "method not allowed")
		return
	}
	userID := r.Header.Get("X-User-ID")
	if userID == "" {
		userID = "anonymous" // for local dev without auth
	}
	var req CreateCarRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		WriteError(w, http.StatusBadRequest, "invalid JSON")
		return
	}
	vinStr := trimUpper(req.VIN)
	if !vin.ValidFormat(vinStr) {
		WriteError(w, http.StatusBadRequest, "invalid VIN format (must be 17 chars, no I/O/Q)")
		return
	}
	if !vin.ValidChecksum(vinStr) {
		WriteError(w, http.StatusBadRequest, "invalid VIN checksum")
		return
	}
	if req.Make == "" || req.Model == "" || req.Year < 1900 || req.Year > 2100 {
		WriteError(w, http.StatusBadRequest, "make, model, and year (1900-2100) required")
		return
	}
	now := time.Now()
	car := &domain.Car{
		ID:                 NewID(),
		UserID:             userID,
		VIN:                vinStr,
		Make:               req.Make,
		Model:              req.Model,
		Year:               req.Year,
		Trim:               req.Trim,
		EngineType:         req.EngineType,
		InitialOdometerKm:  req.InitialOdometerKm,
		InitialEngineHours: req.InitialEngineHours,
		PurchasePrice:      req.PurchasePrice,
		CreatedAt:          now,
		UpdatedAt:          now,
	}
	if req.PurchaseDate != nil && *req.PurchaseDate != "" {
		if t, err := time.Parse("2006-01-02", *req.PurchaseDate); err == nil {
			car.PurchaseDate = &t
		}
	}
	if err := h.store.CreateCar(r.Context(), car); err != nil {
		WriteError(w, http.StatusInternalServerError, "failed to create car")
		return
	}
	WriteJSON(w, http.StatusCreated, car)
}

func (h *Handler) GetCar(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		WriteError(w, http.StatusMethodNotAllowed, "method not allowed")
		return
	}
	id := r.PathValue("id")
	if id == "" {
		WriteError(w, http.StatusBadRequest, "car id required")
		return
	}
	car, err := h.store.GetCar(r.Context(), id)
	if err != nil {
		if err == store.ErrNotFound {
			WriteError(w, http.StatusNotFound, "car not found")
			return
		}
		WriteError(w, http.StatusInternalServerError, "failed to get car")
		return
	}
	WriteJSON(w, http.StatusOK, car)
}

func (h *Handler) ListCars(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		WriteError(w, http.StatusMethodNotAllowed, "method not allowed")
		return
	}
	userID := r.Header.Get("X-User-ID")
	if userID == "" {
		userID = "anonymous"
	}
	cars, err := h.store.GetCarsByUserID(r.Context(), userID)
	if err != nil {
		WriteError(w, http.StatusInternalServerError, "failed to list cars")
		return
	}
	if cars == nil {
		cars = []*domain.Car{}
	}
	WriteJSON(w, http.StatusOK, cars)
}

// UpdateCarRequest is the JSON body for updating a car (non-VIN fields only once services exist).
type UpdateCarRequest struct {
	Make               *string  `json:"make"`
	Model              *string  `json:"model"`
	Year               *int     `json:"year"`
	Trim               *string  `json:"trim"`
	EngineType         *string  `json:"engine_type"`
	InitialOdometerKm  *int     `json:"initial_odometer_km"`
	InitialEngineHours *float64 `json:"initial_engine_hours"`
	PurchaseDate       *string  `json:"purchase_date"`
	PurchasePrice      *float64 `json:"purchase_price"`
}

func (h *Handler) UpdateCar(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPut && r.Method != http.MethodPatch {
		WriteError(w, http.StatusMethodNotAllowed, "method not allowed")
		return
	}
	id := r.PathValue("id")
	if id == "" {
		WriteError(w, http.StatusBadRequest, "car id required")
		return
	}
	userID := r.Header.Get("X-User-ID")
	if userID == "" {
		userID = "anonymous"
	}
	car, err := h.store.GetCar(r.Context(), id)
	if err != nil || car == nil {
		WriteError(w, http.StatusNotFound, "car not found")
		return
	}
	if car.UserID != userID {
		WriteError(w, http.StatusForbidden, "forbidden")
		return
	}
	var req UpdateCarRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		WriteError(w, http.StatusBadRequest, "invalid JSON")
		return
	}
	if req.Make != nil {
		car.Make = *req.Make
	}
	if req.Model != nil {
		car.Model = *req.Model
	}
	if req.Year != nil && *req.Year >= 1900 && *req.Year <= 2100 {
		car.Year = *req.Year
	}
	if req.Trim != nil {
		car.Trim = *req.Trim
	}
	if req.EngineType != nil {
		car.EngineType = *req.EngineType
	}
	if req.InitialOdometerKm != nil {
		car.InitialOdometerKm = *req.InitialOdometerKm
	}
	if req.InitialEngineHours != nil {
		car.InitialEngineHours = req.InitialEngineHours
	}
	if req.PurchasePrice != nil {
		car.PurchasePrice = req.PurchasePrice
	}
	if req.PurchaseDate != nil {
		if *req.PurchaseDate == "" {
			car.PurchaseDate = nil
		} else if t, err := time.Parse("2006-01-02", *req.PurchaseDate); err == nil {
			car.PurchaseDate = &t
		}
	}
	car.UpdatedAt = time.Now()
	if err := h.store.UpdateCar(r.Context(), car); err != nil {
		WriteError(w, http.StatusInternalServerError, "failed to update car")
		return
	}
	WriteJSON(w, http.StatusOK, car)
}

func trimUpper(s string) string {
	b := make([]byte, 0, len(s))
	for i := 0; i < len(s); i++ {
		c := s[i]
		if c >= 'a' && c <= 'z' {
			c -= 'a' - 'A'
		}
		if c != ' ' && c != '\t' {
			b = append(b, c)
		}
	}
	return string(b)
}
