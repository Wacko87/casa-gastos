# CasaGastos

Aplicación multiplataforma (**Backend Node.js + SQLite**, **Web React/Vite** y **App iOS nativa SwiftUI**) para llevar el control compartido de gastos del hogar, cuotas con fecha fin, recibos indefinidos y compras diarias.

## Características
- **Listas compartidas e invitaciones:** Registra tu cuenta, crea listas independientes (ej. *Casa*, *Invernadero*, *Piso compartido*) e invita a tu pareja o amigos por email o código de 8 caracteres.
- **Cuotas con fecha fin:** Calcula automáticamente cuántas cuotas quedan, el capital pendiente y el porcentaje amortizado (soporte mensual, bimestral, trimestral y anual).
- **Recibos indefinidos:** Luz, agua, fibra o seguros con prorrateo mensual en el balance.
- **Compras diarias:** Registro rápido, edición y filtrado por categorías.
- **Diseño Cristal Suave:** Modo claro y oscuro adaptativo en iOS (Swift 6 + SwiftUI) y Web responsive.

## Arranque en local

### 1. Backend
```bash
cd backend
npm install
npm start
# API y Web servidas en http://localhost:3001
```

### 2. Web (desarrollo)
```bash
cd web
npm install
npm run dev
```

### 3. App iOS (Xcode 16+ / iOS 17+)
```bash
cd ios
cp Config.example.xcconfig Config/Local.xcconfig
xcodegen generate
open CasaGastos.xcodeproj
```

## Docker
```bash
docker build -t casa-gastos:latest .
docker run -d -p 3001:3001 -v $(pwd)/data:/app/data casa-gastos:latest
```
