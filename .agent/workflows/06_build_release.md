---
description: 
---

# 06 — Build Release (preparar entrega sin sorpresas)

## Objetivo
Generar builds estables y dejar evidencia en docs.

---

## Steps

### 1) Preparar release notes
Actualizar `docs/release_notes.md` con:
- Added / Changed / Fixed / Known Issues
- checklist QA
- artefactos generados

---

### 2) Quality gate
- `flutter analyze`
- `flutter test`

---

### 3) Smoke test manual (mínimo)
- Auth: sign in / sign up / logout
- Onboarding (si aplica)
- Discovery deck + swipe
- Match + chat
- Feed/posts (si aplica)
- Report/block
- Settings (delete account si existe)

---

### 4) Build
Según plataforma:
- Android:
  - `flutter build appbundle --release` (recomendado)
  - o `flutter build apk --release`
- iOS:
  - `flutter build ios --release` (requiere signing)
- Web:
  - `flutter build web --release`

---

### 5) Post-build
Anotar en `docs/release_notes.md`:
- versión
- fecha
- artefactos (AAB/APK, etc.)
- issues conocidos

**Output esperado**
- build reproducible
- release documentado
