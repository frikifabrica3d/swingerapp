---
description: 
---

# 04 — Firebase Setup (schema + rules + functions + fcm) — alineado al repo

## Objetivo
Configurar Firebase correctamente sin poner lógica crítica en el cliente.

---

## Steps

### 1) FlutterFire (si falta)
- `flutterfire configure`
- verificar `lib/firebase_options.dart`

---

### 2) Providers Firebase (DI)
En `lib/app/di/firebase_providers.dart`:
- FirebaseAuth provider
- FirebaseFirestore provider
- FirebaseStorage provider
- FirebaseFunctions provider (si se usa callable)
- (opcional) FirebaseMessaging, Crashlytics, Analytics

**Error frecuente**
- instanciar Firebase en 20 sitios distintos.

---

### 3) Bootstrap
En `firebase_bootstrap.dart`:
- initializeApp
- Crashlytics (si está activo)
- configuración inicial (si aplica)

---

### 4) Schema y contratos (docs primero)
Actualizar:
- `docs/firebase_schema.md` (colecciones, campos, índices, storage paths)
- `docs/api_contracts.md` (callables/HTTP, payloads, errores)

**Regla**
- No implementar Functions sin contrato documentado.

---

### 5) Rules (least privilege)
Definir reglas:
- Firestore:
  - ownership por uid
  - chat solo participants
  - swipes solo en ruta del usuario
  - matches creados solo por backend (si se implementa así)
- Storage:
  - uploads por uid
  - tamaño y mime
  - paths consistentes

**Problemas típicos**
- permitir writes demasiado amplios
- bloquear lecturas necesarias (rompe UI)

**Recomendación**
- probar con emuladores.

---

### 6) Emuladores (recomendado)
- `firebase emulators:start`

---

### 7) Validación
- probar flows críticos (auth, lectura de perfil, upload media básico)
- medir queries (paginación)

**Output esperado**
- Firebase integrado
- reglas mínimas seguras
- docs consistentes
