---
description: 
---

# 02 — Scaffold Feature (crear feature estándar sin errores)

## Objetivo
Crear un feature nuevo siguiendo el molde oficial (data/domain/presentation) y dejando stubs que compilan.

## Inputs
- `feature_name` (ej: `search`, `premium` futuro, `admin_tools` futuro)

---

## Steps

### 1) Crear estructura de carpetas
Crear:
- `lib/features/<feature_name>/data/{datasources,models,mappers,repositories}`
- `lib/features/<feature_name>/domain/{entities,repositories,usecases}`
- `lib/features/<feature_name>/presentation/{providers,pages,widgets}`

---

### 2) Domain stubs (primero)
Crear mínimo:
- entity principal
- repository abstract
- 1 usecase inicial (ej: `get_<feature>_state.dart` o la acción principal)

**Buenas prácticas**
- entity sin JSON
- usecase pequeño: una responsabilidad

---

### 3) Data stubs
Crear mínimo:
- DTO/model con `fromJson/toJson`
- datasource placeholder (Firestore/Storage/Functions según aplique)
- mapper DTO↔Entity
- repository_impl implementando repo del domain

**Error frecuente**
- saltarse mapper y devolver DTO a UI

---

### 4) Presentation stubs
Crear mínimo:
- controller/provider (AsyncNotifier recomendado)
- page principal `<feature>_page.dart` con estados:
  - loading/error/empty/data
- widgets base (si aplica)

**Regla**
- UI no accede a datasources

---

### 5) Router (si el feature tiene UI)
- agregar path en `route_paths.dart`
- agregar route en `app_router.dart`

---

### 6) Docs
- agregar tarea en `docs/tasks.md`
- si toca Firebase: preparar sección en `docs/firebase_schema.md`

---

### 7) Validación
- `dart format .`
- `flutter analyze`

**Output esperado**
- feature compila
- ruta abre pantalla stub
- no hay imports prohibidos
