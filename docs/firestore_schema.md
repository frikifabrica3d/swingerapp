# Firestore Database Schema - SwingerApp

Este documento describe el esquema completo de Firestore para la aplicación SwingerApp.

## Colecciones Principales

### 1. `users` Collection

**Ruta:** `/users/{uid}`

Almacena los perfiles de usuario con información básica y estadísticas del grafo social.

```typescript
{
  uid: string,                    // ID único del usuario (Firebase Auth UID)
  email: string,                  // Email del usuario
  fullName: string,               // Nombre completo
  username: string,               // Nombre de usuario único
  birthDate: Timestamp,           // Fecha de nacimiento
  createdAt: Timestamp,           // Fecha de creación de cuenta
  photoUrl?: string,              // URL de foto de perfil (opcional)
  bio?: string,                   // Biografía del usuario (opcional)
  isAdultVerified: boolean,       // Verificación de mayoría de edad
  onboardingStep: string,         // Paso actual del onboarding
  isOnboardingComplete: boolean,  // Onboarding completado

  // Consents
  consents: {
    termsAccepted: boolean,
    termsAcceptedAt?: Timestamp,
    privacyAccepted: boolean,
    privacyAcceptedAt?: Timestamp,
    legalNoticeAccepted: boolean,
    legalNoticeAcceptedAt?: Timestamp,
    marketingOptIn: boolean,
    marketingOptInAt?: Timestamp,
    cookiesAccepted: boolean,
    cookiesAcceptedAt?: Timestamp,
  },

  // Social graph counters (denormalized for performance)
  followersCount: number,         // Número de seguidores (default: 0)
  followingCount: number,         // Número de usuarios seguidos (default: 0)
}
```

**Índices requeridos:**
- `username` (ASC) - Para búsqueda de usuarios por username
- `createdAt` (DESC) - Para listar usuarios por fecha de creación

---

#### 1.1. `users/{uid}/following` Subcollection

**Ruta:** `/users/{uid}/following/{targetUid}`

Almacena la lista de usuarios que el usuario `uid` está siguiendo.

```typescript
{
  createdAt: Timestamp,  // Fecha en que se creó la relación de seguimiento
}
```

**Índices requeridos:**
- `createdAt` (DESC) - Para paginación ordenada por fecha

**Notas:**
- El ID del documento es el `targetUid` (usuario seguido)
- Se actualiza en batch junto con `followers` y contadores

---

#### 1.2. `users/{uid}/followers` Subcollection

**Ruta:** `/users/{uid}/followers/{followerUid}`

Almacena la lista de usuarios que están siguiendo al usuario `uid`.

```typescript
{
  createdAt: Timestamp,  // Fecha en que se creó la relación de seguimiento
}
```

**Índices requeridos:**
- `createdAt` (DESC) - Para paginación ordenada por fecha

**Notas:**
- El ID del documento es el `followerUid` (usuario que sigue)
- Se actualiza en batch junto con `following` y contadores

---

### 2. `posts` Collection

**Ruta:** `/posts/{postId}`

Almacena las publicaciones creadas por los usuarios.

```typescript
{
  id: string,                    // ID único del post (UUID v4)
  authorId: string,              // UID del autor
  content: string,               // Contenido de texto del post
  mediaUrls: string[],           // URLs de imágenes/videos (máx. 5)
  createdAt: Timestamp,          // Fecha de creación
  updatedAt?: Timestamp,         // Fecha de última actualización (opcional)

  // Engagement counters (denormalized for performance)
  likesCount: number,            // Número de likes (default: 0)
  commentsCount: number,         // Número de comentarios (default: 0)

  // Moderation flags
  isReported: boolean,           // Si ha sido reportado (default: false)
  isModerated: boolean,          // Si ha sido moderado (default: false)
}
```

**Índices requeridos:**
- `createdAt` (DESC) - Para feed ordenado por fecha
- `authorId` (ASC), `createdAt` (DESC) - Para posts de un usuario específico

---

#### 2.1. `posts/{postId}/likes` Subcollection

**Ruta:** `/posts/{postId}/likes/{uid}`

Almacena los likes de un post.

```typescript
{
  createdAt: Timestamp,  // Fecha en que se dio like
}
```

**Notas:**
- El ID del documento es el `uid` del usuario que dio like
- Se actualiza en batch junto con el contador `likesCount`

---

#### 2.2. `posts/{postId}/comments` Subcollection

**Ruta:** `/posts/{postId}/comments/{commentId}`

Almacena los comentarios de un post.

```typescript
{
  id: string,                    // ID único del comentario (UUID v4)
  postId: string,                // ID del post
  authorId: string,              // UID del autor del comentario
  content: string,               // Contenido del comentario
  createdAt: Timestamp,          // Fecha de creación

  // Moderation flags
  isReported: boolean,           // Si ha sido reportado (default: false)
  isModerated: boolean,          // Si ha sido moderado (default: false)
}
```

**Índices requeridos:**
- `createdAt` (DESC) - Para lista de comentarios ordenada por fecha

---

### 3. `blocks` Collection

**Ruta:** `/blocks/{blockId}`

Almacena las relaciones de bloqueo entre usuarios.

