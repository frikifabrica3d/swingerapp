---
trigger: always_on
---

# SwingerApp — Coding Standards (Dart/Flutter)

## 0) Objetivo
Mantener el código:
- legible
- consistente
- testeable
- seguro (privacidad)
- fácil de modificar sin romper cosas

---

## 1) Convenciones de naming
- Archivos: `snake_case.dart`
- Clases: `PascalCase`
- Usecases: `verb_noun.dart` (ej: `create_post.dart`, `send_swipe.dart`)
- Providers: `*_provider.dart`
- Controllers: `*_controller.dart`

---

## 2) Estilo Dart/Flutter
- Null safety siempre.
- Preferir inmutabilidad (`final`).
- Evitar `dynamic` salvo `Map<String, dynamic>` en DTO.
- Separar UI de lógica (Widgets no orquestan negocio).

Errores frecuentes:
- Widgets enormes con lógica y side-effects.
- “helper functions” sueltas sin dueño (terminan duplicadas).

---

## 3) UI/UX: estados obligatorios
Cada pantalla debe manejar explícitamente:
- Loading
- Error (Failure)
- Empty
- Data

Reusar:
- `core/widgets/loading_state.dart`
- `core/widgets/error_state.dart`
- `core/widgets/empty_state.dart`

---

## 4) i18n: prohibido hardcodear
- Todo texto visible al usuario sale de `AppLocalizations`.
- Los errores se muestran con textos i18n (no exceptions).

---

## 5) Errores y logging
- Prohibido `print`.
- Usar `core/logging/logger.dart`.
- Reportar a Crashlytics con `crashlytics_reporter.dart` cuando aplique.
- Nunca loggear:
  - tokens
  - passwords
  - emails completos
  - ubicación precisa
  - mensajes privados

---

## 6) Modelos y mappers (para evitar inconsistencias)
- Domain entity:
  - sin `fromJson/toJson`
  - sin dependencias externas
- Data model/DTO:
  - `fromJson/toJson`
- Mapper:
  - convierte DTO ↔ Entity

Error frecuente:
- mezclar entity y model en un solo archivo.

---

## 7) Testing: mínima disciplina para no sufrir después
- Unit tests: usecases + mappers
- Widget tests: pantallas críticas
- Fixtures reutilizables en `test/fixtures/`

Regla:
- Si un test necesita el mismo user/post 3 veces → debe existir fixture.

---

## 8) Checklist de calidad por commit
- `dart format .`
- `flutter analyze`
- `flutter test` (si hay suite relevante)
- No strings hardcoded
- No imports prohibidos
