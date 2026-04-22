package store

import (
	"context"

	"github.com/kzrn/backend/internal/domain"
)

// Store is the persistence interface for cars, engine hours, and service events.
type Store interface {
	// Cars
	CreateCar(ctx context.Context, car *domain.Car) error
	GetCar(ctx context.Context, id string) (*domain.Car, error)
	GetCarsByUserID(ctx context.Context, userID string) ([]*domain.Car, error)
	UpdateCar(ctx context.Context, car *domain.Car) error

	// Engine hours
	CreateEngineHours(ctx context.Context, r *domain.EngineHoursReading) error
	GetEngineHoursByCarID(ctx context.Context, carID string) ([]*domain.EngineHoursReading, error)
	GetEngineHours(ctx context.Context, id string) (*domain.EngineHoursReading, error)
	UpdateEngineHours(ctx context.Context, r *domain.EngineHoursReading) error
	DeleteEngineHours(ctx context.Context, id string) error

	// Service events
	CreateServiceEvent(ctx context.Context, e *domain.ServiceEvent) error
	GetServiceEvent(ctx context.Context, id string) (*domain.ServiceEvent, error)
	GetServiceEventsByCarID(ctx context.Context, carID string) ([]*domain.ServiceEvent, error)
	UpdateServiceEvent(ctx context.Context, e *domain.ServiceEvent) error
	DeleteServiceEvent(ctx context.Context, id string) error
}
