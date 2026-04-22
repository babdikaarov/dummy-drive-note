package api

import (
	"crypto/rand"
	"encoding/hex"
)

// NewID returns a short random hex ID for entities.
func NewID() string {
	b := make([]byte, 8)
	_, _ = rand.Read(b)
	return hex.EncodeToString(b)
}
