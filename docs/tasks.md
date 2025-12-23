# SwingerApp — Tasks (Checklist vivo)

> Este archivo es el “tablero operativo” del proyecto.
Reglas:
- Cada tarea debe ser **pequeña**, verificable y con DoD claro.
- Al completar una tarea: marcar ✅ + anotar PR/commit si aplica.

---

## 0) Convenciones de tareas
Formato recomendado:
- [ ] **(Feature)** Título corto — resultado esperado
  - DoD:
    - [ ] Compila
    - [ ] Analyze OK
    - [ ] Tests OK / N/A
    - [ ] Docs actualizadas

---

## 1) Base del proyecto (Iteración 0)
- [ ] Estructura `lib/` (app/core/shared/features) creada y compilando
- [ ] `go_router` configurado (rutas base + shell + guards)
- [ ] Riverpod configurado (ProviderScope + patrón de providers)
- [ ] Theme base (dark + tokens + tipografía)
- [ ] L10n wiring + ARB es/en funcionando
- [ ] Interceptors (si hay HTTP/Dio): auth + logging
- [ ] Logging central + Crashlytics reporter (opcional en I0)

---

## 2) Firebase (Iteración 0)
- [ ] Proyecto Firebase creado y plataformas configuradas
- [ ] `flutterfire configure` aplicado (`firebase_options.dart`)
- [ ] Paquetes mínimos:
  - [ ] firebase_core
  - [ ] firebase_auth
  - [ ] cloud_firestore
  - [ ] firebase_storage
  - [ ] firebase_messaging (cuando toque)
- [ ] Reglas iniciales Firestore/Storage definidas (mínimo privilegio)
- [ ] `docs/firebase_schema.md` actualizado y consistente con reglas
- [ ] Cloud Functions scaffolding (cuando toque matching/ranking)

---

## 3) Auth (Iteración 1)
- [ ] UI SignIn + SignUp (validación + estados)
- [ ] `AuthRepository` + datasources + usecases
- [ ] Guards: si no auth → `/sign-in`
- [ ] Manejo de errores (Failure mapping)
- [ ] Tests básicos de usecases (sign in/out)

---

## 4) Onboarding (Iteración 1)
- [ ] Progreso onboarding persistido (Firestore + fallback local)
- [ ] Steps: foto, datos, intereses, ubicación, done
- [ ] Guard: auth OK pero onboarding incompleto → `/onboarding`
- [ ] Permisos solicitados “just in time”
- [ ] Tests: validadores y flujo mínimo

---

## 5) Profile (Iteración 1)
- [ ] MyProfilePage + EditProfilePage
- [ ] Upload de fotos a Storage + URLs en Firestore
- [ ] Preferencias base (discovery filters, privacidad)
- [ ] Tests: mapper perfil + validación de campos

---

## 6) Discovery + Swipes + Matches (Iteración 1)
- [x] Discovery deck UI (prefetch + empty/loading/error)
- [x] `get_candidates` (ideal: callable Function)
- [x] `send_swipe` (callable/trigger) idempotente
- [x] Match creado **solo backend**
- [x] Matches list UI + unmatch
- [ ] Notificación de match (in-app/push opcional)
- [x] Reglas + schema documentado

---

## 7) Chat (Iteración 1)
- [x] Threads list
- [x] Chat room con paginación de mensajes
- [x] Send message + read receipts mínimos
- [ ] Notificación de mensaje (push opcional)
- [ ] Moderación: bloquear impide chat

---

## 8) Social Graph (Iteración 2)
- [ ] Follow/unfollow
- [ ] Followers / Following pages
- [ ] Conteos consistentes (Functions/aggregations si hace falta)

---

## 9) Posts + Feed (Iteración 2)
- [ ] Crear post (media upload + caption)
- [ ] Post detail + comments (paginación)
- [ ] Like/unlike idempotente
- [ ] Feed home paginado + refresh (ranking preferible en backend)
- [ ] Notificaciones (like/comment/follow)

---

## 10) Stories (Iteración 2)
- [ ] Crear story + viewer
- [ ] Stories tray
- [ ] Expiración 24h (backend cleanup/TTL)
- [ ] Viewers list

---

## 11) Reels (Iteración 2)
- [ ] Feed vertical
- [ ] Like/unlike
- [ ] Watch time batched (opcional)
- [ ] Crear reel

---

## 12) Moderation (Iteración 1-2)
- [ ] Report user/post/story/reel/chat
- [ ] Block/unblock + lista bloqueados
- [ ] Rate limit básico (backend)
- [ ] Auditoría mínima (logs)

---

## 13) Settings (Iteración 1-2)
- [ ] Settings page
- [ ] Privacy settings
- [ ] Notifications settings (opt-in/out)
- [ ] Delete account (flujo seguro)
- [ ] Sign out

---

## 14) Analytics (Opcional)
- [ ] Feature analytics scaffolding
- [ ] Eventos base definidos + tracked en rutas clave

---

## 15) Release
- [ ] Checklist release ejecutado
- [ ] `docs/release_notes.md` actualizado
- [ ] Builds generados (android/ios según aplique)

---
