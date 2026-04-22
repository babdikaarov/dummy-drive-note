package main

import (
	"log"
	"net/http"

	"github.com/kzrn/backend/internal/api"
	"github.com/kzrn/backend/internal/store"
)

func main() {
	st := store.NewMemoryStore()
	h := api.NewHandler(st)

	mux := http.NewServeMux()
	mux.HandleFunc("GET /health", func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
		w.Write([]byte("ok"))
	})

	mux.HandleFunc("POST /api/cars", h.CreateCar)
	mux.HandleFunc("GET /api/cars", h.ListCars)
	mux.HandleFunc("GET /api/cars/{id}", h.GetCar)
	mux.HandleFunc("GET /api/cars/{id}/timeline", h.GetCarTimeline)
	mux.HandleFunc("PUT /api/cars/{id}", h.UpdateCar)
	mux.HandleFunc("PATCH /api/cars/{id}", h.UpdateCar)

	mux.HandleFunc("POST /api/engine-hours", h.CreateEngineHours)
	mux.HandleFunc("GET /api/engine-hours", h.ListEngineHours)
	mux.HandleFunc("GET /api/engine-hours/{id}", h.GetEngineHours)
	mux.HandleFunc("PUT /api/engine-hours/{id}", h.UpdateEngineHours)
	mux.HandleFunc("PATCH /api/engine-hours/{id}", h.UpdateEngineHours)
	mux.HandleFunc("DELETE /api/engine-hours/{id}", h.DeleteEngineHours)

	mux.HandleFunc("POST /api/service-events", h.CreateServiceEvent)
	mux.HandleFunc("GET /api/service-events", h.ListServiceEvents)
	mux.HandleFunc("GET /api/service-events/{id}", h.GetServiceEvent)
	mux.HandleFunc("PUT /api/service-events/{id}", h.UpdateServiceEvent)
	mux.HandleFunc("PATCH /api/service-events/{id}", h.UpdateServiceEvent)
	mux.HandleFunc("DELETE /api/service-events/{id}", h.DeleteServiceEvent)

	mux.HandleFunc("GET /api/business/cars/{id}", h.GetBusinessCar)
	mux.HandleFunc("GET /api/business/cars/{id}/timeline", h.GetBusinessCarTimeline)
	mux.HandleFunc("POST /api/business/engine-hours", h.CreateBusinessEngineHours)
	mux.HandleFunc("POST /api/business/service-events", h.CreateBusinessServiceEvent)

	addr := ":8080"
	log.Printf("listening on %s", addr)
	if err := http.ListenAndServe(addr, api.WithCORS(mux)); err != nil {
		log.Fatal(err)
	}
}
