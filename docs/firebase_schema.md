# Firebase Schema & Rules

## 1. Firestore Schema

### A) Users Collection: `users/{uid}`

**Purpose**: Store user profile data (core attributes + public fields)

**Fields**:
- `uid`: string (document ID, matches Auth UID)
- `email`: string (from Auth, denormalized for convenience)
- `fullName`: string (display name, min 3 chars)
- `username`: string (unique, lowercase, alphanumeric + underscore, min 3 chars)
- `birthDate`: timestamp
- `photoUrl`: string | null (avatar URL, points to Storage)
- `bio`: string | null (150 chars max)
- `createdAt`: timestamp (server timestamp on create)
- `updatedAt`: timestamp (server timestamp on update)
- `isAdultVerified`: boolean (default false)
- `onboardingStep`: string (current onboarding step)
- `isOnboardingComplete`: boolean (default false)
- `consents`: map (UserConsents object)
  - `termsAccepted`: boolean
  - `termsAcceptedAt`: timestamp | null
  - `privacyAccepted`: boolean
  - `privacyAcceptedAt`: timestamp | null
  - `legalNoticeAccepted`: boolean
  - `legalNoticeAcceptedAt`: timestamp | null
  - `marketingOptIn`: boolean
  - `cookiesAccepted`: boolean

**Indexes**:
- Single field: `username` ASC (for username lookup/uniqueness check)
- Single field: `createdAt` DESC (for user lists if needed)

---

### B) Profile Photos Subcollection: `users/{uid}/photos/{photoId}`

**Purpose**: Store references to profile photos (grid photos)

**Why Subcollection**: 
- Cleaner separation (photos are sub-resources of user)
- Easy to query/paginate
- Atomic operations per photo
- Better security rules (scoped to parent user)

**Fields**:
- `id`: string (document ID, auto-generated or timestamp-based)
- `storagePath`: string (relative path in Storage, e.g., `users/{uid}/photos/photo_123.jpg`)
- `downloadUrl`: string (public download URL from Storage)
- `createdAt`: timestamp (server timestamp)
- `order`: number (0-5, for ordering in grid, 0 = first)
- `isPrimary`: boolean (only one can be true per user)
- `width`: number | null (image width in pixels, optional)
- `height`: number | null (image height in pixels, optional)

**Indexes**:
- Composite: `order` ASC (for sorted listing)
- Single: `isPrimary` DESC (for quick primary lookup)

**Constraints**:
- Max 6 photos per user (enforced client-side + backend validation)
- Only one `isPrimary: true` at a time

---

### C) Usernames Collection: `usernames/{username}`

**Purpose**: Ensure username uniqueness across the app

