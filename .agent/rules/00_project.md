---
trigger: always_on
---

# SwingerApp — Project Rules (Always On)

## 0) Propósito de estas reglas
Estas reglas existen para:
- Evitar que el repo se “desordene” al crecer.
- Mantener una arquitectura consistente (feature-first por capas).
- Evitar errores típicos: imports cruzados, strings hardcoded, Firebase mal usado, queries caras, etc.
- Asegurar que cada cambio deja el proyecto más estable (DoD).

Si hay conflicto entre velocidad y consistencia: **gana consistencia**.

---

## 1) Visión del producto (qué estamos construyendo)
SwingerApp es una app móvil **Flutter/Dart** con backend **Firebase** que combina:

### 1.1 Modo Instagram (social)
- Perfil + edición
- Social graph (follow/unfollow, followers/following)
- Feed home (ranking + paginación)
- Posts (media + caption + likes + comments)
- Stories (efímeras)
- Reels (vídeo corto)
- Notificaciones (in-app + push)

### 1.2 Modo Tinder (dating)
- Discovery deck (candidatos)
- Swipes (like/pass; superlike/rewind futuros)
- Matches (lista + unmatch)
- Chat (threads + mensajes)

### 1.3 Seguridad y control
- Moderation (report/block)
- Settings (privacy, notifs, logout, delete account)

**Importante:**  
✅ Gratis (sin premium por ahora). Si un día se agrega, debe ser un feature aislado: `features/premium/`.

---

## 2) Estructura del repo (fuente de verdad)
La estructura de `lib/` está cerrada y es **obligatoria**:

- `lib/app/` → arranque, router, DI, bootstrap, interceptors
- `lib/core/` → infraestructura transversal: constants, config, errors, logging, theme, utils, widgets, l10n
- `lib/shared/` → piezas reutilizables cross-feature
- `lib/features/<feature>/` → todo el “producto”, feature-first por capas
- `test/fixtures/` → datos mock reutilizables (obligatorio para tests)

Cualquier propuesta de mover carpetas debe venir con:
- motivo real (problema concreto),
- alternativa considerada,
- impacto,
- y ADR en `docs/decisions.md`.

---

## 3) Documentación: lo que SIEMPRE debe estar sincronizado
Antes de tocar arquitectura/Firebase/rutas, revisar y mantener:

- `docs/plan.md` → alcance + roadmap
- `docs/tasks.md` → checklist vivo (operativo)
- `docs/decisions.md` → ADRs ligeros (decisiones importantes)
- `docs/firebase_schema.md` → schema Firestore/Storage/índices/reglas/Functions
- `docs/api_contracts.md` → contratos Cloud Functions
- `docs/release_notes.md` → changelog + checklist release
- `docs/estructura.md` → cómo se navega el repo + convenciones (para dev/agent)

Regla simple:
- Si cambias datos/contratos/rutas → **actualiza docs en el mismo cambio**.

---

## 4) Reglas de dependencias (la causa #1 de bugs en apps grandes)
### 4.1 Prohibiciones (no negociables)
- `domain/` **NO** importa Flutter, Firebase, Riverpod, go_router, ni plugins.
- `presentation/` **NO** importa `data/` directamente.
- `data/` es el único lugar que toca Firebase/HTTP/SDKs externos.

### 4.2 Permitidos
- `presentation/` → puede importar: `domain`, `core`, `shared`
- `data/` → puede importar: `domain` + Firebase/SDKs
- `domain/` → solo Dart puro (+ tipos neutrales de error si aplica)

### 4.3 Por qué esto evita errores
- Mantiene la UI “tonta”: menos crashes por side-effects.
- Permite tests reales (usecases sin Flutter).
- Evita acoplarte a Firebase en toda la base de código.

---

## 5) Lógica crítica fuera del cliente (seguridad + consistencia)
El cliente **solo envía intención** y renderiza resultados.

Debe ir a backend (**Cloud Functions + reglas + validación**) todo lo que sea:
- Matching (swipe A + swipe B => match)
- Ranking/selección de candidatos (discovery)
- Ranking/selección del feed (home feed)
- Conteos críticos/agregados
- Rate limiting / anti-abuso
- Moderación (flags, bloqueos con impacto global)
- Triggers de notificaciones (FCM)

Error frecuente:
- “el cliente crea matches” → inconsistencia, fraude, bugs difíciles.

---

## 6) i18n obligatorio desde el día 1 (para evitar deuda)
- Prohibido strings hardcoded en UI.
- Todo texto visible al usuario sale de `core/l10n` (ARB + AppLocalizations).
- `core/l10n/arb/app_es.arb` y `app_en.arb` son obligatorios.
- Si falta una key → se crea en ARB antes de mergear.

---

## 7) Definition of Done (DoD) — mínimo por cualquier cambio
Un cambio se considera “listo” solo si:

### 7.1 Calidad técnica
- Compila en debug.
- `flutter analyze` sin errores.
- `dart format .` aplicado.
- Tests relevantes pasan (`flutter test`) o N/A justificado.

### 7.2 Integridad arquitectónica
- No se violan import rules (presentation↔data, domain puro).
- No hay strings hardcoded en UI.
- Mappers/DTOs están en data, entities en domain.

### 7.3 Documentación
- Si toca Firebase/rutas/contratos → docs actualizadas.
- Si fue una decisión técnica relevante → ADR en `docs/decisions.md`.

---

## 8) Errores típicos (y cómo evitarlos)
- **Strings hardcoded** → luego romperás multi idioma: arreglarlo es caro.
- **UI hablando directo con Firebase** → acoplamiento + tests imposibles.
- **Queries sin paginación** → costos Firestore + lags.
- **Duplicar modelos** sin mapper → inconsistencias de campos.
- **No usar fixtures** → tests repetitivos, frágiles.
- **Logs con PII** → riesgo legal/privacidad.

---

## 9) Principio final
Si dudas dónde poner algo:
- Si es “producto” → `features/<feature>/...`
- Si es “transversal” → `core/...` o `shared/...`
- Si toca SDK externo → `data/...` (nunca en UI)