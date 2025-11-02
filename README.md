# 💧 AquaPay Web3

Sistema de Pagos Descentralizado para el Uso de Agua con tecnología Web3

## 🌍 Descripción General

AquaPay Web3 es una plataforma de pagos basada en blockchain para gestionar y cobrar el consumo de agua en zonas residenciales o comunitarias, ofreciendo inclusión financiera a personas sin acceso al sistema bancario tradicional.

## 🎯 Características Principales

- ✅ Pagos con stablecoins (USDC, DAI) en Scroll y Arbitrum
- ✅ Identidad digital con ENS (casa123.aguapay.eth)
- ✅ Microcréditos y ahorro comunitario (DeFi)
- ✅ Integración con WhatsApp, QR y NFC
- ✅ Transparencia total con contratos inteligentes
- ✅ Almacenamiento descentralizado con IPFS

## 🏗️ Arquitectura

```
aguapay-web3/
├── contracts/          # Contratos inteligentes Solidity
│   ├── scroll/        # Deploy en Scroll zkEVM
│   ├── arbitrum/      # Deploy en Arbitrum
│   └── shared/        # Contratos compartidos
├── backend/            # Backend Rust (Actix-web)
├── frontend/           # Frontend Next.js + TypeScript
├── ens-registrar/      # Gestión de subdominios ENS
└── ipfs-storage/       # Almacenamiento de facturas
```

## 🚀 Inicio Rápido

### Prerrequisitos

- Node.js >= 18
- Rust >= 1.70
- Git
- Wallet con ETH/Scroll/Arbitrum en testnet

### Instalación

```bash
# Clonar repositorio
git clone <repo-url>
cd aguapay-web3

# Instalar dependencias frontend
cd frontend
npm install

# Instalar dependencias contratos
cd ../contracts
npm install

# Build backend
cd ../backend
cargo build
```

### Configuración

1. Configurar variables de entorno:

```bash
# frontend/.env.local
NEXT_PUBLIC_SCROLL_RPC_URL=https://sepolia-rpc.scroll.io
NEXT_PUBLIC_ARBITRUM_RPC_URL=https://goerli-rollup.arbitrum.io/rpc
NEXT_PUBLIC_ENS_RESOLVER=0x...
WALLET_CONNECT_PROJECT_ID=your_project_id

# backend/.env
DATABASE_URL=postgresql://...
REDIS_URL=redis://...
SCROLL_RPC_URL=https://sepolia-rpc.scroll.io
ARBITRUM_RPC_URL=https://goerli-rollup.arbitrum.io/rpc
PRIVATE_KEY=your_private_key
```

### Deploy de Contratos

```bash
# Deploy en Scroll
npm run deploy:scroll

# Deploy en Arbitrum
npm run deploy:arbitrum
```

### Ejecutar Aplicación

```bash
# Desarrollo (todo junto)
npm run dev

# O por separado
npm run dev:backend  # Puerto 8080
npm run dev:frontend # Puerto 3000
```

## 📜 Contratos Inteligentes

### Scroll (zkEVM)
- `WaterPayment.sol` - Pagos y facturación
- `Microcredit.sol` - Sistema de microcréditos
- `CommunityFund.sol` - Fondo comunitario

### Arbitrum
- `ArbitrumWaterPayment.sol` - Versión optimizada
- `CompoundInterest.sol` - Interés compuesto
- `MigrationBridge.sol` - Bridge entre redes

## 🔐 Integración ENS

Cada usuario recibe un subdominio:
```
casa123.aguapay.eth
```

El backend registra y resuelve estos nombres automáticamente.

## 💰 Flujo de Pago

1. Usuario escanea QR o abre enlace en WhatsApp
2. Se conecta con wallet (MetaMask, WalletConnect)
3. Selecciona método de pago (stablecoin o fiat)
4. Transacción se ejecuta en Scroll o Arbitrum
5. Recibe comprobante IPFS
6. Sistema actualiza balance y consumo

## 🧪 Testing

```bash
# Tests unitarios
npm run test

# Tests de integración
npm run test:integration

# Coverage
npm run coverage
```

## 📊 Monitoreo

- Dashboard de transacciones
- Métricas de adopción
- Estado de contratos
- Alertas de seguridad

## 🤝 Contribuir

Ver [CONTRIBUTING.md](./CONTRIBUTING.md)

## 📄 Licencia

MIT License

## 🔗 Links

- [Documentación Completa](./docs)
- [API Reference](./docs/api.md)
- [Contratos Verificados](./docs/contracts.md)
- [Guía de Deploy](./docs/deploy.md)

## 💬 Contacto

- Email: contact@aguapay.eth
- ENS: aguapay.eth
- Twitter: @AquaPayWeb3

---

💧 Democratizando el acceso al agua con finanzas abiertas y tecnología blockchain.

