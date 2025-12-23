# SwingerApp — Decisions (ADR ligeros)

Este documento guarda **decisiones técnicas** importantes.
Objetivo: evitar “memoria tribal” y poder justificar por qué el proyecto está como está.

---

## Plantilla ADR
### ADR-XXXX — Título
- **Fecha:** YYYY-MM-DD
- **Estado:** Propuesto | Aprobado | Deprecado
- **Contexto:**
  - ¿Qué problema resolvemos?
  - ¿Qué restricciones tenemos?
- **Decisión:**
  - Qué se eligió exactamente.
- **Alternativas consideradas:**
  - Opción A (pros/contras)
  - Opción B (pros/contras)
- **Consecuencias:**
  - Impacto positivo
  - Impacto negativo
  - Riesgos y mitigación
- **Acciones:**
  - Checklist de pasos para aplicar la decisión

---

## ADR-0001 — Arquitectura feature-first + capas (data/domain/presentation)
- **Fecha:** 2025-01-01
- **Estado:** Aprobado
- **Contexto:** App grande tipo Instagram+Tinder. Riesgo de código acoplado y difícil de testear.
- **Decisión:** Usar `lib/features/<feature>/{data,domain,presentation}` con `core/` y `shared/`.
- **Alternativas:**
  - “Layer-first” global (data/domain/presentation para toda la app): difícil de navegar por producto.
  - “MVC rápido” todo junto: rápido al inicio, inmantenible a medio plazo.
- **Consecuencias:**
  - ✅ Escala por módulos, testable, control de dependencias.
  - ❌ Más archivos, más disciplina.
- **Acciones:**
  - Mantener reglas de importación (presentation no importa data; domain no importa Firebase/Flutter).

---

## ADR-0002 — Estado con Riverpod
- **Fecha:** 2025-01-01
- **Estado:** Aprobado
- **Contexto:** Necesitamos estado global, caching de providers y testabilidad.
- **Decisión:** Riverpod para state management (providers por feature).
- **Alternativas:**
  - Bloc: robusto, más boilerplate.
  - Provider clásico: menos potente, más propenso a errores en apps grandes.
- **Consecuencias:**
  - ✅ Menos boilerplate, buena testabilidad.
  - ❌ Requiere consistencia y convenciones.
- **Acciones:**
  - Definir patrón: providers + controller por feature.
  - Estados explícitos: loading/error/empty/success.

---

## ADR-0003 — Navegación con go_router + guards
- **Fecha:** 2025-01-01
- **Estado:** Aprobado
- **Contexto:** Rutas complejas + deep links + shell con bottom nav.
- **Decisión:** `go_router` centralizado en `lib/app/router/`.
- **Alternativas:**
  - Navigator 1.0 manual: más código y difícil de mantener.
  - AutoRoute: potente, añade generación y complejidad.
- **Consecuencias:**
  - ✅ Guards claros (auth/onboarding), rutas declarativas.
  - ❌ Hay que mantener route_paths y parámetros.
- **Acciones:**
  - `guards.dart` para auth/onboarding.
  - `route_paths.dart` como fuente única de verdad.

---

## ADR-0004 — Matching y ranking en backend (Cloud Functions)
- **Fecha:** 2025-01-01
- **Estado:** Aprobado
- **Contexto:** Consistencia, anti-abuso y seguridad.
- **Decisión:** Matching (swipes→match), ranking del feed y discovery, conteos críticos y moderación se ejecutan en backend.
- **Alternativas:**
  - Cliente decide match: inseguro e inconsistente.
  - Solo reglas Firestore: insuficiente para lógica compleja.
- **Consecuencias:**
  - ✅ Consistencia y control.
  - ❌ Más trabajo backend, deploy Functions.
- **Acciones:**
  - Definir contratos en `docs/api_contracts.md`.
  - Documentar colecciones/índices en `docs/firebase_schema.md`.

---

## ADR-0005 — i18n con ARB en core/l10n
- **Fecha:** 2025-01-01
- **Estado:** Aprobado
- **Contexto:** La app debe poder escalar a varios idiomas.
- **Decisión:** `core/l10n/arb/app_es.arb` y `app_en.arb`, sin strings hardcoded.
- **Consecuencias:**
  - ✅ Escala multi idioma, consistencia.
  - ❌ Más disciplina en UI.
- **Acciones:**
  - Crear keys estables y naming por feature.

---

## ADR-0006 — Testing: unit + widget + fixtures
- **Fecha:** 2025-01-01
- **Estado:** Aprobado
- **Contexto:** App con lógica compleja (swipes/chat/feed).
- **Decisión:** Testear usecases/mappers + widget tests para flujos clave. Fixtures reutilizables en `test/fixtures`.
- **Consecuencias:**
  - ✅ Menos regresiones.
  - ❌ Tiempo de mantenimiento de tests.
- **Acciones:**
  - Fixtures: user, post, match, message.
  - Mock datasources para repositories.

---

## ADR-0007 — Analytics como feature opcional
- **Fecha:** 2025-01-01
- **Estado:** Propuesto
- **Contexto:** Tracking de funnels y eventos, pero no bloquear MVP.
- **Decisión:** Preparar estructura `features/analytics/` y eventos en constants, activar tras MVP.
- **Consecuencias:**
  - ✅ No bloquea desarrollo inicial.
  - ❌ Menos visibilidad al inicio.
- **Acciones:**
  - Añadir eventos mínimos: sign_up, onboarding_complete, swipe, match, message_sent.

---