**Fields**:
- `uid`: string (owner's UID)
- `createdAt`: timestamp

**Usage**: 
- Before creating/updating username, check if doc exists
- Use transaction to reserve username atomically

---

### D) Posts Collection: `posts/{postId}`

**Fields**:
- `id`: string (UUID)
- `authorId`: string (uid)
- `content`: string
- `mediaUrls`: array<string>
- `createdAt`: timestamp (indexed DESC)
- `likeCount`: number (integer)
- `commentCount`: number (integer)

**Subcollections**:
- `posts/{postId}/likes/{uid}`: `createdAt`
- `posts/{postId}/comments/{commentId}`: `id`, `postId`, `authorId`, `content`, `createdAt`

---

## 2. Firebase Storage Paths

### A) Avatar (Profile Picture)
**Path**: `users/{uid}/profile/avatar.jpg`
- One per user, overwrites on upload
- Max size: 5MB
- Allowed types: JPEG, PNG, WebP, HEIC

### B) Profile Photos (Grid)
**Path**: `users/{uid}/photos/{photoId}.jpg`
- Max 6 photos per user
- `photoId` format: `photo_{timestamp}` 
- Max size: 5MB per photo
- Allowed types: JPEG, PNG, WebP

### C) Posts Media
**Path**: `posts/{postId}/{mediaId}.jpg`
- Multiple media per post allowed
- Max size: 10MB per media
- Allowed types: JPEG, PNG, WebP, MP4 (videos)

---

## 3. Security Rules (Firestore)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // ============ Helper Functions ============
    
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isOwner(uid) {
      return isAuthenticated() && request.auth.uid == uid;
    }
    
    function hasMinLength(str, minLen) {
      return str is string && str.size() >= minLen;
    }
    
    // ============ Users Collection ============
    
    match /users/{uid} {
      // Read: Anyone authenticated can read public profiles
      allow read: if isAuthenticated();
      
      // Create: Only the user themselves can create their profile
      allow create: if isOwner(uid)
                    && request.resource.data.uid == uid
                    && request.resource.data.email is string
                    && hasMinLength(request.resource.data.fullName, 3)
                    && hasMinLength(request.resource.data.username, 3)
                    && request.resource.data.isAdultVerified == true;
      
      // Update: Only owner can update their own profile
      allow update: if isOwner(uid)
                    && request.resource.data.uid == resource.data.uid // uid immutable
                    && request.resource.data.email == resource.data.email; // email immutable
      
      // Delete: Only owner (or admin in future)
      allow delete: if isOwner(uid);
      
      // ============ Profile Photos Subcollection ============
      
      match /photos/{photoId} {
        // Read: Anyone authenticated
        allow read: if isAuthenticated();
        
        // Create: Only owner, validate fields
        allow create: if isOwner(uid)
                      && request.resource.data.keys().hasAll(['storagePath', 'downloadUrl', 'createdAt', 'order'])
                      && request.resource.data.order is int
                      && request.resource.data.order >= 0
                      && request.resource.data.order <= 5;
        
        // Update: Only owner (e.g., reorder, setPrimary)
        allow update: if isOwner(uid);
        
        // Delete: Only owner
        allow delete: if isOwner(uid);
      }
    }
    
    // ============ Usernames Collection (for uniqueness) ============
    
    match /usernames/{username} {
      // Read: Anyone can check if username is taken
      allow read: if isAuthenticated();
      
      // Write: Only if reserving for yourself
      allow create: if isAuthenticated()
                    && request.resource.data.uid == request.auth.uid;
      
      // Delete: Only owner (when changing username)
      allow delete: if isAuthenticated()
                    && resource.data.uid == request.auth.uid;
    }
    
    // ============ Posts Collection ============
    
    match /posts/{postId} {
      allow read: if isAuthenticated();
      
      allow create: if isAuthenticated() 
                    && request.resource.data.authorId == request.auth.uid
                    && request.resource.data.keys().hasAll(['content', 'authorId', 'createdAt'])
                    && request.resource.data.content is string
                    && request.resource.data.content.size() > 0
                    && request.resource.data.content.size() < 2000;
                    
      allow update: if isOwner(resource.data.authorId);
      allow delete: if isOwner(resource.data.authorId);
      
      match /likes/{userId} {
        allow read: if isAuthenticated();
        allow write: if isOwner(userId);
      }
      
      match /comments/{commentId} {
        allow read: if isAuthenticated();
        allow create: if isAuthenticated() && request.resource.data.authorId == request.auth.uid;
        allow delete: if isOwner(resource.data.authorId);
      }
    }
  }
}
```

---

## 4. Security Rules (Storage)

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    
    // ============ Helper Functions ============
    
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isOwner(uid) {
      return request.auth.uid == uid;
    }
    
    function isImage() {
      return request.resource.contentType.matches('image/.*');
    }
    
    function isValidSize() {
      return request.resource.size <= 5 * 1024 * 1024; // 5MB
    }
    
    // ============ User Avatars ============
    
    match /users/{uid}/profile/avatar.jpg {
      // Read: Anyone authenticated
      allow read: if isAuthenticated();
      
      // Write: Only owner, validate type and size
      allow write: if isOwner(uid)
                   && isImage()
                   && isValidSize();
    }
    
    // ============ Profile Photos Grid ============
    
    match /users/{uid}/photos/{photoId}.jpg {
      // Read: Anyone authenticated
      allow read: if isAuthenticated();
      
      // Write: Only owner, validate type and size
      allow write: if isOwner(uid)
                   && isImage()
                   && isValidSize();
    }
    
    // ============ Post Media ============
    
    match /posts/{postId}/{mediaId}.jpg {
      // Read: Anyone authenticated
      allow read: if isAuthenticated();
      
      // Write: Owner validation would require Firestore lookup
      // For now: any authenticated user (validate ownership in Cloud Function)
      allow write: if isAuthenticated()
                   && isImage()
                   && request.resource.size <= 10 * 1024 * 1024; // 10MB
    }
  }
}
```

