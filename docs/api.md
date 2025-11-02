# AquaPay Web3 - API Documentation

API REST para interactuar con los contratos de AquaPay.

Base URL: `http://localhost:8080/api/v1`

## Autenticación

Actualmente no requiere autenticación. En producción, implementar JWT o API keys.

## Endpoints

### Health Check

```
GET /health
```

Respuesta:
```json
{
  "status": "healthy",
  "service": "AquaPay Backend",
  "version": "1.0.0"
}
```

### Consumidores

#### Registrar Consumidor

```
POST /consumers
```

Body:
```json
{
  "ens_name": "casa123.aguapay.eth",
  "wallet": "0x...",
  "monthly_rate": "500000000000000000000"
}
```

#### Obtener Consumidor

```
GET /consumers/{consumer_id}
```

Respuesta:
```json
{
  "success": true,
  "data": {
    "consumer_id": 1,
    "ens_name": "casa123.aguapay.eth",
    "wallet": "0x...",
    "total_consumption": "25",
    "balance": "500000000000000000000",
    "is_active": true,
    "last_payment_date": 1234567890,
    "monthly_rate": "500000000000000000000"
  }
}
```

#### Obtener por ENS

```
GET /consumers/ens/{ens_name}
```

### Pagos

#### Realizar Pago

```
POST /payments
```

Body:
```json
{
  "consumer_id": 1,
  "amount": "1000000000000000000",
  "payment_method": "usdc",
  "ipfs_hash": "Qm..."
}
```

Respuesta:
```json
{
  "success": true,
  "data": {
    "tx_hash": "0x...",
    "status": "pending",
    "block_number": null,
    "gas_used": null,
    "error": null
  }
}
```

#### Batch Payment

```
POST /payments/batch
```

Body:
```json
[
  {
    "consumer_id": 1,
    "amount": "1000000000000000000",
    "payment_method": "usdc",
    "ipfs_hash": "Qm1..."
  },
  {
    "consumer_id": 2,
    "amount": "2000000000000000000",
    "payment_method": "dai",
    "ipfs_hash": "Qm2..."
  }
]
```

### Microcréditos

#### Aplicar para Préstamo

```
POST /microcredit/apply
```

Body:
```json
{
  "consumer_id": 1,
  "requested_amount": "1000000000000000000",
  "duration_days": 90,
  "reason": "Emergencia familiar"
}
```

#### Aprobar Préstamo

```
POST /microcredit/approve
```

Body:
```json
{
  "application_id": 1,
  "interest_rate": "300"
}
```

#### Pagar Préstamo

```
POST /microcredit/pay
```

Body:
```json
{
  "loan_id": 1,
  "amount": "1000000000000000000"
}
```

#### Contribuir al Fondo

```
POST /microcredit/fund/contribute
```

Body:
```json
{
  "amount": "10000000000000000000000"
}
```

### Ahorro Comunitario

#### Crear Cuenta

```
POST /savings/account/{consumer_id}
```

#### Depositar

```
POST /savings/deposit
```

Body:
```json
{
  "consumer_id": 1,
  "amount": "1000000000000000000"
}
```

#### Retirar

```
POST /savings/withdraw
```

Body:
```json
{
  "consumer_id": 1,
  "amount": "500000000000000000"
}
```

#### Obtener Balance

```
GET /savings/balance/{consumer_id}
```

Respuesta:
```json
{
  "success": true,
  "data": "1500000000000000000"
}
```

### ENS

#### Registrar Subdominio

```
POST /ens/register
```

Body:
```json
{
  "subdomain": "casa123",
  "resolver": "0x...",
  "owner": "0x...",
  "ttl": 86400
}
```

#### Resolver Nombre

```
GET /ens/resolve/{name}
```

Respuesta:
```json
{
  "success": true,
  "data": "0x..."
}
```

#### Reverse Resolve

```
GET /ens/reverse/{address}
```

### IPFS

#### Subir Archivo

```
POST /ipfs/upload
```

Body: `multipart/form-data` o JSON con base64

Respuesta:
```json
{
  "success": true,
  "data": "Qm..."
}
```

#### Obtener Archivo

```
GET /ipfs/{hash}
```

Respuesta: archivo raw o JSON

### Migraciones

#### Solicitar Migración

```
POST /migrations/request
```

Body:
```json
{
  "consumer_id": 1,
  "amount": "1000000000000000000",
  "source_chain": "scroll",
  "target_chain": "arbitrum",
  "source_tx_hash": "0x..."
}
```

#### Completar Migración

```
POST /migrations/complete
```

Body:
```json
{
  "request_id": 1,
  "target_user": "0x...",
  "target_consumer_id": 1
}
```

## Códigos de Estado

- `200` - OK
- `400` - Bad Request
- `404` - Not Found
- `500` - Internal Server Error

## Errores

```json
{
  "success": false,
  "error": "Descripción del error"
}
```

