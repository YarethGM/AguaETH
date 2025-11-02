# 🚀 Guía de Inicio Rápido - AquaPay Web3

Esta guía te ayudará a configurar y ejecutar AquaPay Web3 en tu entorno local.

## 📋 Prerrequisitos

Antes de comenzar, asegúrate de tener instalado:

- **Node.js** >= 18.0.0
- **Rust** >= 1.70.0
- **Git**
- **MetaMask** o wallet compatible
- Cuenta en Scroll Sepolia y Arbitrum Goerli (para obtener testnet tokens)

## 🔧 Instalación

### 1. Clonar el Repositorio

```bash
git clone <repo-url>
cd aguapay-web3
```

### 2. Instalar Dependencias

#### Frontend
```bash
cd frontend
npm install
cd ..
```

#### Contratos
```bash
cd contracts
npm install
cd ..
```

#### Backend
```bash
cd backend
cargo build
cd ..
```

### 3. Configurar Variables de Entorno

Copia los archivos `.env.example` y configura tus variables:

```bash
# Contratos
cp contracts/.env.example contracts/.env

# Backend
cp backend/.env.example backend/.env

# Frontend
cp frontend/.env.example frontend/.env.local
```

**Importante:** Edita cada `.env` con tus valores reales:
- Private keys (NUNCA las subas a git)
- RPC URLs
- Contract addresses (después del deploy)
- API keys

### 4. Obtener Tokens de Testnet

Necesitarás tokens para pagar gas:

- **Scroll Sepolia:** https://sepolia.scroll.io/
- **Arbitrum Goerli:** https://goerlifaucet.com/

## 🏗️ Deploy de Contratos

### Deploy en Scroll Sepolia

```bash
cd contracts
npm run deploy:scroll
```

Esto desplegará:
- `WaterPayment`
- `Microcredit`
- `CommunitySavings`

Anota las direcciones de los contratos desplegados.

### Deploy en Arbitrum Goerli

```bash
npm run deploy:arbitrum
```

Esto desplegará:
- `ArbitrumWaterPayment`
- `MigrationBridge`

### Verificar Contratos

```bash
# Scroll
npm run verify:scroll -- <contract-address> <constructor-args>

# Arbitrum
npm run verify:arbitrum -- <contract-address> <constructor-args>
```

## 🏃 Ejecutar Aplicación

### Opción 1: Todo Junto

```bash
npm run dev
```

### Opción 2: Por Separado

#### Backend (Puerto 8080)
```bash
npm run dev:backend
# o
cd backend && cargo run
```

#### Frontend (Puerto 3000)
```bash
npm run dev:frontend
# o
cd frontend && npm run dev
```

### Frontend en el Navegador

Abre http://localhost:3000 y conecta tu wallet.

## 🧪 Testing

### Tests de Contratos

```bash
cd contracts
npm run test
```

### Compilar Contratos

```bash
npm run compile
```

### Coverage

```bash
npm run coverage
```

## 📡 Endpoints del Backend

El backend expone las siguientes APIs:

- `GET /api/v1/health` - Health check
- `POST /api/v1/consumers` - Registrar consumidor
- `GET /api/v1/consumers/{id}` - Obtener consumidor
- `POST /api/v1/payments` - Realizar pago
- `POST /api/v1/microcredit/apply` - Solicitar microcrédito
- `POST /api/v1/savings/deposit` - Depositar en ahorros
- `POST /api/v1/ens/register` - Registrar subdominio ENS
- Y más...

Ver documentación completa en `/docs/api.md`

## 🔐 Integración ENS

Para registrar subdominios ENS (.aguapay.eth), necesitas:

1. Ser owner del dominio `aguapay.eth`
2. Configurar registro en ENS Registry
3. Ejecutar comando de registro:

```bash
# Desde el backend o usando scripts
curl -X POST http://localhost:8080/api/v1/ens/register \
  -H "Content-Type: application/json" \
  -d '{
    "subdomain": "casa123",
    "resolver": "0x...",
    "owner": "0x..."
  }'
```

## 💡 Uso Básico

1. **Registrar Usuario:**
   - Conecta wallet
   - Ve a Dashboard → Registro
   - Recibe tu ENS subdomain

2. **Realizar Pago:**
   - Selecciona método (USDC, DAI, etc)
   - Ingresa cantidad
   - Confirma en wallet

3. **Solicitar Microcrédito:**
   - Completa aplicación
   - Espera aprobación
   - Recibe fondos

## 🐛 Troubleshooting

### Error: "Insufficient balance"
- Asegúrate de tener tokens de testnet suficientes

### Error: "Contract not found"
- Verifica que los contratos estén desplegados
- Revisa addresses en `.env`

### Error: "Network mismatch"
- Cambia a la red correcta en MetaMask
- Verifica RPC URLs

## 📚 Recursos Adicionales

- [Documentación API](./api.md)
- [Contratos](./contracts.md)
- [Arquitectura](./architecture.md)

## 🤝 Contribuir

Ver [CONTRIBUTING.md](../CONTRIBUTING.md)

## 📄 Licencia

MIT

