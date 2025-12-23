---
trigger: always_on
---

# SwingerApp — Agent Workstyle (cómo trabajar sin romper el repo)

## 0) Objetivo
Que cada cambio sea:
- pequeño
- revisable
- verificable
- alineado con reglas y docs

---

## 1) Método de trabajo (paso a paso)
### 1.1 Antes de tocar código
- Leer `docs/plan.md` para contexto del objetivo.
- Mirar `docs/tasks.md` para elegir una tarea.
- Si toca Firebase: revisar `docs/firebase_schema.md` y `docs/api_contracts.md`.

### 1.2 Implementación por capas (orden obligatorio)
1) domain (entities, repo interface, usecases)
2) data (models/DTO, datasource, mapper, repo impl)
3) presentation (providers/controllers, pages/widgets, i18n)
4) tests (unit/widget, fixtures)
5) docs (schema/contratos/decisions/tasks)

Motivo:
- reduce rework
- evita que UI “inventé” estructuras

---

## 2) Tamaño de cambio recomendado
- Evitar refactors masivos.
- Si un cambio toca > 20 archivos:
  - probablemente está mezclando responsabilidades
  - dividir en subtareas

---

## 3) Documentación obligatoria (cuando aplica)
- Si cambias rutas → `docs/estructura.md` o al menos `route_paths.dart` documentado.
- Si cambias schema/Functions → `docs/firebase_schema.md` / `docs/api_contracts.md`
- Si tomas decisión técnica relevante → ADR en `docs/decisions.md`

---

## 4) Seguridad y privacidad
- No introducir logs con PII.
- No exponer tokens o secrets.
- No copiar datos reales de usuarios en fixtures.

---

## 5) “Regla de duda”
Si algo no está claro:
- buscar en docs existentes primero,
- luego proponer decisión con pros/contras,
- y documentar ADR si modifica arquitectura.
