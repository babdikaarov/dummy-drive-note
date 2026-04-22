import { useMemo, useState } from 'react'
import { Button, Card, Col, DatePicker, Form, Input, InputNumber, List, Row, Select, Space, Typography, message } from 'antd'
import dayjs from 'dayjs'

import { createBusinessEngineHours, createBusinessServiceEvent, getBusinessCar, getBusinessTimeline, type Car, type TimelineItem } from '@/shared/api/kzrnApi'

const serviceTypes = [
  { value: 'oil_change', label: 'Oil change' },
  { value: 'tire_change', label: 'Tire change' },
  { value: 'repair', label: 'Repair' },
  { value: 'part_replacement', label: 'Part replacement' },
  { value: 'inspection', label: 'Inspection' },
  { value: 'other', label: 'Other' },
]

export function HomePage() {
  const [businessId, setBusinessId] = useState(localStorage.getItem('kzrn-business-id') ?? 'demo-service-center')
  const [carId, setCarId] = useState('')
  const [car, setCar] = useState<Car | null>(null)
  const [timeline, setTimeline] = useState<TimelineItem[]>([])
  const [loading, setLoading] = useState(false)
  const [msgApi, contextHolder] = message.useMessage()
  const [serviceForm] = Form.useForm()
  const [hoursForm] = Form.useForm()

  const businessHeaderHint = useMemo(() => `Using business id: ${businessId || 'not set'}`, [businessId])

  async function lookupCar() {
    if (!carId.trim() || !businessId.trim()) return
    setLoading(true)
    try {
      localStorage.setItem('kzrn-business-id', businessId)
      const [loadedCar, loadedTimeline] = await Promise.all([
        getBusinessCar(carId.trim(), businessId.trim()),
        getBusinessTimeline(carId.trim(), businessId.trim()),
      ])
      setCar(loadedCar)
      setTimeline(loadedTimeline)
      msgApi.success('Car loaded')
    } catch (error) {
      const text = error instanceof Error ? error.message : 'Failed to load car'
      msgApi.error(text)
      setCar(null)
      setTimeline([])
    } finally {
      setLoading(false)
    }
  }

  async function submitService(values: { type: string; date: dayjs.Dayjs; odometer_km: number; engine_hours?: number; description?: string; parts_items?: string; cost?: number }) {
    if (!car) return
    try {
      await createBusinessServiceEvent({
        car_id: car.id,
        type: values.type,
        date: values.date.format('YYYY-MM-DD'),
        odometer_km: values.odometer_km ?? 0,
        engine_hours: values.engine_hours,
        description: values.description,
        parts_items: values.parts_items,
        cost: values.cost,
      }, businessId.trim())
      msgApi.success('Verified service record created')
      serviceForm.resetFields()
      await lookupCar()
    } catch (error) {
      msgApi.error(error instanceof Error ? error.message : 'Failed to create service event')
    }
  }

  async function submitEngineHours(values: { value: number; recorded_at?: dayjs.Dayjs }) {
    if (!car) return
    try {
      await createBusinessEngineHours({
        car_id: car.id,
        value: values.value,
        recorded_at: values.recorded_at?.toISOString(),
      }, businessId.trim())
      msgApi.success('Verified engine hours created')
      hoursForm.resetFields()
      await lookupCar()
    } catch (error) {
      msgApi.error(error instanceof Error ? error.message : 'Failed to create engine hours')
    }
  }

  return (
    <Space direction="vertical" size={16} className="w-full">
      {contextHolder}
      <div>
        <Typography.Title level={2}>KZRN CRM</Typography.Title>
        <Typography.Text type="secondary">
          Business back-office for verified car service history.
        </Typography.Text>
      </div>

      <Card title="Business session">
        <Space direction="vertical" className="w-full">
          <Input value={businessId} onChange={(e) => setBusinessId(e.target.value)} placeholder="Business ID" />
          <Typography.Text type="secondary">{businessHeaderHint}</Typography.Text>
        </Space>
      </Card>

      <Card title="Scan / lookup car">
        <Space.Compact className="w-full">
          <Input value={carId} onChange={(e) => setCarId(e.target.value)} placeholder="Paste scanned car ID (from QR)" />
          <Button type="primary" onClick={lookupCar} loading={loading}>Load car</Button>
        </Space.Compact>
      </Card>

      {car && (
        <>
          <Card title={`${car.make} ${car.model} (${car.year})`}>
            <Row gutter={[16, 16]}>
              <Col xs={24} md={12}>
                <Typography.Paragraph>VIN: {car.vin}</Typography.Paragraph>
                <Typography.Paragraph>Owner ID: {car.user_id}</Typography.Paragraph>
              </Col>
              <Col xs={24} md={12}>
                <Typography.Paragraph>Initial odometer: {car.initial_odometer_km} km</Typography.Paragraph>
                <Typography.Paragraph>Initial engine hours: {car.initial_engine_hours ?? '-'}</Typography.Paragraph>
              </Col>
            </Row>
          </Card>

          <Row gutter={[16, 16]}>
            <Col xs={24} lg={14}>
              <Card title="Create verified service record">
                <Form layout="vertical" form={serviceForm} onFinish={submitService} initialValues={{ type: 'oil_change', date: dayjs() }}>
                  <Form.Item name="type" label="Type" rules={[{ required: true }]}>
                    <Select options={serviceTypes} />
                  </Form.Item>
                  <Form.Item name="date" label="Date" rules={[{ required: true }]}>
                    <DatePicker className="w-full" />
                  </Form.Item>
                  <Form.Item name="odometer_km" label="Odometer (km)" rules={[{ required: true }]}>
                    <InputNumber className="w-full" min={0} />
                  </Form.Item>
                  <Form.Item name="engine_hours" label="Engine hours (optional)">
                    <InputNumber className="w-full" min={0} />
                  </Form.Item>
                  <Form.Item name="description" label="Description">
                    <Input.TextArea rows={3} />
                  </Form.Item>
                  <Form.Item name="parts_items" label="Parts / items">
                    <Input.TextArea rows={2} />
                  </Form.Item>
                  <Form.Item name="cost" label="Cost">
                    <InputNumber className="w-full" min={0} />
                  </Form.Item>
                  <Button type="primary" htmlType="submit">Save verified service</Button>
                </Form>
              </Card>
            </Col>

            <Col xs={24} lg={10}>
              <Card title="Create verified engine hours">
                <Form layout="vertical" form={hoursForm} onFinish={submitEngineHours} initialValues={{ recorded_at: dayjs() }}>
                  <Form.Item name="value" label="Engine hours" rules={[{ required: true }]}>
                    <InputNumber className="w-full" min={0} />
                  </Form.Item>
                  <Form.Item name="recorded_at" label="Recorded at">
                    <DatePicker showTime className="w-full" />
                  </Form.Item>
                  <Button type="primary" htmlType="submit">Save verified reading</Button>
                </Form>
              </Card>
            </Col>
          </Row>

          <Card title="Timeline">
            <List
              dataSource={timeline}
              locale={{ emptyText: 'No timeline items yet.' }}
              renderItem={(item) => (
                <List.Item>
                  <List.Item.Meta
                    title={item.kind === 'service_event' ? serviceTypes.find((x) => x.value === item.event?.type)?.label ?? 'Service event' : `${item.reading?.value ?? '-'} engine hours`}
                    description={
                      <Space direction="vertical" size={0}>
                        <Typography.Text type="secondary">{dayjs(item.date).format('YYYY-MM-DD HH:mm')}</Typography.Text>
                        <Typography.Text>{item.source === 'service' ? 'Business-verified' : item.source === 'user' ? 'Owner-reported' : 'Device-reported'}</Typography.Text>
                        {item.event?.description && <Typography.Text>{item.event.description}</Typography.Text>}
                      </Space>
                    }
                  />
                </List.Item>
              )}
            />
          </Card>
        </>
      )}
    </Space>
  )
}
