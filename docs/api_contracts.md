# SwingerApp — API Contracts (Cloud Functions)

Este documento define los **contratos** de Cloud Functions (callable/HTTP).
Objetivo: frontend y backend se entienden sin ambigüedad.

Convenciones:
- Todas las funciones requieren **Auth** (salvo que se especifique lo contrario).
- Respuesta estándar:
  - `ok: true/false`
  - `data: {...}` si ok
  - `error: { code, message, details? }` si no ok
- Idempotencia: cuando aplique, usar `requestId`.

---

## 1) Callable: getDiscoveryCandidates
**Nombre:** `getDiscoveryCandidates`
**Propósito:** devolver candidatos rankeados para el deck (Tinder-like).
**Auth:** obligatorio

### Request
```json
{
  "limit": 20,
  "cursor": "opaque_string_optional",
  "filters": {
    "minAge": 18,
    "maxAge": 45,
    "maxDistanceKm": 50,
    "genders": ["female","male"],
    "interests": ["fitness","travel"]
  }
}



Response (ok)
{
  "ok": true,
  "data": {
    "candidates": [
      {
        "uid": "abc",
        "displayName": "Ana",
        "age": 28,
        "distanceKm": 5,
        "photos": ["https://..."],
        "bio": "..."
      }
    ],
    "nextCursor": "opaque_string_optional"
  }
}

Errores comunes

unauthenticated

failed-precondition (onboarding incompleto)

resource-exhausted (rate limit)

Buenas prácticas:

Filtrar bloqueados y ya swiped.

No exponer datos privados.

## 2) Trigger: onSwipeCreated
**Nombre:** `onSwipeCreated`
**Tipo:** Firestore Trigger (`onCreate` o `onWrite`)
**Path:** `users/{uid}/swipes/{targetUid}`
**Propósito:** procesar swipes, detectar matches y actualizar contadores.

### Lógica (Backend):
1. Detectar nuevo documento de swipe.
2. Verificar si es `like` o `superlike`.
3. Si es positivo:
   - Consultar si `targetUid` ya dio like a `uid` (`users/{targetUid}/swipes/{uid}`).
   - Si existe match mutuo:
     - Crear documento en `matches/{matchId}` (usando ID simétrico).
     - (Opcional) Enviar notificación push a ambos usuarios.
     - (Opcional) Actualizar estadísticas de "matches".
4. Validar límites server-side (si se requiere enforcement estricto).

### Notas:
- El cliente escribe directamente en Firestore para latencia mínima.
- Este trigger asegura la consistencia eventual de los matches.
- Si el cliente crea el match (optimistic), el trigger no debe duplicarlo (usar `create` o verificar existencia).

3) Callable: getHomeFeed

Nombre: getHomeFeed
Propósito: obtener feed rankeado (Instagram-like).
Auth: obligatorio

Request
{
  "limit": 20,
  "cursor": "opaque_string_optional"
}

Response
{
  "ok": true,
  "data": {
    "items": [
      { "type": "post", "postId": "p1" },
      { "type": "reel", "reelId": "r1" }
    ],
    "nextCursor": "opaque_string_optional"
  }
}

4) Callable: reportContent

Nombre: reportContent
Propósito: crear un reporte de moderación.
Auth: obligatorio

Request
{
  "targetType": "post",
  "targetId": "post_123",
  "reason": "spam",
  "details": "texto opcional"
}

Response
{
  "ok": true,
  "data": { "reportId": "rep_123" }
}


Buenas prácticas:

Rate limit (p.ej. X reports / hora).

Guardar auditoría para revisión.

5) Callable: blockUser / unblockUser

Nombre: blockUser, unblockUser
Propósito: bloquear/desbloquear usuario.

blockUser Request
{ "targetUid": "uid_destino" }

Response
{ "ok": true, "data": { "blocked": true } }


Impactos esperados:

Bloqueo elimina/inhabilita chats y evita discovery mutuo.

6) Callable: registerFcmToken / unregisterFcmToken

Propósito: registrar token FCM por dispositivo.

registerFcmToken Request
{
  "token": "fcm_token",
  "platform": "android",
  "appVersion": "1.0.0"
}

Response
{ "ok": true, "data": { "stored": true } }

7) Convención de códigos de error

unauthenticated: sin sesión

permission-denied: no permitido

invalid-argument: payload inválido

failed-precondition: falta onboarding / estado inconsistente

resource-exhausted: rate limit

internal: error inesperado

8) Recomendaciones operativas

Todas las funciones deben loguear:

uid, requestId, latencia, resultado.

Validar inputs con esquemas.

Mantener backwards compatibility cuando el cliente ya esté en producción.

Versionar cambios grandes (p.ej. submitSwipeV2) si rompe el contrato.


---

## `docs/release_notes.md`

```md
# SwingerApp — Release Notes (Changelog + Checklist)

Este archivo registra cambios por versión y sirve como checklist de release.

---

## 1) Convención de versionado
Recomendado: **SemVer** `MAJOR.MINOR.PATCH`
- MAJOR: cambios incompatibles
- MINOR: nuevas features compatibles
- PATCH: fixes sin cambios funcionales grandes

---

## 2) Template por release
## vX.Y.Z — YYYY-MM-DD
### 🎯 Objetivo del release
- (Ej: MVP Auth + Onboarding + Discovery básico)

### ✅ Added
- Feature/Module:
  - …

### 🔧 Changed
- …

### 🐛 Fixed
- …

### ⚠️ Known Issues
- …

### 🔒 Security / Privacy
- Cambios en reglas
- Cambios en permisos
- …

### 🧪 QA Checklist
- [ ] `flutter analyze` OK
- [ ] `flutter test` OK (o N/A)
- [ ] Smoke test manual:
  - [ ] Sign in / Sign up
  - [ ] Onboarding
  - [ ] Discovery deck (swipe)
  - [ ] Match + chat
  - [ ] Feed/posts (si aplica)
  - [ ] Report/block (si aplica)
  - [ ] Settings (logout/delete)
- [ ] Reglas Firestore/Storage revisadas
- [ ] Crashlytics/Logs sin errores críticos
- [ ] Build generado:
  - [ ] Android AAB/APK
  - [ ] iOS (si aplica)

### 📦 Artefactos
- Android:
  - Build: (ruta o referencia)
- iOS:
  - Build: (ruta o referencia)

---

## 3) Historial de releases
## v0.1.0 — (pendiente)
### 🎯 Objetivo del release
- Base técnica + estructura + docs.

### ✅ Added
- Estructura `lib/` feature-first.
- Router + guards.
- Firebase bootstrap.
- Docs base.

### ⚠️ Known Issues
- Pendiente MVP funcional.

---