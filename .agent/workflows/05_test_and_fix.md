---
description: 
---

# 05 — Test and Fix (estabilización incremental)

## Objetivo
Reducir bugs y deuda técnica por iteración, sin “parches” que rompen arquitectura.

---

## Steps

### 1) Ejecutar checks
- `flutter analyze`
- `flutter test`

---

### 2) Arreglar por prioridad (orden que evita perder tiempo)
1) errores de compilación
2) lints/analyze
3) tests
4) warnings/cleanup

---

### 3) Problemas típicos y soluciones

#### 3.1 Fallos de i18n
Causas:
- ARB inválido (JSON)
- keys duplicadas
- no se ejecutó `flutter gen-l10n`

Solución:
- corregir ARB
- ejecutar `flutter gen-l10n`

#### 3.2 Imports de capas rotos
Causa:
- presentation importando data

Solución:
- mover acceso a repository (domain) y providers

#### 3.3 Tests repetitivos o frágiles
Causa:
- sin fixtures

Solución:
- mover datos comunes a `test/fixtures/`

---

### 4) UX estados
Asegurar:
- loading/error/empty/data en pantallas principales

---

### 5) Docs
Si el arreglo cambia comportamiento importante:
- actualizar `docs/tasks.md`
- y `docs/decisions.md` si fue una decisión relevante

**Output esperado**
- analyze limpio
- tests estables
- repo más mantenible
