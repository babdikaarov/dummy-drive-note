package api

import (
	"strings"

	"github.com/kzrn/backend/internal/store"
)

// Handler holds dependencies for HTTP handlers.
type Handler struct {
	store store.Store
}

// NewHandler returns a new API handler.
func NewHandler(store store.Store) *Handler {
	return &Handler{store: store}
}

func currentUserID(headerValue string) string {
	userID := strings.TrimSpace(headerValue)
	if userID == "" {
		return "anonymous"
	}
	return userID
}

func currentBusinessID(headerValue string) string {
	return strings.TrimSpace(headerValue)
}
