# Checklist de QA Manual - SwingerApp

Este checklist cubre todas las funcionalidades implementadas en los 4 slices verticales: Profile, Posts, Feed, y Social Graph.

---

## SLICE 1: Profile (Edición de Perfil)

### Navegación
- [ ] Desde "Mi Perfil" se puede acceder a la página de edición mediante botón "Editar Perfil"
- [ ] La ruta `/edit-profile` carga correctamente

### Formulario de Edición
- [ ] El formulario carga con los datos actuales del usuario
- [ ] Campo "Nombre completo" permite edición
- [ ] Campo "Bio" permite edición con contador de caracteres
- [ ] Validación: Nombre completo requiere mínimo 3 caracteres
- [ ] Validación: Bio tiene límite de 500 caracteres
- [ ] Contador de caracteres se actualiza en tiempo real en la bio

### Guardado de Cambios
- [ ] Botón "Guardar cambios" está deshabilitado si no hay cambios
- [ ] Botón se habilita cuando se modifica algún campo
- [ ] Loading indicator aparece durante el guardado
- [ ] Mensaje de éxito se muestra tras guardar correctamente
- [ ] Cambios se reflejan inmediatamente en la UI tras guardar
- [ ] Errores de guardado se muestran con mensaje claro

### Confirmación de Salida
- [ ] Alert de confirmación aparece al intentar salir con cambios sin guardar
- [ ] Opción "Quedarse" cancela la navegación
- [ ] Opción "Salir" descarta los cambios y sale

### Edge Cases
- [ ] Editar con conexión intermitente muestra error apropiado
- [ ] No se pueden guardar espacios en blanco como nombre
- [ ] Bio con emojis se guarda y muestra correctamente

---

## SLICE 2: Posts (Creación con Media, Likes, Comentarios)

### Creación de Posts

#### Navegación
- [ ] Botón "+" en el AppBar del feed navega a `/create-post`
- [ ] La página de creación de post se carga correctamente

#### Texto
- [ ] Campo de texto permite escribir hasta 5000 caracteres
- [ ] Contador de caracteres se actualiza en tiempo real
- [ ] Validación: No se puede publicar post vacío
- [ ] Validación: No se puede exceder 5000 caracteres

#### Media (Fotos)
- [ ] Botón "Agregar foto" abre selector de fuente (cámara/galería)
- [ ] Seleccionar "Cámara" abre la cámara del dispositivo
- [ ] Seleccionar "Galería" abre el selector de imágenes
- [ ] Se pueden agregar hasta 5 fotos máximo
- [ ] Preview de fotos se muestra correctamente en grid
- [ ] Botón "X" en cada foto permite eliminarla
- [ ] Orden de las fotos se mantiene tras agregar/eliminar
- [ ] Límite de 5 fotos se respeta (botón "Agregar foto" se oculta)

#### Publicación
- [ ] Botón "Publicar" se deshabilita durante la carga
- [ ] Progress bar muestra progreso de subida de media
- [ ] Post se publica correctamente con texto + fotos
- [ ] Post se publica correctamente solo con texto
- [ ] Post se publica correctamente solo con fotos
- [ ] Navegación automática al feed tras publicar
- [ ] Nuevo post aparece en el feed inmediatamente

#### Errores
- [ ] Error de subida de foto muestra mensaje claro
- [ ] Fallo en publicación muestra error y permite reintentar
- [ ] Fotos subidas se limpian del storage si falla la publicación
- [ ] Límite de tamaño de archivo (5MB) se valida correctamente

### Likes

#### Funcionalidad Básica
- [ ] Icono de corazón aparece en PostCard
- [ ] Click en corazón vacío da like (optimistic UI)
- [ ] Corazón se llena inmediatamente al dar like
- [ ] Contador de likes se incrementa inmediatamente
- [ ] Click en corazón lleno quita like
- [ ] Contador de likes se decrementa inmediatamente

#### Optimistic UI y Rollback
- [ ] Like se registra correctamente en Firestore
- [ ] Si falla el like, UI hace rollback al estado anterior
- [ ] Estado del like persiste tras recargar la página
- [ ] No se pueden dar múltiples likes al mismo post

#### Edge Cases
- [ ] Like funciona en PostCard del feed
- [ ] Like funciona en página de detalle del post
- [ ] Like sin conexión muestra error y hace rollback

### Comentarios

#### Navegación
- [ ] Click en número de comentarios navega a página de comentarios
- [ ] Click en ícono de comentario navega a página de comentarios
- [ ] Ruta `/posts/{postId}/comments` se carga correctamente

#### Visualización de Comentarios
- [ ] Lista de comentarios se carga correctamente
- [ ] Cada comentario muestra: avatar, nombre, contenido, timestamp
- [ ] Timestamp usa formato "timeAgo" (hace 5m, hace 2h, etc.)
- [ ] Avatar del autor se obtiene de su perfil
- [ ] Lista vacía muestra mensaje "Sin comentarios aún"

