# QITHARA — API Contract (v1)

هذا هو **العقد الذي تنفّذه لوحة تحكم QITHARA ADMIN PANEL**. التطبيق جاهز
لاستهلاكه كما هو (انظر `HymnRemoteDataSource`). حتى نشر الخادم، يبقى
التطبيق في وضع Offline ولا يعرض أي محتوى — عمداً.

Base URL: `QITHARA_API_BASE_URL` (e.g. `https://api.qithara.app`)
Auth: public reads; `Authorization: Bearer <token>` for admin ops only.
Content type: `application/json; charset=utf-8`.

## Response envelope + pagination

```json
{
  "data": [ ],
  "page": 1, "pageSize": 20, "totalCount": 143, "hasMore": true
}
```

## Endpoints

### GET /v1/categories?page=1&pageSize=20
```json
{ "data": [ { "id": "cat_kdass", "nameAr": "القداس", "nameEn": "Liturgy",
              "icon": "optional-key", "sortOrder": 1 } ] }
```

### GET /v1/hymns?page=&categoryId=&q=&featured=true
`q` — server-side normalized Arabic search (same rules as
`core/utils/text_normalizer.dart`: strip diacritics, unify alef/hamza/ya/ta-marbuta).

```json
{ "data": [ {
  "id": "hymn_pik_athronos",
  "titleAr": "بيك اثرونوس", "titleEn": "Pik Athronos",
  "descriptionAr": "وصف يقدمه المسؤول (اختياري)",
  "descriptionEn": "Admin-provided description (optional)",
  "categoryId": "cat_kdass",
  "thumbnailUrl": "https://cdn.example.com/thumb.jpg",
  "imageUrl": "https://cdn.example.com/image.jpg",
  "featured": true,
  "assets": [
    { "id": "asset_audio_1", "hymnId": "hymn_pik_athronos", "type": "audio",
      "title": "صوت كامل", "url": "https://cdn.example.com/full.mp3",
      "mimeType": "audio/mpeg", "sizeBytes": 5242880, "sortOrder": 1 },
    { "id": "asset_video_1", "hymnId": "hymn_pik_athronos", "type": "video",
      "title": "درس", "url": "https://cdn.example.com/lesson.mp4", "sortOrder": 1 },
    { "id": "asset_haz_1", "hymnId": "hymn_pik_athronos", "type": "hazzat_image",
      "url": "https://cdn.example.com/page1.jpg", "pageNumber": 1, "sortOrder": 1 },
    { "id": "asset_pdf_1", "hymnId": "hymn_pik_athronos", "type": "document",
      "title": "ورقة الهزات", "url": "https://cdn.example.com/hazzat.pdf",
      "mimeType": "application/pdf", "sortOrder": 1 }
  ] } ] }
```

`type` ∈ `audio | video | hazzat_image | document`.

### GET /v1/hymns/:id
Same shape, single hymn **with full asset list**.

### GET /v1/notifications?page=1
History for signed-in users; guests keep local history only.

### POST /v1/sync/batch  (auth required)
```json
{ "favorites": [ { "action": "add", "hymnId": "hymn_pik_athronos" } ] }
```
Consumes the local `sync_queue` rows (`SyncService.flushQueue`).

### POST /v1/device-tokens (auth optional)
Registers the FCM token: `{ "token": "...", "topics": ["news","new_hymns"] }`.

## Media & formats accepted from the admin panel
Audio: MP3, WAV, M4A, AAC, FLAC · Video: MP4, MOV, MKV ·
Images: PNG, JPG, JPEG, WEBP · Documents: PDF, TXT, JSON.

## Non-negotiables
- Every hymn/asset has a stable unique `id`; assets link to hymns **only** via `hymnId`.
- Sending notifications and editing content are admin-only server operations — the
  mobile app holds no admin credentials and no server secrets.
- Rate-limit public endpoints (e.g. 60 req/min/IP); validate all inputs server-side.
- Support CORS only for the admin panel origin.
