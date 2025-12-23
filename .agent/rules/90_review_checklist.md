---
trigger: always_on
---

# SwingerApp — Agent Review Checklist (ALWAYS ON)

> **Objetivo:** checklist obligatoria que el agente debe cumplir ANTES de proponer cambios o entregar PR-style output.
> Si no se puede cumplir, se debe explicar qué falta y por qué.

---

## 0) Scope
Aplica a:
- Cualquier cambio con código (Dart/Flutter)
- Cambios de arquitectura
- Cambios Firebase / Firestore / Storage / Functions
- Cambios de rutas / navegación
- Cambios que creen/modifiquen archivos dentro de `lib/`

---

## 1) Checklist Arquitectura (OBLIGATORIO)
- [ ] Respeté la estructura canónica de `lib/` (sin carpetas nuevas top-level).
- [ ] Si agregué feature nueva, tiene scaffold completo `data/domain/presentation`.
- [ ] No hay imports ilegales (domain puro, presentation no toca data, core/shared no dependen de features).
- [ ] Firebase SOLO aparece en datasources (o wiring permitido en app/di/bootstrap).

---

## 2) Checklist Calidad técnica (OBLIGATORIO)
- [ ] El cambio compila en debug (asumido por consistencia del código entregado).
- [ ] Código formateado (dart format) y sin errores obvios de análisis.
- [ ] No introduje warnings evitables (unused imports, dead code, etc.).

---

## 3) Checklist Producto / UX
- [ ] Si hay UI nueva o cambios de texto: NO hay strings hardcoded.
- [ ] i18n actualizado en `core/l10n/arb/app_es.arb` y `app_en.arb`.
- [ ] Los widgets nuevos están en `presentation/widgets` (de la feature) o `shared/widgets` si son cross-feature.

---

## 4) Checklist Firebase / Performance
Si el cambio toca Firestore:
- [ ] Queries paginadas si el conjunto puede crecer.
- [ ] Evité lecturas N+1 innecesarias (si aplica).
- [ ] No expuse lógica crítica al cliente si debe ir en backend (matching/ranking/moderación).

---

## 5) Checklist Documentación (según impacto)
Si cambié rutas/contratos/datos:
- [ ] Actualicé docs relevantes (plan/tasks/decisions/firebase_schema/api_contracts/release_notes/estructura) según `00_project.md`.
- [ ] Si fue decisión importante → agregué ADR en `docs/decisions.md` (o indiqué que hace falta).

---

## 6) Checklist Entrega (cómo responder)
Antes de responder al usuario con una propuesta:
- [ ] Indiqué claramente qué archivos se crean/modifican y dónde viven.
- [ ] Si hay riesgo/ambigüedad: lo señalé y propuse la alternativa segura.
- [ ] No propuse “refactors masivos” no solicitados.

---

## 7) Stop Conditions (DEBE DETENERSE)
El agente debe detenerse y pedir confirmación si:
- La petición requiere romper la estructura de `lib/`
- Requiere que presentation toque data directamente
- Requiere Firebase en domain/presentation/core/shared
- Requiere crear carpetas globales nuevas (utils/, services/, etc.)
- Requiere cambios estructurales sin ADR