#### Creación de Comentarios
- [ ] Campo de texto fijo en la parte inferior (SafeArea)
- [ ] Campo de texto permite escribir hasta 1000 caracteres
- [ ] Botón de envío se habilita solo con texto válido
- [ ] Comentario se publica al presionar botón
- [ ] Nuevo comentario aparece inmediatamente en la lista
- [ ] Campo de texto se limpia tras publicar
- [ ] Contador de comentarios del post se incrementa

#### Paginación
- [ ] Se cargan 20 comentarios inicialmente
- [ ] Scroll cerca del final carga más comentarios
- [ ] Loading indicator aparece al cargar más comentarios
- [ ] No se cargan comentarios duplicados
- [ ] Scroll position se mantiene al cargar más

#### Pull-to-Refresh
- [ ] Pull down refresca la lista de comentarios
- [ ] Indicador de refresh aparece durante la recarga
- [ ] Lista se actualiza con nuevos comentarios

#### Edge Cases
- [ ] Comentario con emojis se muestra correctamente
- [ ] Comentario largo (1000 chars) se muestra completo
- [ ] Autor eliminado muestra placeholder en comentario

---

## SLICE 3: Feed (Lista Paginada con Refresh)

### Visualización del Feed

#### Carga Inicial
- [ ] Feed se carga al abrir la app
- [ ] Loading indicator aparece durante carga inicial
- [ ] Se cargan 10 posts inicialmente
- [ ] Posts se ordenan por fecha (más reciente primero)

#### PostCard
- [ ] Cada post muestra: avatar autor, nombre, contenido, timestamp, media, likes, comentarios
- [ ] Avatar del autor se carga desde su perfil
- [ ] Nombre del autor se muestra correctamente
- [ ] Timestamp usa formato "timeAgo"
- [ ] Media (fotos) se muestran en grid
- [ ] Botones de like y comentar están presentes
- [ ] Contadores de likes y comentarios son correctos

### Paginación Infinita

#### Scroll-based Loading
- [ ] Al scrollear cerca del final (200px) se cargan más posts
- [ ] Loading indicator aparece al cargar más posts
- [ ] Se cargan 10 posts adicionales por página
- [ ] No se cargan posts duplicados
- [ ] Scroll position se mantiene al cargar más
- [ ] Cuando no hay más posts, no se muestra loading indicator

#### Estado de Paginación
- [ ] Variable `hasMore` se actualiza correctamente
- [ ] No se hacen requests adicionales cuando `hasMore = false`
- [ ] No se hacen múltiples requests simultáneos

### Pull-to-Refresh
- [ ] Pull down en el feed muestra indicador de refresh
- [ ] Feed se recarga desde el inicio
- [ ] Paginación se resetea correctamente
- [ ] Posts nuevos aparecen tras el refresh

### Filtrado de Usuarios Bloqueados
- [ ] Posts de usuarios bloqueados NO aparecen en el feed
- [ ] Bloquear a un usuario remueve sus posts del feed actual
- [ ] Desbloquear permite ver sus posts nuevamente

### Estados
- [ ] Estado vacío muestra mensaje "Sin publicaciones"
- [ ] Estado de error muestra mensaje y botón "Reintentar"
- [ ] Click en "Reintentar" recarga el feed

### Edge Cases
- [ ] Feed con conexión intermitente maneja errores correctamente
- [ ] Posts sin media se muestran solo con texto
- [ ] Posts con múltiples fotos muestran grid correctamente

---

## SLICE 4: Social Graph (Follow/Unfollow, Listas)

### Follow/Unfollow

#### Botón de Follow en Perfil
- [ ] Botón "Seguir" aparece en perfil de otro usuario
- [ ] Click en "Seguir" cambia estado a "Siguiendo" inmediatamente
- [ ] Operación se completa en Firestore correctamente
- [ ] Click en "Siguiendo" cambia estado a "Seguir"
- [ ] Botón NO aparece en el perfil propio

#### Optimistic UI
- [ ] Estado cambia inmediatamente al hacer click
- [ ] Si falla la operación, estado hace rollback
- [ ] Loading indicator aparece durante la operación

#### Contadores
- [ ] Contador "Seguidores" se incrementa al recibir un follow
- [ ] Contador "Siguiendo" se incrementa al seguir a alguien
- [ ] Contadores se decrementan correctamente al unfollow
- [ ] Contadores se actualizan en tiempo real en el perfil

#### Batch Writes
- [ ] Follow crea 2 edges (following + followers) en un batch
- [ ] Follow actualiza 2 contadores en el mismo batch
- [ ] Operación es atómica (todo o nada)

### Lista de Seguidores

#### Navegación
- [ ] Click en contador "Seguidores" navega a `/followers/{uid}`
- [ ] Ruta se carga correctamente

#### Visualización
- [ ] Lista muestra usuarios que siguen al perfil
- [ ] Cada item muestra: avatar, nombre, bio (si existe)
- [ ] Click en un usuario navega a su perfil
- [ ] Lista vacía muestra "Sin seguidores"

#### Paginación
- [ ] Se cargan 20 usuarios inicialmente
- [ ] Scroll cerca del final carga más usuarios
- [ ] Loading indicator aparece al cargar más
- [ ] Orden por fecha de follow (más reciente primero)
- [ ] No se cargan usuarios duplicados

