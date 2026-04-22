package store

import (
	"context"
	"sync"

	"github.com/kzrn/backend/internal/domain"
)

// MemoryStore is an in-memory implementation for local dev.
type MemoryStore struct {
	mu                 sync.RWMutex
	cars               map[string]*domain.Car
	engineHours        map[string]*domain.EngineHoursReading
	engineHoursByCar   map[string][]string
	serviceEvents      map[string]*domain.ServiceEvent
	serviceEventsByCar map[string][]string
}

// NewMemoryStore returns a new in-memory store.
func NewMemoryStore() *MemoryStore {
	return &MemoryStore{
		cars:               make(map[string]*domain.Car),
		engineHours:        make(map[string]*domain.EngineHoursReading),
		engineHoursByCar:   make(map[string][]string),
		serviceEvents:      make(map[string]*domain.ServiceEvent),
		serviceEventsByCar: make(map[string][]string),
	}
}

func (s *MemoryStore) CreateCar(ctx context.Context, car *domain.Car) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.cars[car.ID] = cloneCar(car)
	return nil
}

func (s *MemoryStore) GetCar(ctx context.Context, id string) (*domain.Car, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()
	c, ok := s.cars[id]
	if !ok {
		return nil, ErrNotFound
	}
	return cloneCar(c), nil
}

func (s *MemoryStore) GetCarsByUserID(ctx context.Context, userID string) ([]*domain.Car, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()
	var out []*domain.Car
	for _, c := range s.cars {
		if c.UserID == userID {
			out = append(out, cloneCar(c))
		}
	}
	return out, nil
}

func (s *MemoryStore) UpdateCar(ctx context.Context, car *domain.Car) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	if _, ok := s.cars[car.ID]; !ok {
		return ErrNotFound
	}
	s.cars[car.ID] = cloneCar(car)
	return nil
}

func (s *MemoryStore) CreateEngineHours(ctx context.Context, r *domain.EngineHoursReading) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.engineHours[r.ID] = cloneEngineHours(r)
	s.engineHoursByCar[r.CarID] = append(s.engineHoursByCar[r.CarID], r.ID)
	return nil
}

func (s *MemoryStore) GetEngineHours(ctx context.Context, id string) (*domain.EngineHoursReading, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()
	r, ok := s.engineHours[id]
	if !ok {
		return nil, ErrNotFound
	}
	return cloneEngineHours(r), nil
}

func (s *MemoryStore) GetEngineHoursByCarID(ctx context.Context, carID string) ([]*domain.EngineHoursReading, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()
	ids := s.engineHoursByCar[carID]
	var out []*domain.EngineHoursReading
	for _, id := range ids {
		if r, ok := s.engineHours[id]; ok {
			out = append(out, cloneEngineHours(r))
		}
	}
	return out, nil
}

func (s *MemoryStore) UpdateEngineHours(ctx context.Context, r *domain.EngineHoursReading) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	if _, ok := s.engineHours[r.ID]; !ok {
		return ErrNotFound
	}
	s.engineHours[r.ID] = cloneEngineHours(r)
	return nil
}

func (s *MemoryStore) DeleteEngineHours(ctx context.Context, id string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	r, ok := s.engineHours[id]
	if !ok {
		return ErrNotFound
	}
	delete(s.engineHours, id)
	ids := s.engineHoursByCar[r.CarID]
	for i, x := range ids {
		if x == id {
			s.engineHoursByCar[r.CarID] = append(ids[:i], ids[i+1:]...)
			break
		}
	}
	return nil
}

func (s *MemoryStore) CreateServiceEvent(ctx context.Context, e *domain.ServiceEvent) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.serviceEvents[e.ID] = cloneServiceEvent(e)
	s.serviceEventsByCar[e.CarID] = append(s.serviceEventsByCar[e.CarID], e.ID)
	return nil
}

func (s *MemoryStore) GetServiceEvent(ctx context.Context, id string) (*domain.ServiceEvent, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()
	e, ok := s.serviceEvents[id]
	if !ok {
		return nil, ErrNotFound
	}
	return cloneServiceEvent(e), nil
}

func (s *MemoryStore) GetServiceEventsByCarID(ctx context.Context, carID string) ([]*domain.ServiceEvent, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()
	ids := s.serviceEventsByCar[carID]
	var out []*domain.ServiceEvent
	for _, id := range ids {
		if e, ok := s.serviceEvents[id]; ok {
			out = append(out, cloneServiceEvent(e))
		}
	}
	return out, nil
}

func (s *MemoryStore) UpdateServiceEvent(ctx context.Context, e *domain.ServiceEvent) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	if _, ok := s.serviceEvents[e.ID]; !ok {
		return ErrNotFound
	}
	s.serviceEvents[e.ID] = cloneServiceEvent(e)
	return nil
}

func (s *MemoryStore) DeleteServiceEvent(ctx context.Context, id string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	e, ok := s.serviceEvents[id]
	if !ok {
		return ErrNotFound
	}
	delete(s.serviceEvents, id)
	ids := s.serviceEventsByCar[e.CarID]
	for i, x := range ids {
		if x == id {
			s.serviceEventsByCar[e.CarID] = append(ids[:i], ids[i+1:]...)
			break
		}
	}
	return nil
}

func cloneCar(c *domain.Car) *domain.Car {
	if c == nil {
		return nil
	}
	cc := *c
	if c.PurchaseDate != nil {
		t := *c.PurchaseDate
		cc.PurchaseDate = &t
	}
	if c.PurchasePrice != nil {
		p := *c.PurchasePrice
		cc.PurchasePrice = &p
	}
	if c.InitialEngineHours != nil {
		h := *c.InitialEngineHours
		cc.InitialEngineHours = &h
	}
	return &cc
}

func cloneEngineHours(r *domain.EngineHoursReading) *domain.EngineHoursReading {
	if r == nil {
		return nil
	}
	rr := *r
	return &rr
}

func cloneServiceEvent(e *domain.ServiceEvent) *domain.ServiceEvent {
	if e == nil {
		return nil
	}
	ee := *e
	if e.EngineHours != nil {
		h := *e.EngineHours
		ee.EngineHours = &h
	}
	if e.Cost != nil {
		c := *e.Cost
		ee.Cost = &c
	}
	return &ee
}
