# SwingerApp — Plan del Proyecto (Roadmap + Alcance)

## 1) Visión y objetivo
SwingerApp es una app móvil **100% Flutter/Dart** con backend en **Firebase** que combina:
- **Instagram-like**: perfil, follow, feed, posts, stories, reels, notificaciones.
- **Tinder-like**: discovery en forma de deck, swipes, matches y chat.

**Objetivo principal (MVP):**
1) Un usuario se registra/inicia sesión.
2) Completa onboarding (perfil mínimo + preferencias).
3) Puede ver un feed básico y crear contenido (post/story/reel).
4) Puede descubrir perfiles (deck), hacer swipe y obtener matches.
5) Puede chatear con sus matches.
6) Puede reportar/bloquear (moderación mínima).
7) Puede configurar privacidad/ajustes básicos.

> Nota: **Sin premium** por ahora (todo gratis). La arquitectura deja lista la puerta para añadir monetización después sin reestructurar.

---

## 2) Principios de arquitectura (no negociables)
### 2.1 Feature-first + capas (Clean-ish)
- `lib/features/<feature>/{data,domain,presentation}`
- `domain` no importa Flutter/Firebase.
- `presentation` no importa `data` directamente.
- `data` implementa Firebase/Storage/Functions y mapea DTO ↔ entidades.

### 2.2 Estado y navegación
- Estado: **Riverpod** (consistente en todo el proyecto).
- Navegación: **go_router** (rutas centralizadas + guards).

### 2.3 Lógica crítica fuera del cliente
Se implementa en **Cloud Functions + reglas**:
- Matching (swipes → match)
- Ranking (feed/discovery)
- Contadores (likes, followers, métricas)
- Moderación (flags, rate limit, anti-abuso)
- Notificaciones (FCM, triggers)

El cliente solo:
- Solicita candidatos / envía intención (swipe, like, report…)
- Renderiza UI + estados (loading/error/empty/success)

---

## 3) Alcance funcional (completo por módulos)
### 3.1 Autenticación (Auth)
- Email/password (MVP) y opcional providers (Google/Apple) después.
- Observación de sesión (stream).
- Logout y recuperación (opcional en iteración 2).

### 3.2 Onboarding
- Foto(s) inicial(es), nombre, bio, edad, género, ubicación (si aplica).
- Intereses/tags.
- Preferencias para discovery (rango edad, distancia, etc.).
- Pedir permisos **solo cuando corresponda** (ubicación, notificaciones).

### 3.3 Perfil
- Ver/editar perfil.
- Gestión de fotos (Storage).
- Preferencias y privacidad visible.

### 3.4 Social graph (Instagram)
- Follow / unfollow
- Followers / Following
- Conteos consistentes (ideal con Functions o agregación)

### 3.5 Posts (Instagram)
- Crear post (foto/video) + caption
- Like/unlike (idempotente)
- Comentarios (paginados)
- Borrar post/comentario (según permisos)

### 3.6 Feed (Instagram)
- Feed home con paginación
- Orden/ranking (ideal Functions)
- Pull-to-refresh

### 3.7 Stories
- Crear story (24h)
- Ver stories, viewers
- Expiración por backend (scheduled cleanup / TTL)

### 3.8 Reels
- Feed vertical
- Like/unlike
- Métricas mínimas (watch time batched)

### 3.9 Discovery (Tinder)
- Deck de candidatos
- Filtros
- Prefetch para fluidez

### 3.10 Swipes
- Like / pass / (opcional: superlike, rewind después)
- Envío de swipe como intención → backend evalúa match

### 3.11 Matches
- Lista de matches
- Unmatch
- Estado (activo/bloqueado/reportado)

### 3.12 Chat
- Threads por match
- Mensajes paginados
- Read receipts (mínimo)
- Typing indicator (opcional iteración 2)

### 3.13 Notificaciones
- In-app notifications
- Push (FCM) para match, mensaje, follow, like/comment (configurable)

### 3.14 Moderación
- Report user/post/story/reel/chat
- Block/unblock
- Filtrado de contenido (mínimo) + escalable

### 3.15 Settings
- Ajustes de privacidad
- Preferencias (notificaciones, discovery)
- Delete account (flujo seguro)
- Sign out

---

## 4) I18n (internacionalización)
Se añade `core/l10n/`:
- ARB: `app_es.arb`, `app_en.arb`
- `AppLocalizations` y wiring en `MaterialApp.router`
Buenas prácticas:
- Strings **nunca hardcoded** en UI.
- Keys estables y descriptivas (`auth.signIn.title`, `feed.empty.title`).

---

## 5) Analytics (feature opcional)
Se deja “plug-in ready” como feature:
- `features/analytics/` para eventos, funnels y errores de producto.
- Eventos base definidos en `core/constants/analytics_events.dart`.

Se implementa cuando:
- tengamos MVP navegable y flujo estable.

---

## 6) Testing (estrategia)
- Unit tests: `domain/usecases` + mappers.
- Data tests: repositories con datasources mockeadas.
- Widget tests: pantallas clave (auth, discovery deck, chat room).
- Fixtures reutilizables en `test/fixtures/`.

---

## 7) Riesgos, problemas típicos y mitigación
### 7.1 Costes Firestore (lecturas/escrituras)
Riesgo: feed, chat y likes pueden disparar costos.
Mitigación:
- Paginación estricta.
- Estructuras idempotentes (`likes/{uid}`).
- Agregaciones por Functions si hace falta.
- Cache local selectiva (Isar/Hive) para lectura repetida.

### 7.2 Consistencia de match
Riesgo: si el cliente decide match, se rompe consistencia.
Mitigación:
- Match solo en backend (trigger/callable).
- Reglas estrictas y validación.

### 7.3 Moderación y abuso
Riesgo: spam, reports falsos, contenido sensible.
Mitigación:
- Rate limiting básico en Functions.
- Flags en docs + reglas de bloqueo.
- Logs y auditoría.

### 7.4 Escalabilidad de social graph
Riesgo: followers masivos.
Mitigación:
- Subcolecciones + conteos agregados.
- Consultas indexadas.

---

## 8) Hitos (roadmap por iteraciones)
### Iteración 0 — Base técnica
- Estructura `lib/` completa
- Router + guards
- Firebase bootstrap
- L10n wiring
- Docs base completos

### Iteración 1 — MVP usable
- Auth + Onboarding
- Profile + Preferences
- Discovery + Swipes + Matches + Chat (mínimo)
- Notificaciones básicas (match/mensaje)
- Moderación mínima (report/block)
- Settings básicas

### Iteración 2 — Social completo
- Posts + Feed + Comments + Likes
- Stories + viewers + expiración backend
- Reels + feed vertical
- Social graph completo (follow/followers)

### Iteración 3 — Calidad/crecimiento
- Search (opcional)
- Analytics feature
- Optimización costos/índices
- Observabilidad y mejoras UX

---

## 9) Definition of Done (DoD)
Para cerrar cualquier tarea/feature:
- Compila (debug).
- `flutter analyze` sin errores.
- Tests relevantes pasan (`flutter test` cuando aplique).
- Router actualizado (si hay pantallas).
- `docs/tasks.md` actualizado (checklist).
- Si toca Firebase: `docs/firebase_schema.md` + (si aplica) `docs/api_contracts.md`.

---