#### Pull-to-Refresh
- [ ] Pull down refresca la lista
- [ ] Lista se actualiza con nuevos seguidores

### Lista de Siguiendo

#### Navegación
- [ ] Click en contador "Siguiendo" navega a `/following/{uid}`
- [ ] Ruta se carga correctamente

#### Visualización
- [ ] Lista muestra usuarios que el perfil sigue
- [ ] Cada item muestra: avatar, nombre, bio (si existe)
- [ ] Click en un usuario navega a su perfil
- [ ] Lista vacía muestra "No sigues a nadie"

#### Paginación
- [ ] Se cargan 20 usuarios inicialmente
- [ ] Scroll cerca del final carga más usuarios
- [ ] Loading indicator aparece al cargar más
- [ ] Orden por fecha de follow (más reciente primero)
- [ ] No se cargan usuarios duplicados

#### Pull-to-Refresh
- [ ] Pull down refresca la lista
- [ ] Lista se actualiza correctamente

### Edge Cases
- [ ] No se puede seguir a uno mismo
- [ ] Follow de usuario no existente muestra error
- [ ] Contadores no negativos (mínimo 0)
- [ ] Follow sin conexión muestra error apropiado

---

## Tests de Integración Cross-Feature

### Feed + Social Graph
- [ ] Feed solo muestra posts de usuarios seguidos (si se implementa following feed)
- [ ] Unfollow remueve posts del usuario del feed

### Posts + Profile
- [ ] Click en avatar de post navega al perfil del autor
- [ ] Posts propios se muestran en "Mi Perfil"

### Comments + Profile
- [ ] Click en autor de comentario navega a su perfil

### Blocks + Feed
- [ ] Bloquear usuario remueve sus posts del feed
- [ ] Posts de usuarios bloqueados no aparecen en búsqueda

---

## Tests de Performance

### Carga de Media
- [ ] Imágenes de alta resolución se cargan correctamente
- [ ] Progress indicator muestra progreso real de subida
- [ ] Múltiples fotos se suben en paralelo (si aplicable)

### Paginación
- [ ] No hay lag al hacer scroll infinito
- [ ] Transición suave entre páginas cargadas
- [ ] Memoria no crece indefinidamente con scroll infinito

### Optimistic UI
- [ ] Likes responden instantáneamente (<100ms)
- [ ] Follow/unfollow responden instantáneamente (<100ms)

---

## Tests de Seguridad (Firestore Rules)

### Users Collection
- [ ] Usuario puede leer cualquier perfil
- [ ] Usuario solo puede editar su propio perfil
- [ ] Usuario no puede modificar contadores manualmente
- [ ] Usuario solo puede crear su propio perfil

### Posts Collection
- [ ] Usuario puede leer cualquier post
- [ ] Usuario solo puede crear posts con su propio authorId
- [ ] Usuario solo puede editar/eliminar sus propios posts
- [ ] Contadores de likes/comments no se pueden modificar manualmente

### Social Graph
- [ ] Usuario solo puede leer su propia lista de following
- [ ] Usuario solo puede leer su propia lista de followers
- [ ] Usuario no puede seguirse a sí mismo
- [ ] Following/followers edges se crean correctamente

### Blocks & Reports
- [ ] Usuario solo puede leer sus propios bloques
- [ ] Usuario no puede bloquearse a sí mismo
- [ ] Usuario solo puede leer sus propios reportes

---

## Tests de UI/UX

### Responsive Design
- [ ] UI se adapta a diferentes tamaños de pantalla
- [ ] Botones son suficientemente grandes para tocar
- [ ] Textos son legibles en todos los dispositivos

### Accesibilidad
- [ ] Botones tienen labels descriptivas
- [ ] Colores tienen suficiente contraste
- [ ] Imágenes tienen alternative text (si aplicable)

### Loading States
- [ ] Todos los loading states muestran indicadores claros
- [ ] No hay pantallas en blanco durante cargas
- [ ] Skeleton screens o placeholders donde sea apropiado

### Error Handling
- [ ] Todos los errores muestran mensajes claros
- [ ] Errores ofrecen acciones de recuperación (reintentar, etc.)
- [ ] No hay crashes sin manejo

---

## Checklist de Deploy

### Pre-Deploy
- [ ] Todas las features pasan QA manual
- [ ] No hay errores en consola de desarrollo
- [ ] Firestore rules están actualizadas y desplegadas
- [ ] Storage rules están configuradas correctamente
- [ ] Índices de Firestore están creados

### Post-Deploy
- [ ] App se instala correctamente desde store/distribuidor
- [ ] Login funciona en producción
- [ ] Posts se crean correctamente en producción
- [ ] Media se sube correctamente a Storage de producción
- [ ] Monitoreo de errores está activo (Crashlytics, Sentry, etc.)

---

**Fecha de creación:** 2025-12-23
**Versión:** 1.0
**Features cubiertas:** Profile, Posts, Feed, Social Graph
