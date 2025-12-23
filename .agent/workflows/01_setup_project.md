---
description: 
---

# 01 — Setup Project (Flutter + Firebase + Arquitectura + i18n)

## Objetivo
Dejar el repo listo para desarrollar features sin deuda técnica desde el inicio:
- estructura `lib/` correcta
- router + guards
- Riverpod listo
- Firebase bootstrap
- i18n funcionando
- docs base existentes

---

## Precondiciones
- Flutter instalado y funcionando.
- Proyecto creado con plataformas necesarias.
- `firebase_options.dart` generado (FlutterFire) o plan para generarlo.

---

## Steps (paso a paso)

### 1) Verificar entorno (diagnóstico)
Ejecutar:
- `flutter --version`
- `flutter doctor`

**Problemas típicos**
- Android toolchain incompleto
- Xcode/signing (en macOS)
- Java/JDK incorrecto

**Acción recomendada**
- Resolver antes de tocar arquitectura: evita falsos errores.

---

### 2) Confirmar estructura del repo
Verificar que existe:
- `lib/app/`
- `lib/core/`
- `lib/shared/`
- `lib/features/`
- `test/fixtures/`
- `docs/*.md` (plan/tasks/decisions/firebase_schema/api_contracts/release_notes/estructura)

**Error frecuente**
- Empezar features sin docs → luego todo se contradice.

---

### 3) Dependencias base (pubspec)
Dependencias mínimas recomendadas:
- `flutter_riverpod`
- `go_router`
- Firebase: `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`

Opcionales (no bloquean MVP):
- `firebase_messaging`, `firebase_crashlytics`, `firebase_analytics`

**Buenas prácticas**
- Agregar opcionales cuando se usen, no antes (reduce ruido).

---

### 4) i18n (gen-l10n) — wiring completo
#### 4.1 Crear `l10n.yaml` en raíz (si no existe)
Recomendación típica:
- input: `lib/core/l10n/arb`
- output: `lib/core/l10n/generated`

#### 4.2 Crear ARB mínimos
- `lib/core/l10n/arb/app_es.arb`
- `lib/core/l10n/arb/app_en.arb`

#### 4.3 Ejecutar generación
- `flutter gen-l10n`

**Errores frecuentes**
- keys duplicadas
- JSON inválido en ARB
- output path incorrecto

**Mitigación**
- validar ARB con formatter JSON
- mantener keys estables por feature

---

### 5) Router + Guards
- `route_paths.dart` con paths constantes
- `guards.dart`:
  - auth guard
  - onboarding guard
- `app_router.dart`:
  - Shell bottom nav: feed/discovery/reels/notifications/profile
  - subrutas: detalle post, perfil, chat, settings…

**Ventaja**
- Evitas navegación “ad hoc” en UI.

**Error frecuente**
- rutas hardcodeadas en páginas

---

### 6) Bootstrap (arranque limpio)
- `firebase_bootstrap.dart`: init Firebase, Crashlytics, etc.
- `app_startup.dart`: tareas de arranque (cache, permisos “soft”, etc.)
- `main.dart`: solo ensureInitialized + bootstrap + ProviderScope + runApp

**Error frecuente**
- meter lógica de negocio en `main.dart`.

---

### 7) Validación final
- `flutter pub get`
- `flutter analyze`
- (opcional) `flutter test` si hay suite

**Output esperado**
- app arranca
- rutas cargan pantalla placeholder
- i18n genera sin errores
- docs no están vacíos
