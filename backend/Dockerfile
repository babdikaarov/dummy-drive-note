# Stage 1: Build
FROM golang:1.22-alpine AS builder
WORKDIR /app

COPY go.mod ./
COPY . .
RUN go mod download 2>/dev/null || true && CGO_ENABLED=0 go build -o /api ./cmd/api

# Stage 2: Run
FROM alpine:3.19
RUN apk --no-cache add ca-certificates
WORKDIR /app
COPY --from=builder /api .
EXPOSE 8080
CMD ["./api"]
