# Arquitectura del Sistema AquaPay Web3

## 📐 Visión General

AquaPay Web3 es un sistema distribuido multi-capa que combina blockchain con infraestructura tradicional.

```
┌─────────────────────────────────────────────────────────────┐
│                         Frontend                            │
│              (Next.js + React + Web3.js)                    │
│  - Wallet Integration                                       │
│  - ENS Name Resolution                                      │
│  - QR Code Generation                                       │
│  - Dashboard & Payments UI                                  │
└────────────────────────┬────────────────────────────────────┘
                         │ HTTP REST
┌────────────────────────▼────────────────────────────────────┐
│                      Backend API                            │
│                  (Rust + Actix-web)                         │
│  - Smart Contract Interaction                               │
│  - ENS Management                                           │
│  - IPFS Gateway                                             │
│  - Business Logic                                           │
└─────────────────┬──────────────┬────────────────────────────┘
                  │              │
         ┌────────▼────┐  ┌─────▼─────────┐
         │   Scroll    │  │   Arbitrum    │
         │   zkEVM     │  │               │
         │             │  │               │
         │ WaterPayment│  │ ArbitrumWater │
         │ Microcredit │  │ MigrationBridge│
         │ CommunitySav│  │               │
         └─────────────┘  └───────────────┘
```

## 🧩 Componentes

### 1. Frontend (Next.js)

**Tecnologías:**
- Next.js 14 (App Router)
- React 18
- Wagmi + Viem (Web3)
- RainbowKit (Wallet UI)
- TailwindCSS
- TypeScript

**Responsabilidades:**
- Interfaz de usuario
- Conexión de wallets
- Gestión de transacciones
- Visualización de datos on-chain

**Rutas:**
- `/` - Landing
- `/dashboard` - Panel principal
- `/pay` - Página de pago
- `/microcredit` - Microcréditos
- `/savings` - Ahorros

### 2. Backend (Rust)

**Tecnologías:**
- Rust 2021
- Actix-web
- Ethers-rs
- tokio (async runtime)

**Responsabilidades:**
- Proxy a contratos
- Caché de datos
- ENS resolution
- IPFS gateway
- Rate limiting
- Logging

**Módulos:**
- `blockchain.rs` - Cliente blockchain
- `ens.rs` - Resolución ENS
- `ipfs.rs` - Gateway IPFS
- `routes/` - Endpoints API
- `models.rs` - Estructuras de datos

### 3. Smart Contracts

#### Scroll zkEVM

**Contratos:**
- `WaterPayment.sol` - Pagos y facturación
- `Microcredit.sol` - Sistema de préstamos
- `CommunitySavings.sol` - Ahorro e interés

**Ventajas:**
- Gas barato
- Transacciones rápidas
- Compatibilidad EVM

#### Arbitrum

**Contratos:**
- `ArbitrumWaterPayment.sol` - Versión optimizada
- `MigrationBridge.sol` - Puente cross-chain

**Ventajas:**
- Batch transactions
- Multi-token support
- Optimizaciones de gas

## 🔄 Flujos Principales

### Flujo de Pago

```
1. Usuario escanea QR / recibe link WhatsApp
2. Frontend muestra pantalla de pago
3. Usuario selecciona método (USDC/DAI/Native)
4. Wallet conecta (MetaMask, WalletConnect)
5. Transacción se envía a Scroll/Arbitrum
6. Backend escucha evento on-chain
7. Actualiza estado en frontend
8. Genera comprobante IPFS
9. Usuario recibe confirmación
```

### Flujo de Microcrédito

```
1. Usuario solicita préstamo (app)
2. Backend registra aplicación
3. Admin revisa y aprueba
4. Contrato libera fondos
5. Usuario recibe stablecoin
6. Usuario paga en cuotas
7. Sistema calcula interés
8. Al completar, marca como pagado
```

### Flujo ENS

```
1. Usuario registra subdomain (backend)
2. Backend interactúa con ENS Registry
3. Configura Public Resolver
4. Asocia address del usuario
5. QR code muestra nombre ENS
6. Reverse lookup para resolver
```

## 📊 Almacenamiento

### On-Chain
- Datos de consumidores
- Pagos y transacciones
- Historial de préstamos
- Balances de ahorro

### Off-Chain
- Facturas detalladas (IPFS)
- Metadata ENS
- Cache de consultas frecuentes (Redis)

### Base de Datos (Opcional)
- Logs de auditoría
- Analytics
- Reportes offline

## 🔐 Seguridad

### Contratos
- ReentrancyGuard
- Access Control (Ownable)
- Input Validation
- Safe Math (Solidity 0.8+)
- Audits recomendados

### Backend
- CORS configurado
- Rate limiting (futuro)
- Input sanitization
- Secure key storage

### Frontend
- Wallet signatures
- No private keys
- HTTPS only
- CSP headers

## 🌐 Redes

### Testnets
- Scroll Sepolia
- Arbitrum Goerli

### Mainnets (Futuro)
- Scroll Mainnet
- Arbitrum One

## 📈 Escalabilidad

### Estrategias
1. **Batch Payments:** Procesar múltiples pagos
2. **L2 Solutions:** Scroll y Arbitrum son L2
3. **Caching:** Redis para datos frecuentes
4. **CDN:** Frontend assets en CDN
5. **IPFS:** Contenido distribuido

## 🧪 Testing

```
Unit Tests → Integration Tests → E2E Tests
    ↓              ↓                 ↓
Contracts      Backend API      User Flows
```

## 🚀 Deployment

### Producción
- Frontend: Vercel/Netlify
- Backend: AWS/DigitalOcean
- Contratos: Deploy scripts
- IPFS: Infura/Pinata
- DNS: ENS resolver

### Monitoreo
- The Graph (on-chain index)
- Analytics dashboard
- Error tracking (Sentry)
- Log aggregation

## 🔮 Futuras Mejoras

- [ ] Mobile app (React Native)
- [ ] WhatsApp Bot
- [ ] Integration DeFi (Aave, Compound)
- [ ] DAO governance
- [ ] Multi-signature admin
- [ ] Oracle integration (Chainlink)
- [ ] Anonymous payments (zkSNARKs)

