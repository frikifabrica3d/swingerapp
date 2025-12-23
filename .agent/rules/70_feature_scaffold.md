---
trigger: always_on
---

# SwingerApp — Feature Scaffold Rule (ALWAYS ON)

> **Objetivo:** estandarizar la creación de nuevas features sin romper arquitectura, dependencias ni naming.
> Esta rule define el “scaffold” obligatorio cuando se agrega una feature nueva.

---

## 0) Principio
Toda funcionalidad nueva vive en:

lib/features/<feature_name>/


❌ Prohibido crear “features” fuera de `lib/features/`.

---

## 1) Naming de la feature
- `feature_name` en **snake_case** (ej: `user_search`, `premium`, `post_boost`).
- Evitar nombres genéricos: `utils`, `common`, `shared_feature`.

---

## 2) Estructura mínima obligatoria (scaffold)
Al crear una nueva feature, SIEMPRE crear estas carpetas:

lib/features/<feature_name>/
├─ data/
│ ├─ datasources/
│ ├─ models/
│ ├─ mappers/
│ └─ repositories/
├─ domain/
│ ├─ entities/
│ ├─ repositories/
│ └─ usecases/
└─ presentation/
├─ providers/
├─ pages/
└─ widgets/


✅ Se permite crear archivos “vacíos” (placeholder) si la feature inicia pequeña,
pero **no** se permite saltarse capas.

---

## 3) Contratos primero (Domain-first)
Orden recomendado para crear la feature:

1) `domain/entities/*`
2) `domain/repositories/<feature>_repository.dart` (contrato)
3) `domain/usecases/*` (una acción por archivo)
4) `data/models/*` (DTO/Model)
5) `data/mappers/*` (Model ↔ Entity)
6) `data/datasources/*` (Firebase/HTTP/Local)
7) `data/repositories/<feature>_repository_impl.dart`
8) `presentation/providers/*`
9) `presentation/pages/*`
10) `presentation/widgets/*`

---

## 4) Reglas de responsabilidad por capa
### Domain
- Dart puro.
- ❌ No Flutter, ❌ no Firebase, ❌ no Riverpod.

### Data
- ÚNICO lugar que toca Firebase/SDKs externos (vía datasources).
- RepositoryImpl implementa el contrato del domain.

### Presentation
- Providers orquestan usecases.
- Pages renderizan UI.
- Widgets reutilizables solo de la feature.
- ❌ No usar Firebase directo.
- ❌ No importar `data/` desde `presentation/`.

---

## 5) Plantillas mínimas recomendadas
### 5.1 Repository contract (domain)
Archivo:
`lib/features/<feature>/domain/repositories/<feature>_repository.dart`

Debe:
- Definir métodos en términos de **entities** (domain), no models.

### 5.2 Repository impl (data)
Archivo:
`lib/features/<feature>/data/repositories/<feature>_repository_impl.dart`

Debe:
- Implementar el contrato del domain.
- Depender de datasources.
- Usar mappers.

### 5.3 Usecase (domain)
- Un usecase = un archivo.
- Debe llamar al repository del domain.
- Debe ser fácil de testear.

### 5.4 Provider (presentation)
- No lógica de negocio pesada.
- Solo coordina usecases + estado.

---

## 6) Integración con app (router/DI)
Al integrar la feature:
- Rutas en `lib/app/router/*` (si aplica).
- Providers en `lib/app/di/providers.dart` o en el `presentation/providers` de la feature según convención ya existente.
- Si necesita Firebase wiring → `lib/app/di/firebase_providers.dart` o datasource en `data/datasources`.

❌ Prohibido: meter lógica de feature dentro de `app/` más allá de router/di/bootstrap.

---

## 7) i18n desde el día 1 (si hay UI)
- Todo texto visible va a `core/l10n/arb/app_es.arb` y `app_en.arb`.
- ❌ Prohibido hardcodear strings en widgets/pages.

---

## 8) Checklist rápido antes de “dar por creada” la feature
- Scaffold completo creado (3 capas).
- Sin imports ilegales.
- Si hay UI → i18n ok.
- Si toca Firebase → solo en datasources.