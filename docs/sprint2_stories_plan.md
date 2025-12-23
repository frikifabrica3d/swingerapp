# 📋 SPRINT 2: STORIES - PLAN DE IMPLEMENTACIÓN

**Objetivo**: Implementar sistema completo de Stories (Estados tipo Instagram)

---

## Funcionalidades a Implementar

### 1. Crear Story
- Picker de imagen (cámara/galería)
- Caption opcional (texto)
- Upload a Storage
- Crear doc en Firestore con `expiresAt` (24h)
- Mostrar progress

### 2. Stories Tray (Bandeja)
- Lista horizontal de usuarios con stories activos
- Indicador visual de "visto/no visto"
- Click → abre Story Viewer
- Ordenado por: propios primero, luego resto

### 3. Story Viewer (Reproductor)
- Fullscreen
- Progress bar por story
- Tap left/right → prev/next story
- Tap hold → pause
- Swipe down → close
- Auto-progression (5seg por story)
- Marcar como visto al abrir
- Mostrar timestamp ("Hace 2h")

### 4. Story Viewers List
- Lista de usuarios que vieron mi story
- Mostrar avatar + nombre + timestamp
- Solo el owner puede ver viewers

### 5. Expiración
- Client filter: solo mostrar stories con `expiresAt > now`
- Backend cleanup: Cloud Function (futuro) elimina docs expirados

---

## Schema (YA DEFINIDO en `firebase_schema.md`)

```
stories/{storyId}
├─ id: string
├─ ownerUid: string
├─ mediaUrl: string
├─ mediaPath: string (Storage path)
├─ caption: string | null
├─ createdAt: timestamp
├─ expiresAt: timestamp (createdAt + 24h)
└─ viewers: subcollection
      └─ viewers/{uid}
           └─ viewedAt: timestamp
```

**Storage**: `users/{uid}/stories/{storyId}.jpg`

---

## Arquitectura

### Domain
- Entities: `Story`, `StoryView`
- Repository: `StoriesRepository`
- Usecases:
  - `create_story.dart`
  - `delete_story.dart`
  - `list_stories.dart` (para tray)
  - `list_story_viewers.dart`
  - `mark_story_viewed.dart`

### Data
- Datasources:
  - `stories_firestore_datasource.dart`
  - `stories_storage_datasource.dart`
- Models: `StoryModel`, `StoryViewModel`
- Mappers: `StoryMapper`
- Repository impl: `StoriesRepositoryImpl`

### Presentation
- Pages:
  - `stories_tray_page.dart`
  - `story_viewer_page.dart`
  - `create_story_page.dart`
- Providers:
  - `stories_provider.dart` (stream de stories)
  - `stories_controller.dart` (actions: create, delete, view)
- Widgets:
  - `story_bubble.dart` (círculo con avatar + indicador)
  - `story_progress_bar.dart` (barra progress lineal)
  - `story_viewer_controls.dart` (tap zones, gestures)

---

## Orden de Implementación

1. ✅ Schema ya documentado
2. ✅ i18n ya completo
3. ✅ Storage paths ya definidos
4. 🔄 Domain (entities, usecases, repository contract)
5. 🔄 Data (datasources, models, mappers, repository impl)
6. 🔄 Presentation (providers, pages, widgets)
7. 🔄 Navegación (agregar rutas si faltan)
8. 🔄 Testing básico

---

## Decisiones Técnicas

### 1. Expiración
- **Client-side**: Query con `where('expiresAt', isGreaterThan: now())`
- **Backend** (futuro): Cloud Function programada cada hora elimina stories expirados
- **Por qué**: Evita mostrar stories caducados sin esperar a backend

### 2. Viewers como Subcollection
- **Por qué**: Independiente del doc story, escalable, real-time listeners fáciles
- **Alternativa descartada**: Array `viewers: [uid1, uid2]` → no escala, no tiene timestamps

### 3. Story Order en Tray
- Propios primero (no vistos → grises, vistos → sin borde)
- Otros usuarios después (no vistos → colorful gradient, vistos → grises)

### 4. Auto-delete vs Soft-delete
- **Elegido**: Soft-delete (filtrar en client por `expiresAt`)
- **Backend cleanup** (futuro): elimina docs + Storage files
- **Por qué**: Permite analytics, backups, moderación

---

## Flujos Principales

### Flujo 1: Crear Story
```
/profile → FAB "+" → Create Story Page
→ Pick image (cámara/galería)
→ Añadir caption opcional
→ Upload a Storage (progress)
→ Crear doc Firestore
→ Redirect a Stories Tray (own story)
```

### Flujo 2: Ver Stories
```
Feed/Profile → Stories Tray (horizontal list)
→ Tap story bubble → Story Viewer (fullscreen)
→ Auto-progression 5seg
→ Tap left/right para prev/next
→ Swipe down para cerrar
→ Marca como visto (subcollection viewers/{uid})
```

### Flujo 3: Ver Viewers
```
My Story en Viewer → Tap "viewers count"
→ Bottom sheet con lista de viewers
→ Muestra avatar + nombre + "Hace Xh"
```

---

*Comenzando implementación...*
