# Flutter Developer Guide (for `blog_app` backend)

## 1) Goal
Build a Flutter mobile app that integrates with this FastAPI backend for:
- User registration and login
- Listing posts (with pagination)
- Creating posts
- Liking/unliking posts
- Listing comments per post (with pagination)
- Adding comments

## 2) Backend Base Info
- Framework: FastAPI
- App title: `Blogs app`
- Auth type: Bearer JWT
- Main routes:
  - `/user/*`
  - `/post/*`
  - `/comment/*`

Set your Flutter API base URL by environment:
- Android emulator: `http://10.0.2.2:<port>`
- iOS simulator: `http://127.0.0.1:<port>`
- Physical device: `http://<your-machine-lan-ip>:<port>`

## 3) Authentication
Use `Authorization: Bearer <token>` for protected endpoints.

### 3.1 Register
- Method: `POST`
- Path: `/user/register`
- Body:
```json
{
  "name": "John Doe",
  "username": "john",
  "password": "secret123",
  "email": "john@example.com"
}
```
- Success (`201`):
```json
{
  "id": 1,
  "name": "John Doe",
  "username": "john",
  "email": "john@example.com"
}
```

### 3.2 Login
- Method: `POST`
- Path: `/user/login`
- Body:
```json
{
  "username": "john",
  "password": "secret123"
}
```
- Success (`200`):
```json
{
  "token": "<jwt>",
  "username": "john"
}
```

Persist token securely (recommended: `flutter_secure_storage`).

## 4) Posts API

### 4.1 Create Post (auth required)
- Method: `POST`
- Path: `/post/create`
- Headers: `Authorization: Bearer <token>`
- Body:
```json
{
  "title": "My first post",
  "content": "Hello world"
}
```
- Success (`201`):
```json
{
  "id": 1,
  "title": "My first post",
  "content": "Hello world",
  "user_id": 1,
  "total_likes": 0,
  "is_liked": false
}
```

### 4.2 Get Posts (auth required, paginated)
- Method: `GET`
- Path: `/post/get_post`
- Query params:
  - `page` (default `1`, min `1`)
  - `page_size` (default `10`, min `1`, max `100`)
- Headers: `Authorization: Bearer <token>`
- Example: `/post/get_post?page=1&page_size=10`
- Success (`200`):
```json
{
  "items": [
    {
      "id": 2,
      "title": "Post 2",
      "content": "Body",
      "user_id": 1,
      "total_likes": 3,
      "is_liked": true
    }
  ],
  "total": 25,
  "page": 1,
  "page_size": 10,
  "total_pages": 3
}
```

### 4.3 Toggle Like (auth required)
- Method: `POST`
- Path: `/post/{post_id}/toggle_like`
- Headers: `Authorization: Bearer <token>`
- Success (`201`):
```json
{
  "liked": true
}
```
or
```json
{
  "liked": false
}
```

## 5) Comments API

### 5.1 Get Comments for a Post (paginated)
- Method: `GET`
- Path: `/comment/{post_id}`
- Query params:
  - `page` (default `1`, min `1`)
  - `page_size` (default `10`, min `1`, max `100`)
- Example: `/comment/2?page=1&page_size=10`
- Success (`200`):
```json
{
  "items": [
    {
      "id": 10,
      "user_id": 1,
      "post_id": 2,
      "content": "Nice post!"
    }
  ],
  "total": 7,
  "page": 1,
  "page_size": 10,
  "total_pages": 1
}
```

### 5.2 Add Comment (auth required)
- Method: `POST`
- Path: `/comment/add`
- Headers: `Authorization: Bearer <token>`
- Body (matches current backend contract):
```json
{
  "id": 0,
  "user_id": 1,
  "post_id": 2,
  "content": "Great write-up"
}
```
- Success (`201`): returns created comment object.

Note: `user_id` is currently accepted from request body by backend. Prefer sending logged-in user id until backend is tightened to derive it from token.

## 6) Pagination Implementation in Flutter
For `/post/get_post` and `/comment/{post_id}`:
- Keep state:
  - `currentPage`
  - `pageSize`
  - `totalPages`
  - `isLoading`
  - `hasMore = currentPage < totalPages`
- Load first page on screen init.
- Append next page on scroll end if `hasMore`.
- On pull-to-refresh: reset page to `1`, clear list, reload.

## 7) Recommended Flutter Layers
- `data/models/`: request/response models (`freezed` + `json_serializable` recommended)
- `data/services/`: raw HTTP client code (`dio` recommended)
- `data/repositories/`: API orchestration + token/header handling
- `presentation/`: screens/widgets + state management (`riverpod`/`bloc`/`provider`)

Minimum models:
- `LoginRequest`, `LoginResponse`
- `RegisterRequest`, `UserResponse`
- `PostItem`, `PaginatedPostsResponse`
- `CommentItem`, `PaginatedCommentsResponse`
- `ToggleLikeResponse`

## 8) Suggested Screens
1. `LoginScreen`
2. `RegisterScreen`
3. `PostFeedScreen` (paginated list)
4. `CreatePostScreen`
5. `PostDetailsScreen` (post + comments paginated)

## 9) Error Handling Contract
Backend returns FastAPI error shape on failures:
```json
{
  "detail": "error message"
}
```
Handle at least:
- `400`: validation/business error
- `401`: invalid credentials/token
- `404`: post not found (like endpoint)
- `422`: request format/field mismatch

## 10) Delivery Checklist
- JWT persisted and auto-attached to protected requests
- Register/login flows complete
- Post feed pagination implemented
- Like toggle updates UI immediately (optimistic update optional)
- Comments pagination implemented per post
- Create post and add comment flows wired
- Global API error handling and loading states
