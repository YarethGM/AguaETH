'use client'

import { useAccount } from 'wagmi'
import { useEffect, useState } from 'react'
import Link from 'next/link'
import { QRCodeSVG } from 'qrcode.react'

interface ConsumerData {
  consumer_id: number
  ens_name: string
  wallet: string
  total_consumption: string
  balance: string
  monthly_rate: string
}

export default function DashboardPage() {
  const { address, isConnected } = useAccount()
  const [consumerData, setConsumerData] = useState<ConsumerData | null>(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (!isConnected) return

    // TODO: Fetch consumer data from backend
    setLoading(false)
    setConsumerData({
      consumer_id: 1,
      ens_name: 'casa123.aguapay.eth',
      wallet: address || '',
      total_consumption: '25',
      balance: '500',
      monthly_rate: '500',
    })
  }, [isConnected, address])

  if (!isConnected) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-gray-50">
        <div className="text-center">
          <p className="text-xl text-gray-600 mb-4">Por favor conecta tu wallet</p>
          <Link href="/" className="text-primary-600 hover:underline">
            Volver al inicio
          </Link>
        </div>
      </div>
    )
  }

  return (
    <div className="min-h-screen bg-gray-50 py-8">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        {/* Header */}
        <div className="mb-8">
          <Link href="/" className="text-primary-600 hover:underline mb-4 inline-block">
            ← Volver
          </Link>
          <h1 className="text-3xl font-bold text-gray-900">Dashboard</h1>
        </div>

        {loading ? (
          <div className="text-center py-16">Cargando...</div>
        ) : consumerData ? (
          <>
            {/* Consumer Info Card */}
            <div className="bg-white rounded-xl shadow-md p-6 mb-8">
              <div className="flex justify-between items-start mb-4">
                <div>
                  <h2 className="text-2xl font-bold text-gray-900">{consumerData.ens_name}</h2>
                  <p className="text-gray-600">{address}</p>
                </div>
                <QRCodeSVG value={consumerData.ens_name} size={120} />
              </div>
              <div className="grid md:grid-cols-3 gap-4">
                <StatCard label="Consumo Total" value={`${consumerData.total_consumption} m³`} />
                <StatCard label="Balance Disponible" value={`$${consumerData.balance}`} />
                <StatCard label="Tarifa Mensual" value={`$${consumerData.monthly_rate}`} />
              </div>
            </div>

            {/* Actions Grid */}
            <div className="grid md:grid-cols-2 gap-6 mb-8">
              <ActionCard
                title="Pagar Factura"
                description="Realiza un pago con stablecoin o fiat"
                icon="💳"
                link="/pay"
              />
              <ActionCard
                title="Solicitar Microcrédito"
                description="Aplica para un préstamo comunitario"
                icon="🤝"
                link="/microcredit"
              />
              <ActionCard
                title="Ahorro Comunitario"
                description="Deposita y gana intereses"
                icon="💾"
                link="/savings"
              />
              <ActionCard
                title="Historial"
                description="Ver todas tus transacciones"
                icon="📜"
                link="/history"
              />
            </div>

            {/* Recent Activity */}
            <div className="bg-white rounded-xl shadow-md p-6">
              <h3 className="text-xl font-bold mb-4">Actividad Reciente</h3>
              <div className="text-gray-500 text-center py-8">
                No hay actividad reciente
              </div>
            </div>
          </>
        ) : (
          <div className="text-center py-16">
            <p className="text-xl text-gray-600 mb-4">No se encontró información del consumidor</p>
            <Link href="/register" className="text-primary-600 hover:underline">
              Registrarse
            </Link>
          </div>
        )}
      </div>
    </div>
  )
}

function StatCard({ label, value }: { label: string; value: string }) {
  return (
    <div className="bg-gray-50 rounded-lg p-4">
      <p className="text-sm text-gray-600 mb-1">{label}</p>
      <p className="text-2xl font-bold text-gray-900">{value}</p>
    </div>
  )
}

function ActionCard({ title, description, icon, link }: {
  title: string
  description: string
  icon: string
  link: string
}) {
  return (
    <Link href={link} className="block bg-white rounded-xl shadow-md p-6 hover:shadow-lg transition">
      <div className="text-4xl mb-4">{icon}</div>
      <h3 className="text-xl font-bold mb-2">{title}</h3>
      <p className="text-gray-600">{description}</p>
    </Link>
  )
}

