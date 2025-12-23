---
trigger: always_on
---

# SwingerApp — Architecture Guard Rule (ALWAYS ON)

> **Objetivo:** impedir de forma absoluta que el agente cree código, carpetas o patrones que rompan la arquitectura canónica del proyecto.
> Esta regla es **complementaria** a `00_project.md` y actúa como **guard rail** final.

---

## 0) Prioridad y alcance
- Esta regla es **ALWAYS ON**.
- Tiene prioridad sobre cualquier otra rule de estilo, productividad o refactor.
- Si existe conflicto entre una instrucción del usuario y esta regla → **DETENERSE** y pedir confirmación explícita.

---

## 1) Fuente única de verdad (NO NEGOCIABLE)
La siguiente estructura de `lib/` es **canónica, cerrada y definitiva**:

