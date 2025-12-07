# 🧪 API Testing Guide - Thunder Client / Postman

## ✅ Server Status
Server is running on: **http://localhost:3000**

Connected to: **Neon PostgreSQL (Cloud)**

---

## 📋 API Endpoints

### 1️⃣ Register a New User

**Endpoint:** `POST http://localhost:3000/auth/register`

**Headers:**
```
Content-Type: application/json
```

**Body (JSON):**
```json
{
  "email": "test@example.com",
  "password": "password123"
}
```

**Expected Response (201 Created):**
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**✅ Copy the `access_token` - you'll need it for protected routes!**

---

### 2️⃣ Login

**Endpoint:** `POST http://localhost:3000/auth/login`

**Headers:**
```
Content-Type: application/json
```

**Body (JSON):**
```json
{
  "email": "test@example.com",
  "password": "password123"
}
```

**Expected Response (200 OK):**
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

---

## 🔐 Protected Routes (Require JWT Token)

**⚠️ Important:** Add this header to ALL requests below:

```
Authorization: Bearer YOUR_ACCESS_TOKEN_HERE
```

Replace `YOUR_ACCESS_TOKEN_HERE` with the token from register/login.

---

### 3️⃣ Create a Task

**Endpoint:** `POST http://localhost:3000/tasks`

**Headers:**
```
Content-Type: application/json
Authorization: Bearer YOUR_ACCESS_TOKEN_HERE
```

**Body (JSON):**
```json
{
  "title": "My first task",
  "description": "Testing backend",
  "status": "pending"
}
```

**Expected Response (201 Created):**
```json
{
  "id": "uuid-here",
  "title": "My first task",
  "description": "Testing backend",
  "status": "pending",
  "userId": "user-uuid",
  "createdAt": "2025-12-07T10:00:00.000Z",
  "updatedAt": "2025-12-07T10:00:00.000Z"
}
```

**Valid status values:** `pending`, `in_progress`, `completed`

---

### 4️⃣ Get All Tasks (Current User)

**Endpoint:** `GET http://localhost:3000/tasks`

**Headers:**
```
Authorization: Bearer YOUR_ACCESS_TOKEN_HERE
```

**Expected Response (200 OK):**
```json
[
  {
    "id": "uuid-1",
    "title": "My first task",
    "description": "Testing backend",
    "status": "pending",
    "userId": "user-uuid",
    "createdAt": "2025-12-07T10:00:00.000Z",
    "updatedAt": "2025-12-07T10:00:00.000Z"
  }
]
```

---

### 5️⃣ Get Single Task

**Endpoint:** `GET http://localhost:3000/tasks/{task_id}`

Replace `{task_id}` with actual task UUID from previous response.

**Headers:**
```
Authorization: Bearer YOUR_ACCESS_TOKEN_HERE
```

**Expected Response (200 OK):**
```json
{
  "id": "task-uuid",
  "title": "My first task",
  "description": "Testing backend",
  "status": "pending",
  "userId": "user-uuid",
  "createdAt": "2025-12-07T10:00:00.000Z",
  "updatedAt": "2025-12-07T10:00:00.000Z"
}
```

---

### 6️⃣ Update a Task

**Endpoint:** `PATCH http://localhost:3000/tasks/{task_id}`

**Headers:**
```
Content-Type: application/json
Authorization: Bearer YOUR_ACCESS_TOKEN_HERE
```

**Body (JSON) - All fields optional:**
```json
{
  "title": "Updated task title",
  "status": "in_progress"
}
```

**Expected Response (200 OK):**
```json
{
  "id": "task-uuid",
  "title": "Updated task title",
  "description": "Testing backend",
  "status": "in_progress",
  "userId": "user-uuid",
  "createdAt": "2025-12-07T10:00:00.000Z",
  "updatedAt": "2025-12-07T10:05:00.000Z"
}
```

---

### 7️⃣ Delete a Task

**Endpoint:** `DELETE http://localhost:3000/tasks/{task_id}`

**Headers:**
```
Authorization: Bearer YOUR_ACCESS_TOKEN_HERE
```

**Expected Response (204 No Content):**
- No body returned
- Task is deleted
- **Only owner can delete their own tasks!**

---

## 🧪 Complete Testing Flow

### Step-by-Step Test Sequence:

1. **Register User 1:**
   ```
   POST /auth/register
   Body: {"email": "user1@test.com", "password": "pass123"}
   → Copy token1
   ```

2. **Create Task for User 1:**
   ```
   POST /tasks
   Headers: Authorization: Bearer token1
   Body: {"title": "Task 1", "description": "User 1 task"}
   → Copy task_id
   ```

3. **Get All Tasks for User 1:**
   ```
   GET /tasks
   Headers: Authorization: Bearer token1
   → Should see 1 task
   ```

4. **Update Task:**
   ```
   PATCH /tasks/{task_id}
   Headers: Authorization: Bearer token1
   Body: {"status": "completed"}
   → Task updated
   ```

5. **Register User 2:**
   ```
   POST /auth/register
   Body: {"email": "user2@test.com", "password": "pass123"}
   → Copy token2
   ```

6. **Try to access User 1's task with User 2's token:**
   ```
   GET /tasks/{task_id}
   Headers: Authorization: Bearer token2
   → Should get 404 (not found - users can only see their own tasks)
   ```

7. **Try to delete User 1's task with User 2's token:**
   ```
   DELETE /tasks/{task_id}
   Headers: Authorization: Bearer token2
   → Should get 403 (forbidden - ownership validation)
   ```

8. **Delete with correct owner (User 1):**
   ```
   DELETE /tasks/{task_id}
   Headers: Authorization: Bearer token1
   → 204 No Content (success)
   ```

---

## ❌ Error Scenarios to Test

### 1. Missing Token (401 Unauthorized)
```
GET /tasks
No Authorization header
→ 401 Unauthorized
```

### 2. Invalid Credentials (401 Unauthorized)
```
POST /auth/login
Body: {"email": "test@test.com", "password": "wrong"}
→ 401 Invalid credentials
```

### 3. Duplicate Email (409 Conflict)
```
POST /auth/register
Body: {"email": "test@example.com", "password": "pass"}
(Register same email twice)
→ 409 User already exists
```

### 4. Validation Error (400 Bad Request)
```
POST /auth/register
Body: {"email": "not-an-email", "password": "12"}
→ 400 Validation failed (invalid email, password too short)
```

### 5. Task Not Found (404 Not Found)
```
GET /tasks/00000000-0000-0000-0000-000000000000
Headers: Authorization: Bearer token
→ 404 Task not found
```

### 6. Forbidden Delete (403 Forbidden)
```
DELETE /tasks/{other_user_task_id}
Headers: Authorization: Bearer your_token
→ 403 You can only delete your own tasks
```

---

## 🔧 Thunder Client / Postman Setup

### Thunder Client (VS Code):
1. Install Thunder Client extension
2. Create new request
3. Set method (POST/GET/PATCH/DELETE)
4. Set URL: `http://localhost:3000/...`
5. Add headers in "Headers" tab
6. Add JSON body in "Body" tab → select "JSON"

### Postman:
1. Create new collection "NestJS Backend"
2. Add environment variable: `baseUrl = http://localhost:3000`
3. Add environment variable: `token = ` (empty initially)
4. Create requests using `{{baseUrl}}/auth/register`
5. After login, manually set `{{token}}` or use test script:
   ```javascript
   pm.environment.set("token", pm.response.json().access_token);
   ```
6. Use `Bearer {{token}}` in Authorization header

---

## 📊 Response Status Codes

| Code | Meaning | When |
|------|---------|------|
| 200 | OK | Successful GET, PATCH, POST (login) |
| 201 | Created | Successful POST (register, create task) |
| 204 | No Content | Successful DELETE |
| 400 | Bad Request | Validation error |
| 401 | Unauthorized | Invalid/missing token or credentials |
| 403 | Forbidden | No permission (ownership check) |
| 404 | Not Found | Resource doesn't exist |
| 409 | Conflict | Duplicate resource (email exists) |

---

## 🎯 Quick Test Commands (curl)

### Register:
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}'
```

### Login:
```bash
curl -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}'
```

### Create Task (replace TOKEN):
```bash
curl -X POST http://localhost:3000/tasks \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer TOKEN" \
  -d '{"title":"My Task","description":"Test"}'
```

### Get All Tasks (replace TOKEN):
```bash
curl -X GET http://localhost:3000/tasks \
  -H "Authorization: Bearer TOKEN"
```

---

## ✅ Success Checklist

- [ ] Register returns access_token
- [ ] Login returns access_token  
- [ ] Create task works with token
- [ ] Get all tasks returns user's tasks only
- [ ] Update task works for owner
- [ ] Delete task works for owner only
- [ ] 401 error without token
- [ ] 403 error when deleting other user's task
- [ ] 404 error for non-existent task
- [ ] 409 error for duplicate email

---

**Happy Testing! 🚀**

All routes are working with Neon PostgreSQL cloud database!
