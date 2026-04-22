export type Car = {
  id: string
  user_id: string
  vin: string
  make: string
  model: string
  year: number
  trim?: string
  engine_type?: string
  initial_odometer_km: number
  initial_engine_hours?: number
}

export type TimelineItem = {
  kind: 'service_event' | 'engine_hours'
  date: string
  source: 'user' | 'service' | 'device'
  car_id: string
  event?: {
    id: string
    type: string
    date: string
    odometer_km: number
    description?: string
    business_id?: string
  }
  reading?: {
    id: string
    value: number
    recorded_at: string
    business_id?: string
  }
}

const API_BASE = import.meta.env.VITE_API_BASE_URL ?? 'http://localhost:8080'

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  const res = await fetch(`${API_BASE}${path}`, init)
  if (!res.ok) {
    let message = 'Request failed'
    try {
      const body = await res.json() as { error?: string }
      if (body.error) message = body.error
    } catch {
      // ignore
    }
    throw new Error(message)
  }
  if (res.status === 204) return undefined as T
  return res.json() as Promise<T>
}

export function getBusinessCar(carId: string, businessId: string) {
  return request<Car>(`/api/business/cars/${carId}`, {
    headers: { 'X-Business-ID': businessId },
  })
}

export function getBusinessTimeline(carId: string, businessId: string) {
  return request<TimelineItem[]>(`/api/business/cars/${carId}/timeline`, {
    headers: { 'X-Business-ID': businessId },
  })
}

export function createBusinessServiceEvent(payload: {
  car_id: string
  type: string
  date: string
  odometer_km: number
  engine_hours?: number
  description?: string
  parts_items?: string
  cost?: number
  receipt_ref?: string
}, businessId: string) {
  return request(`/api/business/service-events`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'X-Business-ID': businessId,
    },
    body: JSON.stringify(payload),
  })
}

export function createBusinessEngineHours(payload: {
  car_id: string
  value: number
  recorded_at?: string
}, businessId: string) {
  return request(`/api/business/engine-hours`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'X-Business-ID': businessId,
    },
    body: JSON.stringify(payload),
  })
}
