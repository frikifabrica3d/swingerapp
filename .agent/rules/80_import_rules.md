---
trigger: always_on
---

# SwingerApp — Import Rules (ALWAYS ON)

> **Objetivo:** prevenir acoplamientos y bugs por imports cruzados.
> Si un ejemplo viola estas reglas, **NO debe generarse**.

---

## 0) Regla base
Las dependencias correctas son:

- `presentation` → `domain`, `core`, `shared`
- `data` → `domain` + SDKs externos
- `domain` → Dart puro
- `core` → NO depende de `features`
- `shared` → NO depende de `features`
- `app` → puede orquestar todo (router/di/bootstrap)

---

## 1) PROHIBICIONES ABSOLUTAS

### 1.1 Domain NO puede importar
❌ `package:flutter/*`
❌ `package:firebase_*/*`
❌ `package:flutter_riverpod/*` (o state mgmt)
❌ `package:go_router/*`
❌ plugins (image_picker, permission_handler, etc.)
❌ cualquier cosa de `presentation/` o `data/`

### 1.2 Presentation NO puede importar
❌ `../data/*` o `features/<x>/data/*`
❌ datasources
❌ repository impl

### 1.3 Core y Shared NO pueden importar
❌ `features/*` (nunca)
❌ nada específico de una feature

---

## 2) IMPORTS PERMITIDOS POR CAPA

### 2.1 Domain (✅ permitido)
✅ `dart:*`
✅ `package:meta/meta.dart` (si aplica)
✅ `core/errors/*` (si tu arquitectura lo permite para Failure/Either)
✅ entidades/contratos dentro del domain

### 2.2 Data (✅ permitido)
✅ `domain/*`
✅ `core/*`, `shared/*` (si aplica)
✅ Firebase/SDKs externos SOLO aquí
✅ `data/models`, `data/mappers`, `data/datasources`

### 2.3 Presentation (✅ permitido)
✅ `domain/*`
✅ `core/*`
✅ `shared/*`
✅ Flutter/UI + state mgmt (Riverpod) SOLO aquí

### 2.4 App (✅ permitido)
✅ Puede importar `features/*` para wiring (router/DI/bootstrap)
✅ Puede importar `core/*`, `shared/*`

---

## 3) Ejemplos concretos

### 3.1 ✅ Correcto: Provider usa Usecase (presentation → domain)
`lib/features/auth/presentation/providers/auth_controller.dart`
- Importa: `auth_repository.dart` (domain) o `sign_in.dart` (usecase)
- NO importa: `auth_repository_impl.dart`

### 3.2 ❌ Incorrecto: Widget importando datasource (presentation → data)
`lib/features/feed/presentation/pages/home_feed_page.dart`
- NO puede importar: `feed_firestore_datasource.dart`

### 3.3 ✅ Correcto: RepositoryImpl usa datasource (data)
`lib/features/feed/data/repositories/feed_repository_impl.dart`
- Importa: `feed_firestore_datasource.dart` (data)
- Importa: `feed_repository.dart` (domain)

### 3.4 ❌ Incorrecto: Usecase importando Firebase (domain → Firebase)
`lib/features/posts/domain/usecases/create_post.dart`
- NO puede importar `firebase_firestore`

---

## 4) Regla anti “helpers globales”
❌ Prohibido crear `lib/utils/`, `lib/services/`, `lib/helpers/` fuera de `core/` o `shared/`.
Si algo es transversal:
- UI reutilizable → `shared/widgets`
- servicios reutilizables → `shared/services`
- utilidades puras → `core/utils`
- errores/config/logging/theme → `core/*`

---

## 5) Si el agente duda
Si no está 100% claro dónde debe vivir un import:
1) Elegir la opción que mantenga `domain` puro
2) Evitar que `presentation` toque `data`
3) Evitar que `core/shared` dependan de features
4) Si aún hay duda → detenerse y pedir confirmación
