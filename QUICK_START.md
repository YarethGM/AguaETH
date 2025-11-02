# ⚡ Quick Start - AquaPay Web3

## 🚀 Ejecutar en 3 Pasos

### 1️⃣ Frontend (REQUERIDO)
```powershell
cd frontend
npm run dev
```
✅ Abre: http://localhost:3000

### 2️⃣ Contratos (OPCIONAL)
```powershell
cd contracts
npx hardhat run scripts/deploy.local.ts
```

### 3️⃣ Probar (RECOMENDADO)
```powershell
cd contracts
npm test
```

---

## 📱 Ver en Acción

1. Abre tu navegador
2. Ve a: http://localhost:3000
3. Conecta tu wallet (MetaMask)
4. Explora el dashboard

---

## 🔥 Comando Todo-en-Uno

```powershell
# Terminal 1
cd frontend && npm run dev

# Terminal 2 (opcional)
cd contracts && npx hardhat run scripts/deploy.local.ts
```

---

## ❌ Problemas?

### Puerto ocupado?
```powershell
Stop-Process -Name node -Force
```

### No compila?
```powershell
cd contracts
Remove-Item -Recurse node_modules
npm install
npm run compile
```

---

**¡Listo! 💧**

Lee `EJECUTAR_TERMINAL.md` para más detalles.

