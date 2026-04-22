import { ConfigProvider, Layout } from 'antd'
import AppRouter from './router'

export function AppProvider() {
  return (
    <ConfigProvider>
      <Layout className="min-h-screen">
        <Layout.Content className="p-4">
          <AppRouter />
        </Layout.Content>
      </Layout>
    </ConfigProvider>
  )
}
