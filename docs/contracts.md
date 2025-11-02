# AquaPay Web3 - Smart Contracts Documentation

## 📋 Contratos Desplegados

### Scroll zkEVM

#### WaterPayment
**Address:** Ver deployments/

**Funciones Principales:**
- `registerConsumer(string ensName, address wallet, uint256 monthlyRate)` - Registrar nuevo consumidor
- `makePayment(uint256 consumerId, string ipfsHash)` - Pago en ETH
- `makePaymentUSDC(uint256 consumerId, uint256 amount, string ipfsHash)` - Pago con USDC
- `makePaymentDAI(uint256 consumerId, uint256 amount, string ipfsHash)` - Pago con DAI
- `updateConsumption(uint256 consumerId, uint256 consumption)` - Actualizar consumo
- `withdrawBalance(uint256 consumerId, uint256 amount)` - Retirar balance

**Eventos:**
- `ConsumerRegistered(uint256 indexed consumerId, string ensName, address indexed wallet)`
- `PaymentReceived(uint256 indexed consumerId, uint256 indexed paymentId, uint256 amount, string ipfsHash)`
- `ConsumptionUpdated(uint256 indexed consumerId, uint256 consumption)`

#### Microcredit
**Funciones:**
- `applyForLoan(uint256 consumerId, uint256 requestedAmount, uint256 duration, string reason)`
- `approveLoan(uint256 applicationId, uint256 interestRate)`
- `makePayment(uint256 loanId, uint256 amount)`
- `markAsDefault(uint256 loanId)`
- `contributeToFund(uint256 amount)`

**Eventos:**
- `LoanApplicationCreated(uint256 indexed applicationId, uint256 indexed consumerId, uint256 requestedAmount)`
- `LoanApproved(uint256 indexed loanId, uint256 indexed consumerId, uint256 principal, uint256 interestRate)`
- `LoanCompleted(uint256 indexed loanId, uint256 indexed consumerId)`

#### CommunitySavings
**Funciones:**
- `createSavingsAccount(uint256 consumerId)`
- `deposit(uint256 consumerId, uint256 amount)`
- `withdraw(uint256 consumerId, uint256 amount)`
- `getBalance(uint256 consumerId)` - View
- `getAccruedInterest(uint256 consumerId)` - View

**Eventos:**
- `SavingsAccountCreated(uint256 indexed consumerId)`
- `DepositMade(uint256 indexed consumerId, uint256 amount, uint256 newBalance)`
- `InterestAccrued(uint256 indexed consumerId, uint256 interest, uint256 newBalance)`

### Arbitrum

#### ArbitrumWaterPayment
**Características adicionales:**
- Soporte multi-token dinámico
- Batch payments optimizados
- Gas optimization

**Funciones:**
- `registerConsumer(string ensName, address wallet, uint256 monthlyRate)`
- `registerConsumersBatch(string[] ensNames, address[] wallets, uint256[] monthlyRates)`
- `makePaymentToken(uint256 consumerId, address token, uint256 amount, string ipfsHash)`
- `makeBatchPayment(uint256[] consumerIds, address token, uint256[] amounts, string[] ipfsHashes)`
- `setAuthorizedToken(address token, bool authorized)`
- `getSupportedTokens()` - View

#### MigrationBridge
**Funciones:**
- `requestMigration(uint256 consumerId, uint256 amount, bytes32 sourceTxHash)`
- `completeMigration(uint256 requestId, address targetUser, uint256 targetConsumerId)`
- `cancelMigration(uint256 requestId)`
- `getMigration(uint256 requestId)` - View

## 🔐 Seguridad

### Checks Implementados

- ReentrancyGuard en todas las funciones de transferencia
- Ownable para funciones administrativas
- Validación de inputs
- Limits en batch operations
- SafeERC20 para transfers de tokens

### Parámetros Configurables

**WaterPayment:**
- `systemFeeBps` (default: 50 = 0.5%)
- `baseMonthlyRate` (default: 500 USDC)

**Microcredit:**
- `maxLoanAmount` (default: 1000 USDC)
- `minLoanAmount` (default: 10 USDC)
- `baseInterestRate` (default: 300 = 3% anual)
- `defaultPenaltyRate` (default: 500 = 5%)

**CommunitySavings:**
- `interestRateBps` (default: 200 = 2% anual)
- `minDeposit` (default: 1 USDC)
- `compoundFrequency` (default: 30 days)

## 🧪 Testing

```bash
cd contracts
npm run test
```

Cobertura de tests > 80% para funciones críticas.

## 📊 Gas Costs (Estimados)

| Función | Scroll | Arbitrum |
|---------|--------|----------|
| registerConsumer | ~150k | ~150k |
| makePaymentUSDC | ~80k | ~70k |
| makeBatchPayment (10) | ~400k | ~350k |
| applyForLoan | ~50k | ~45k |
| deposit | ~60k | ~55k |

## 🔄 Upgradeability

Actualmente no implementado. En producción considerar:
- Proxy patterns (UUPS, Transparent)
- Storage gaps
- Pausable functionality

## 🌐 Integración ENS

Los contratos utilizan nombres ENS como identificadores:
- Formato: `casa123.aguapay.eth`
- Resolución: Backend resuelve a address
- Validación: checksum y formato

## 📝 ABI Interfaces

Ver carpeta `contracts/artifacts/` después de compilar.

## 🔗 Links de Exploradores

Después del deploy, verificar en:
- Scroll: https://sepolia.scrollscan.com
- Arbitrum: https://goerli.arbiscan.io

