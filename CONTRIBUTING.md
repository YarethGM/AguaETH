# Contributing to AquaPay Web3

¡Gracias por tu interés en contribuir a AquaPay Web3! 🎉

## 🚀 Cómo Contribuir

### 1. Fork y Clone

```bash
# Fork el repositorio en GitHub
git clone https://github.com/tu-usuario/aguapay-web3.git
cd aguapay-web3
```

### 2. Crear Rama

```bash
git checkout -b feature/tu-caracteristica
# o
git checkout -b fix/tu-correccion
```

### 3. Desarrollo

- Sigue las convenciones de código existentes
- Escribe tests para nuevas funcionalidades
- Actualiza documentación si es necesario

### 4. Testing

```bash
# Tests de contratos
cd contracts && npm run test

# Tests de backend
cd backend && cargo test

# Linter
npm run lint
```

### 5. Commit

Sigue [Conventional Commits](https://www.conventionalcommits.org/):

- `feat:` nueva funcionalidad
- `fix:` corrección de bug
- `docs:` cambios en documentación
- `refactor:` refactorización
- `test:` tests
- `chore:` tareas de mantenimiento

Ejemplo:
```bash
git commit -m "feat: agregar integración con Aave"
```

### 6. Push y Pull Request

```bash
git push origin feature/tu-caracteristica
```

Crea un Pull Request con:
- Descripción clara
- Screenshots si aplica
- Referencia a issues relacionados

## 📋 Checklist de PR

- [ ] Código compila sin errores
- [ ] Tests pasan
- [ ] No hay warnings de linting
- [ ] Documentación actualizada
- [ ] Commits siguen convenciones
- [ ] Descripción completa del PR

## 🏗️ Arquitectura

Ver [docs/architecture.md](./docs/architecture.md) para entender la estructura.

## 🧪 Testing

**Contratos:**
- Cobertura mínima: 80%
- Usar Hardhat/Foundry
- Mocking de contratos externos

**Backend:**
- Tests unitarios para cada módulo
- Tests de integración para APIs
- Fixtures para datos de prueba

**Frontend:**
- Tests de componentes
- E2E con Playwright (opcional)

## 📝 Documentación

- Código debe tener comentarios claros
- Actualizar README si cambia setup
- Documentar cambios breaking

## 🔐 Seguridad

Si encuentras vulnerabilidades:

1. **NO** las reportes en issues públicos
2. Contacta: security@aguapay.eth
3. Espera confirmación antes de divulgar

## 💬 Comunidad

- Discord: [link]
- Twitter: @AquaPayWeb3
- GitHub Discussions

## 📜 Código de Conducta

Sé respetuoso, inclusivo y constructivo. No toleramos:
- Acoso o discriminación
- Spam
- Comportamiento inapropiado

## 🙏 Gracias

Tu contribución ayuda a democratizar el acceso al agua con Web3. ¡Gracias!

