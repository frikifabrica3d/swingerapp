---
trigger: always_on
---

# SwingerApp — Firebase Rules (Auth/Firestore/Storage/Functions/FCM)

## 0) Objetivo
Usar Firebase de forma:
- Segura (least privilege)
- Escalable (costos controlados)
- Consistente (lógica crítica server-side)
- Documentada (schema/contratos siempre al día)

---

## 1) Servicios Firebase permitidos
- Auth
- Firestore
- Storage
- Cloud Functions
- FCM
- Crashlytics
- Analytics (opcional)

---

## 2) Principios no negociables
### 2.1 Least privilege
Cada lectura/escritura debe estar justificada por reglas.
Nada de “allow read, write: if true”.

### 2.2 Emuladores primero (cuando sea posible)
Para desarrollar reglas/functions:
- emulators reducen riesgo de romper prod
- permiten testear triggers sin costo

### 2.3 No deploy sin revisión
Cualquier acción tipo:
- `firebase deploy`
- cambios de reglas en prod
- cambios de Functions en prod
requiere plan + checklist.

---

## 3) Lógica crítica fuera del cliente
El cliente NO decide:
- matching
- ranking (feed/discovery)
- rate limiting
- moderación
- conteos agregados

Eso va a:
- Cloud Functions
- Reglas Firestore/Storage
- (si aplica) tareas programadas

---

## 4) Convenciones de datos (consistencia)
### 4.1 Campos estándar recomendados
En docs principales:
- `createdAt`, `updatedAt` (server timestamps)
- `createdBy`
- `status`
- `visibility`
- `isDeleted` (si se usa soft delete)

### 4.2 Validación
- Cliente valida UX
- Backend valida seguridad y consistencia
- Reglas bloquean escrituras ilegítimas

Error frecuente:
- confiar en validación de cliente (no vale).

---

## 5) Rutas centralizadas (evitar errores por strings)
- Paths Firestore: `core/constants/firestore_paths.dart`
- Paths Storage: `core/constants/storage_paths.dart`

Regla:
- Nada de concatenar strings de paths en features.

---

## 6) Storage: reglas y prácticas
- Media siempre a Storage
- Metadatos y URLs a Firestore
- Validar:
  - tipo mime
  - tamaño
  - ownership por uid
- Evitar leaks de media privada

Errores frecuentes:
- rutas sin uid
- permitir upload general sin control
- logs con URLs sensibles

---

## 7) Functions: contratos, idempotencia y side-effects
Cada Function nueva debe:
1) Documentarse en `docs/api_contracts.md`
2) Reflejar impacto en `docs/firebase_schema.md`
3) Definir idempotencia:
   - requestId
   - o lógica “si ya existe, no duplicar”
4) Loguear métricas:
   - uid, latencia, resultado (sin PII)

Errores frecuentes:
- crear match en cliente
- no contemplar retries (Functions reintentan)

---

## 8) Índices y queries
Regla:
- Si agregas una query con `where + orderBy` compuesto, documenta índice en `docs/firebase_schema.md`.

Errores frecuentes:
- “funciona en dev con pocos datos” → falla en prod o cuesta caro.

---

## 9) Seguridad en chat y relaciones
- Chat: read/write solo si `request.auth.uid` pertenece a `participants`.
- Bloqueos deben afectar:
  - discovery
  - chat
  - visibilidad (según regla definida)

Nota:
- A veces reglas no pueden filtrar todo; entonces filtra en backend (Functions).

---

## 10) Checklist Firebase antes de cerrar una tarea crítica
- [ ] Reglas revisadas (least privilege)
- [ ] Queries paginadas
- [ ] Contrato de Function documentado (si aplica)
- [ ] Schema actualizado
- [ ] Logs sin PII