```typescript
{
  id: string,                    // ID único del bloqueo (UUID v4)
  blockerId: string,             // UID del usuario que bloquea
  blockedId: string,             // UID del usuario bloqueado
  reason: string,                // Razón del bloqueo
  createdAt: Timestamp,          // Fecha del bloqueo
}
```

**Índices requeridos:**
- `blockerId` (ASC), `createdAt` (DESC) - Para listar usuarios bloqueados por un usuario
- `blockedId` (ASC) - Para verificar si un usuario está bloqueado

**Notas:**
- Se usa para ocultar contenido del usuario bloqueado en el feed

---

### 4. `reports` Collection

**Ruta:** `/reports/{reportId}`

Almacena los reportes de contenido inapropiado.

```typescript
{
  id: string,                    // ID único del reporte (UUID v4)
  reporterId: string,            // UID del usuario que reporta
  reportedId: string,            // UID del usuario reportado
  contentType: string,           // Tipo de contenido: 'post' | 'comment' | 'profile'
  contentId: string,             // ID del contenido reportado
  reason: string,                // Razón del reporte
  details?: string,              // Detalles adicionales (opcional)
  createdAt: Timestamp,          // Fecha del reporte
  status: string,                // Estado: 'pending' | 'reviewed' | 'resolved'
  reviewedAt?: Timestamp,        // Fecha de revisión (opcional)
  reviewedBy?: string,           // UID del moderador (opcional)
}
```

**Índices requeridos:**
- `status` (ASC), `createdAt` (DESC) - Para listar reportes pendientes
- `reportedId` (ASC), `createdAt` (DESC) - Para ver reportes de un usuario

---

## Patrones de Diseño

### 1. Denormalización de Contadores

Para optimizar el rendimiento, se denormalizan los contadores en los documentos principales:

- **users:** `followersCount`, `followingCount`
- **posts:** `likesCount`, `commentsCount`

Estos contadores se actualizan mediante **batch writes** para mantener consistencia.

### 2. Batch Writes para Operaciones Atómicas

#### Follow/Unfollow

Al seguir a un usuario, se realizan 4 operaciones en un batch:
```typescript
batch.set(users/{fromUid}/following/{toUid}, { createdAt: serverTimestamp() });
batch.set(users/{toUid}/followers/{fromUid}, { createdAt: serverTimestamp() });
batch.update(users/{fromUid}, { followingCount: increment(1) });
batch.update(users/{toUid}, { followersCount: increment(1) });
```

#### Like/Unlike Post

Al dar like a un post, se realizan 2 operaciones en un batch:
```typescript
batch.set(posts/{postId}/likes/{uid}, { createdAt: serverTimestamp() });
batch.update(posts/{postId}, { likesCount: increment(1) });
```

### 3. Paginación Cursor-Based

Todas las listas paginadas usan `startAfterDocument()` en lugar de `startAfter(timestamp)` para evitar duplicados cuando varios documentos tienen el mismo timestamp.

Ejemplo:
```typescript
let query = collection.orderBy('createdAt', 'desc').limit(20);
if (lastDocSnapshot) {
  query = query.startAfterDocument(lastDocSnapshot);
}
```

### 4. Server Timestamps

Todos los campos de fecha usan `FieldValue.serverTimestamp()` para evitar problemas con relojes del cliente desincronizados.

---

## Límites y Restricciones

### Posts
- Contenido de texto: Máximo 5000 caracteres
- Media URLs: Máximo 5 imágenes/videos por post
- Tamaño de archivo: Máximo 5MB por imagen

### Comments
- Contenido de texto: Máximo 1000 caracteres

### Profile
- Bio: Máximo 500 caracteres
- Username: 3-20 caracteres, alfanumérico + guiones

### Pagination
- Límite por defecto: 20 documentos por página
- Límite máximo: 50 documentos por página

---

## Storage (Firebase Storage)

### Estructura de Rutas

#### Media de Posts
**Ruta:** `posts/{postId}/media/{mediaId}.{ext}`

Ejemplo:
```
posts/abc123/media/img_001.jpg
posts/abc123/media/img_002.jpg
```

#### Fotos de Perfil
**Ruta:** `users/{uid}/profile/avatar.jpg`

Ejemplo:
```
users/user123/profile/avatar.jpg
```

### Metadatos

Todos los archivos incluyen metadatos:
```typescript
{
  contentType: 'image/jpeg',
  customMetadata: {
    uploadedBy: uid,
    uploadedAt: timestamp,
  }
}
```

---

## Migración y Mantenimiento

### Contadores Desincronizados

Si los contadores se dessincronizan (debido a errores o fallas), se puede ejecutar un script de recuento:

```typescript
// Recount followers
const followersSnapshot = await db.collection('users/{uid}/followers').get();
await db.doc('users/{uid}').update({
  followersCount: followersSnapshot.size
});
```

### Limpieza de Datos Huérfanos

Se recomienda ejecutar periódicamente funciones de limpieza para:
- Eliminar posts sin autor (usuario eliminado)
- Eliminar likes/comments de usuarios eliminados
- Limpiar storage de media huérfana

---

**Última actualización:** 2025-12-23
**Versión del esquema:** 1.0