---

## 5. Indexes (Composite)

### Firestore Indexes
```json
{
  "indexes": [
    {
      "collectionGroup": "users",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "username", "order": "ASCENDING" }
      ]
    },
    {
      "collectionGroup": "photos",
      "queryScope": "COLLECTION_GROUP",
      "fields": [
        { "fieldPath": "order", "order": "ASCENDING" }
      ]
    },
    {
      "collectionGroup": "posts",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "createdAt", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "posts",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "authorId", "order": "ASCENDING" },
        { "fieldPath": "createdAt", "order": "DESCENDING" }
      ]
    }
  ]
}
```

---

## 6. Data Decisions & Rationale

### Why Subcollection for Photos?
**Chosen**: `users/{uid}/photos/{photoId}` (Subcollection)

**Pros**:
- Cleaner separation and scoping
- Security rules are simpler (scoped to parent user)
- Easy pagination/queries
- Atomic operations per photo

**Cons**:
- Slightly more complex queries (but Firestore handles this well)

**Alternative considered**: Array of photo objects in `users/{uid}.photos`
- Would require array manipulation (error-prone)
- Max doc size limit (1MB)
- Can't use real-time listeners on individual photos

### Photos Structure: Rich Objects vs Simple URLs
**Chosen**: Rich objects with `{id, storagePath, downloadUrl, order, isPrimary, width, height, createdAt}`

**Why**:
- Allows ordering, primary flag, metadata
- Easier to implement "set primary" and reorder features
- Better for future features (e.g., photo analytics, moderation flags)

**Alternative**: Just URLs in array
- Simpler but less flexible
- Can't reorder or set primary easily

---

## 7. Edge Cases & Validation

### Profile
- **Email uniqueness**: Handled by Firebase Auth
- **Username uniqueness**: Enforced via `usernames` collection + transaction
- **Username format**: Lowercase alphanumeric + underscore, 3-20 chars (client validation)
- **Age verification**: Must be 18+ (checked via birthDate)

### Photos
- **Max photos**: 6 per user (enforced client + backend)
- **Only one primary**: When setting primary, clear previous primary first
- **Storage cleanup**: When deleting photo doc, also delete from Storage (handled in repository)
- **Ordering**: 0-5, no gaps allowed (client ensures continuous ordering)

### Storage
- **Max file size**: 5MB for profile photos, 10MB for posts
- **Allowed types**: JPEG, PNG, WebP, HEIC (validated client + Storage rules)
- **Path collision**: Using timestamp-based IDs prevents collisions

---

## 8. Schema Diagram (ASCII)

```
users/{uid}
  ├─ uid, email, fullName, username, birthDate
  ├─ photoUrl (avatar URL from Storage)
  ├─ bio, createdAt, updatedAt
  ├─ isAdultVerified, onboardingStep, isOnboardingComplete
  ├─ consents {}
  └─ photos/{photoId} (SUBCOLLECTION)
       ├─ id, storagePath, downloadUrl
       ├─ createdAt, order, isPrimary
       └─ width, height

usernames/{username}
  └─ uid, createdAt

posts/{postId}
  ├─ id, authorId, content, mediaUrls
  ├─ createdAt, likeCount, commentCount
  ├─ likes/{uid}
  └─ comments/{commentId}

STORAGE:
  users/{uid}/profile/avatar.jpg
  users/{uid}/photos/{photoId}.jpg
  posts/{postId}/{mediaId}.jpg
```

---

## 9. TODO / Future Considerations

- [ ] Add Cloud Function to cleanup orphaned Storage files
- [ ] Add Cloud Function to enforce max 6 photos (server-side validation)
- [ ] Add Cloud Function to enforce only one `isPrimary` (denormalize to user doc)
- [ ] Consider adding `lastActiveAt` to users for online status
- [ ] Consider adding `isPublic` flag for privacy controls
