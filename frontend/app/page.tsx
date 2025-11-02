'use client'

import { ConnectButton } from '@rainbow-me/rainbowkit'
import Link from 'next/link'
import { useAccount } from 'wagmi'

export default function Home() {
  const { isConnected } = useAccount()

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 to-cyan-50">
      {/* Header */}
      <header className="bg-white shadow-sm">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 flex justify-between items-center">
          <div className="flex items-center space-x-2">
            <div className="text-4xl">💧</div>
            <h1 className="text-2xl font-bold text-primary-600">AquaPay Web3</h1>
          </div>
          <ConnectButton />
        </div>
      </header>

      {/* Hero Section */}
      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16">
        <div className="text-center mb-16">
          <h2 className="text-5xl font-bold text-gray-900 mb-4">
            Democratizando el acceso al agua
          </h2>
          <p className="text-xl text-gray-600 mb-8">
            Con finanzas abiertas, pagos justos y tecnología blockchain
          </p>
          {isConnected && (
            <Link
              href="/dashboard"
              className="inline-block bg-primary-600 text-white px-8 py-3 rounded-lg hover:bg-primary-700 transition"
            >
              Ir al Dashboard
            </Link>
          )}
        </div>

        {/* Features Grid */}
        <div className="grid md:grid-cols-3 gap-8 mb-16">
          <FeatureCard
            icon="💳"
            title="Pagos Descentralizados"
            description="Paga tu consumo de agua con stablecoins en Scroll o Arbitrum"
          />
          <FeatureCard
            icon="🤝"
            title="Microcréditos"
            description="Accede a préstamos comunitarios con intereses justos"
          />
          <FeatureCard
            icon="💾"
            title="Ahorro Comunitario"
            description="Ahorra y gana intereses en stablecoins"
          />
          <FeatureCard
            icon="🌐"
            title="Identidad ENS"
            description="Tu identidad digital: casa123.aguapay.eth"
          />
          <FeatureCard
            icon="📊"
            title="Transparencia Total"
            description="Todas las transacciones verificables en blockchain"
          />
          <FeatureCard
            icon="🔄"
            title="Multi-chain"
            description="Migra entre Scroll y Arbitrum sin problemas"
          />
        </div>

        {/* How it Works */}
        <div className="bg-white rounded-2xl shadow-lg p-8 mb-16">
          <h3 className="text-3xl font-bold text-center mb-8">¿Cómo funciona?</h3>
          <div className="grid md:grid-cols-4 gap-6">
            <Step number="1" title="Conéctate" description="Conecta tu wallet (MetaMask, WalletConnect)" />
            <Step number="2" title="Regístrate" description="Obtén tu subdominio ENS único" />
            <Step number="3" title="Paga" description="Escanea QR, paga con stablecoin o fiat" />
            <Step number="4" title="Gestiona" description="Accede a microcréditos y ahorros" />
          </div>
        </div>

        {/* Network Info */}
        <div className="bg-gradient-to-r from-blue-600 to-cyan-600 text-white rounded-2xl p-8 text-center">
          <h3 className="text-3xl font-bold mb-4">Redes Soportadas</h3>
          <div className="flex justify-center space-x-8">
            <NetworkBadge name="Scroll zkEVM" />
            <NetworkBadge name="Arbitrum" />
          </div>
        </div>
      </main>

      {/* Footer */}
      <footer className="bg-gray-900 text-white py-8">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 text-center">
          <p>💧 AquaPay Web3 - Built with Web3 Technology</p>
        </div>
      </footer>
    </div>
  )
}

function FeatureCard({ icon, title, description }: { icon: string; title: string; description: string }) {
  return (
    <div className="bg-white rounded-xl shadow-md p-6 hover:shadow-lg transition">
      <div className="text-4xl mb-4">{icon}</div>
      <h3 className="text-xl font-bold mb-2">{title}</h3>
      <p className="text-gray-600">{description}</p>
    </div>
  )
}

function Step({ number, title, description }: { number: string; title: string; description: string }) {
  return (
    <div className="text-center">
      <div className="w-16 h-16 bg-primary-600 text-white rounded-full flex items-center justify-center mx-auto mb-4 text-2xl font-bold">
        {number}
      </div>
      <h4 className="font-bold mb-2">{title}</h4>
      <p className="text-gray-600 text-sm">{description}</p>
    </div>
  )
}

function NetworkBadge({ name }: { name: string }) {
  return (
    <div className="bg-white/20 backdrop-blur px-6 py-2 rounded-full">
      {name}
    </div>
  )
}

