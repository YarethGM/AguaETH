# 📁 Estructura del Proyecto AquaPay Web3

```
aguapay-web3/
│
├── 📄 README.md                    # Documentación principal
├── 📄 LICENSE                      # MIT License
├── 📄 CONTRIBUTING.md              # Guía para contribuidores
├── 📄 package.json                 # Configuración root
├── 📄 Makefile                     # Comandos comunes
├── 📄 docker-compose.yml           # Docker services
├── 📄 .gitignore                   # Archivos ignorados por git
│
├── 📁 contracts/                   # Smart Contracts (Solidity)
│   ├── contracts/
│   │   ├── scroll/                 # Contratos para Scroll zkEVM
│   │   │   ├── WaterPayment.sol
│   │   │   ├── Microcredit.sol
│   │   │   └── CommunitySavings.sol
│   │   ├── arbitrum/               # Contratos para Arbitrum
│   │   │   └── ArbitrumWaterPayment.sol
│   │   └── shared/                 # Interfaces y contratos compartidos
│   │       ├── IWaterPayment.sol
│   │       └── MigrationBridge.sol
│   ├── scripts/
│   │   ├── deploy.scroll.ts        # Script deploy Scroll
│   │   └── deploy.arbitrum.ts      # Script deploy Arbitrum
│   ├── test/                       # Tests de contratos
│   ├── package.json
│   ├── hardhat.config.ts           # Config Hardhat
│   ├── tsconfig.json
│   └── env.example                 # Variables de entorno
│
├── 📁 backend/                     # Backend Rust (Actix-web)
│   ├── src/
│   │   ├── main.rs                 # Entry point
│   │   ├── config.rs               # Configuración
│   │   ├── models.rs               # Modelos de datos
│   │   ├── blockchain.rs           # Cliente blockchain
│   │   ├── ens.rs                  # Integración ENS
│   │   ├── ipfs.rs                 # Gateway IPFS
│   │   ├── routes.rs               # Route configuration
│   │   └── routes/
│   │       ├── consumers.rs        # Endpoints consumidores
│   │       ├── payments.rs         # Endpoints pagos
│   │       ├── microcredit.rs      # Endpoints microcréditos
│   │       ├── savings.rs          # Endpoints ahorros
│   │       ├── ens_route.rs        # Endpoints ENS
│   │       ├── ipfs_route.rs       # Endpoints IPFS
│   │       └── migrations.rs       # Endpoints migraciones
│   ├── Cargo.toml                  # Dependencias Rust
│   ├── Dockerfile
│   └── env.example                 # Variables de entorno
│
├── 📁 frontend/                    # Frontend Next.js
│   ├── app/
│   │   ├── layout.tsx              # Layout principal
│   │   ├── page.tsx                # Landing page
│   │   ├── providers.tsx           # Web3 providers
│   │   ├── globals.css             # Estilos globales
│   │   └── dashboard/
│   │       └── page.tsx            # Dashboard usuario
│   ├── components/                 # Componentes reutilizables
│   ├── lib/                        # Utilidades
│   ├── public/                     # Assets estáticos
│   ├── package.json
│   ├── next.config.js              # Config Next.js
│   ├── tailwind.config.js          # Config Tailwind
│   ├── tsconfig.json
│   ├── Dockerfile
│   └── env.example                 # Variables de entorno
│
├── 📁 docs/                        # Documentación
│   ├── GETTING_STARTED.md          # Guía inicio rápido
│   ├── api.md                      # API REST
│   ├── contracts.md                # Documentación contratos
│   └── architecture.md             # Arquitectura sistema
│
└── 📁 scripts/                     # Scripts auxiliares (opcional)
    ├── setup.sh
    └── test.sh
```

## 📊 Descripción de Carpetas

### contracts/
Contratos inteligentes en Solidity para Scroll y Arbitrum. Usa Hardhat para desarrollo, testing y deploy.

### backend/
API REST en Rust con Actix-web. Interactúa con contratos, resuelve ENS y sirve como gateway IPFS.

### frontend/
Aplicación web Next.js con React, Wagmi y RainbowKit. Interfaz de usuario completa para usuarios finales.

### docs/
Documentación técnica, guías y referencias del sistema.

## 🔑 Archivos Importantes

- `README.md` - Punto de entrada
- `.env.example` - Template de configuración
- `docker-compose.yml` - Orquestación servicios
- `Makefile` - Comandos automatizados

## 🚀 Flujo de Desarrollo

1. **Setup**: `make install`
2. **Desarrollo**: `make dev`
3. **Testing**: `make test`
4. **Deploy**: `make deploy`

## 📦 Dependencias

- **Node.js**: >= 18.0
- **Rust**: >= 1.70
- **PostgreSQL**: Opcional
- **Redis**: Opcional
- **Docker**: Para containers

