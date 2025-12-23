---
description: 
---

# 03 — Implement Story (end-to-end, sin romper arquitectura)

## Objetivo
Implementar una historia de usuario completa y verificable:
domain → data → presentation → tests → docs

## Inputs
- `feature_name`
- `story_id` (o nombre corto)
- descripción de la historia (qué hace + criterios de aceptación)

---

## Steps (paso a paso)

### 1) Definir historia (antes de codear)
Escribir (aunque sea breve):
- objetivo del usuario
- pantallas involucradas
- datos necesarios
- errores esperados
- impacto Firebase (colecciones/índices/Functions)
- definición de “done”

**Ventaja**
- reduce rework.

---

### 2) Domain
Crear/actualizar:
- entity (si falta)
- repository contract (métodos nuevos)
- usecase(s) (1 acción por archivo)

**Buenas prácticas**
- usecase retorna `Either<Failure, T>` o patrón equivalente
- failures definidos en core/errors

---

### 3) Data
Crear:
- DTOs + fromJson/toJson
- datasource(s):
  - Firestore / Storage / Functions según aplique
- mapper DTO ↔ entity
- repository_impl:
  - implementa domain repo
  - encapsula llamadas a datasources
  - mapea errores a Failure

**Matices importantes**
- Si es swipe/like/message: pensar en idempotencia.
- Si es feed/chat: paginación obligatoria.

---

### 4) Presentation
Crear:
- provider/controller
- páginas y widgets
- estados explícitos
- i18n:
  - agregar keys en ARB
  - regenerar l10n si aplica

**Errores frecuentes**
- strings hardcoded
- side-effects en build()

---

### 5) Router
- añadir rutas y parámetros
- confirmar guards (auth/onboarding)

---

### 6) Tests + Fixtures
- Unit tests: usecase(s) + mapper(s)
- Fixtures en `test/fixtures/`:
  - user/post/match/message según corresponda
- Mocks de datasources (no mockear UI primero)

**Ventaja**
- evita regresiones silenciosas.

---

### 7) Docs
- si cambia schema: `docs/firebase_schema.md`
- si hay Functions: `docs/api_contracts.md`
- si hubo decisión técnica: `docs/decisions.md`
- cerrar tarea en `docs/tasks.md`

---

### 8) Verificación final
- `flutter analyze`
- `flutter test`
- smoke test manual del flujo

**Output esperado**
- historia usable
- estable
- documentada
