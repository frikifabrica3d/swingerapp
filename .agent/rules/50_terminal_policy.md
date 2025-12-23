---
trigger: always_on
---

# SwingerApp — Terminal Policy (safe-by-default)

## 0) Objetivo
Evitar comandos destructivos o que cambien producción accidentalmente.

---

## 1) Regla general
- Preferir comandos de lectura/diagnóstico.
- No ejecutar comandos con efectos irreversibles sin plan y revisión.

---

## 2) Allow list (normalmente seguros)
### Flutter/Dart
- `flutter --version`
- `flutter doctor`
- `flutter pub get`
- `flutter analyze`
- `flutter test`
- `dart format .`
- `flutter gen-l10n`

### Firebase local / lectura
- `firebase --version`
- `firebase projects:list`
- `firebase use`
- `firebase emulators:start`
- `firebase emulators:exec`

---

## 3) Deny list (NO ejecutar sin revisión)
- `rm`, `del`, `rmdir`, `Remove-Item`
- `git reset`, `git checkout .`, `git clean`
- `firebase deploy`
- comandos que toquen credenciales o producción
- builds de release con signing sin plan

---

## 4) Buenas prácticas
- Antes de build/deploy: actualizar `docs/release_notes.md`.
- Mantener cambios pequeños y verificables.
- Si un comando deja un proceso corriendo (emuladores), indicar cómo detenerlo.
