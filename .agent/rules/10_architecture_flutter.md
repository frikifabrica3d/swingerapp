---
trigger: always_on
---

# SwingerApp — Architecture Rules (Feature-first + Clean-ish + Riverpod + go_router)

## 0) Objetivo
Mantener una arquitectura:
- Escalable (más features sin caos)
- Testeable (domain puro)
- Segura (lógica crítica fuera del cliente)
- Navegable por humanos y por agentes

---

## 1) Molde obligatorio por feature
Cada feature DEBE usar:

features/<feature>/
  data/
    models/
    datasources/
    mappers/
    repositories/
  domain/
    entities/
    repositories/
    usecases/
  presentation/
    providers/
    pages/
    widgets/

### Ventajas
- Separación real de responsabilidades
- Facilita tests y mocks
- Reduce regressions

### Desventaja (aceptada)
- Más archivos (pero menos caos)

---

## 2) Riverpod: patrón único (para que todo se parezca)
### 2.1 Reglas
- Providers en `presentation/providers/`.
- Controllers orquestan acciones; Widgets solo renderizan.
- Preferencia: `AsyncNotifier`/`Notifier` (o `StateNotifier` si ya está así).
- Estados explícitos (nunca “null magic”):
  - loading
  - error (Failure)
  - empty
  - data

### 2.2 Errores frecuentes
- Poner lógica de negocio en Widgets.
- Usar providers globales para cosas del feature (termina mezclado).

---

## 3) go_router: rutas centralizadas + guards
### 3.1 Fuente de verdad
- `lib/app/router/route_paths.dart` → constantes de paths
- `lib/app/router/app_router.dart` → configuración completa
- `lib/app/router/guards.dart` → guards centralizados

### 3.2 Guards obligatorios
- Auth guard:
  - si no hay sesión → `/sign-in`
- Onboarding guard:
  - sesión OK pero onboarding incompleto → `/onboarding`

### 3.3 Errores frecuentes
- Hardcodear strings de rutas en pantallas.
- No usar `route_paths.dart` (luego romperás deep links fácilmente).

---

## 4) i18n (core/l10n): reglas y wiring
### 4.1 Regla de oro
- Todo texto visible al usuario sale de ARB (no hardcode).

### 4.2 Estructura
- `lib/core/l10n/arb/app_es.arb`
- `lib/core/l10n/arb/app_en.arb`
- `lib/core/l10n/app_localizations.dart` (fachada opcional / helpers)
- (si usas gen-l10n) output en carpeta generada

### 4.3 Buenas prácticas
- Keys por feature: `auth.signIn.title`, `feed.empty.title`, etc.
- Mensajes de error: mapear Failures a textos i18n.
- Evitar keys “genéricas” que luego se vuelven ambiguas.

---

## 5) Errores y Failures: manejo consistente
- `core/errors/exceptions.dart` → exceptions tipadas (infra)
- `core/errors/failure.dart` → Failure (domain-friendly)
- `core/errors/error_mapper.dart` → Firebase/SDK → Failure

### Regla
- UI nunca muestra exception cruda.
- UI muestra mensajes “safe” (i18n) y loguea detalles (sin PII).

---

## 6) Logging, Crashlytics y Analytics
### 6.1 Logging transversal
- `core/logging/logger.dart` y `crashlytics_reporter.dart`
- Prohibido `print`.

### 6.2 Analytics como feature opcional (importante)
- Nadie llama `FirebaseAnalytics` directo desde UI.
- Se loguea a través de:
  - `features/analytics/domain/usecases/*`
  - nombres de eventos en `core/constants/analytics_events.dart`

Ventaja:
- Puedes “apagar” analytics sin tocar toda la app.
Desventaja:
- Un poco más de wiring (vale la pena).

---

## 7) Networking + interceptors (solo si aplica)
Tu repo incluye `app/interceptors/`:
- `auth_interceptor.dart`
- `logging_interceptor.dart`

Reglas:
- Nunca loggear tokens, passwords, emails completos, ubicaciones precisas.
- Logging debe ser “redactable” (mask).
- Si no usas Dio/HTTP con interceptores: mantenerlos como stubs o no instanciarlos.

---

## 8) Firestore performance (reglas anti-coste)
- Paginación obligatoria:
  - `orderBy + limit + startAfterDocument`
- Evitar lecturas masivas (especialmente feed/chat).
- Contadores agregados preferibles en backend.
- Estructuras idempotentes:
  - likes: doc id = uid
  - swipes: requestId opcional o doc por targetUid

Errores frecuentes:
- `get()` sin limit
- ordenar sin índice
- feed “global” sin ranking

---

## 9) Testing: estrategia mínima obligatoria
- Unit tests:
  - usecases
  - mappers
- Widget tests:
  - pantallas críticas (auth, deck, chat)
- Fixtures:
  - `test/fixtures/` como fuente única de mock data

---

## 10) Checklist rápido de arquitectura (si algo huele raro)
Si ves:
- UI importando `data/` → MAL
- entity con `fromJson` → MAL (eso es DTO)
- strings hardcoded → MAL
- match creado en cliente → MAL
- query sin paginación → MAL

Arreglar antes de seguir.
