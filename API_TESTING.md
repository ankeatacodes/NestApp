# API Testing Guide - NestJS Task Management

This file contains curl commands to test all API endpoints.

## Prerequisites
- Application running on http://localhost:3000
- PostgreSQL database created and configured
- jq installed (optional, for pretty JSON output)

---

## 1. Authentication Endpoints

### Register a New User
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "password123"
  }'
```

**Expected Response:**
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

### Register Admin User
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@example.com",
    "password": "admin123",
    "role": "admin"
  }'
```

### Login
```bash
curl -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "password123"
  }'
```

**Save the access_token from response for subsequent requests!**

---

## 2. Task Endpoints (Protected)

**Important:** Replace `YOUR_JWT_TOKEN` with the actual token from login/register response.

### Create a Task
```bash
curl -X POST http://localhost:3000/tasks \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{
    "title": "Complete NestJS Assignment",
    "description": "Build a complete backend with auth and CRUD",
    "status": "pending"
  }'
```

### Create Task with Minimal Data
```bash
curl -X POST http://localhost:3000/tasks \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{
    "title": "Review Code"
  }'
```

### Get All Tasks (for logged-in user)
```bash
curl -X GET http://localhost:3000/tasks \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Get a Specific Task
```bash
curl -X GET http://localhost:3000/tasks/TASK_ID \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```
*Replace TASK_ID with actual task ID from previous responses*

### Update a Task
```bash
curl -X PATCH http://localhost:3000/tasks/TASK_ID \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{
    "title": "Updated Task Title",
    "status": "in_progress"
  }'
```

### Update Task Status Only
```bash
curl -X PATCH http://localhost:3000/tasks/TASK_ID \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{
    "status": "completed"
  }'
```

### Delete a Task
```bash
curl -X DELETE http://localhost:3000/tasks/TASK_ID \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## 3. Error Scenarios to Test

### 401 - Unauthorized (No Token)
```bash
curl -X GET http://localhost:3000/tasks
```

### 401 - Invalid Credentials
```bash
curl -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "wrongpassword"
  }'
```

### 409 - Duplicate Registration
```bash
# Try to register same email twice
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "password123"
  }'
```

### 400 - Validation Error (Invalid Email)
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "not-an-email",
    "password": "password123"
  }'
```

### 400 - Validation Error (Short Password)
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "123"
  }'
```

### 404 - Task Not Found
```bash
curl -X GET http://localhost:3000/tasks/00000000-0000-0000-0000-000000000000 \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### 403 - Forbidden (Delete Another User's Task)
```bash
# 1. Register two users and get both tokens
# 2. User1 creates a task
# 3. User2 tries to delete User1's task
```

---

## 4. Complete Test Flow

### Step-by-Step Testing

```bash
# 1. Register User 1
TOKEN1=$(curl -s -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"user1@example.com","password":"password123"}' \
  | jq -r '.access_token')

echo "User 1 Token: $TOKEN1"

# 2. Create Task for User 1
TASK_ID=$(curl -s -X POST http://localhost:3000/tasks \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN1" \
  -d '{"title":"User 1 Task","description":"First task"}' \
  | jq -r '.id')

echo "Task ID: $TASK_ID"

# 3. Get All Tasks for User 1
curl -X GET http://localhost:3000/tasks \
  -H "Authorization: Bearer $TOKEN1" | jq

# 4. Update Task
curl -X PATCH http://localhost:3000/tasks/$TASK_ID \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN1" \
  -d '{"status":"completed"}' | jq

# 5. Register User 2
TOKEN2=$(curl -s -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"user2@example.com","password":"password123"}' \
  | jq -r '.access_token')

echo "User 2 Token: $TOKEN2"

# 6. User 2 tries to access User 1's task (should fail with 404)
curl -X GET http://localhost:3000/tasks/$TASK_ID \
  -H "Authorization: Bearer $TOKEN2"

# 7. User 2 tries to delete User 1's task (should fail with 403)
curl -X DELETE http://localhost:3000/tasks/$TASK_ID \
  -H "Authorization: Bearer $TOKEN2"

# 8. User 1 deletes their own task (should succeed)
curl -X DELETE http://localhost:3000/tasks/$TASK_ID \
  -H "Authorization: Bearer $TOKEN1"
```

---

## 5. Task Status Values

Valid status values for tasks:
- `pending`
- `in_progress`
- `completed`

---

## 6. Using Postman

1. Import these endpoints into Postman
2. Create an environment variable: `{{baseUrl}}` = `http://localhost:3000`
3. Create an environment variable: `{{token}}` = your JWT token
4. Use `{{baseUrl}}/auth/login` and save token automatically
5. Use `Bearer {{token}}` in Authorization header

---

## 7. Windows PowerShell Examples

### Register User (PowerShell)
```powershell
$body = @{
    email = "user@example.com"
    password = "password123"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:3000/auth/register" `
  -Method Post `
  -Body $body `
  -ContentType "application/json"
```

### Get Tasks (PowerShell)
```powershell
$token = "YOUR_JWT_TOKEN"
$headers = @{
    Authorization = "Bearer $token"
}

Invoke-RestMethod -Uri "http://localhost:3000/tasks" `
  -Method Get `
  -Headers $headers
```

---

## 8. Response Status Codes

- `200 OK` - Successful GET, PATCH, POST (login)
- `201 Created` - Successful POST (register, create task)
- `204 No Content` - Successful DELETE
- `400 Bad Request` - Validation error
- `401 Unauthorized` - Invalid credentials or missing token
- `403 Forbidden` - Insufficient permissions
- `404 Not Found` - Resource not found
- `409 Conflict` - Duplicate resource (email already exists)

---

## Tips

1. **Save tokens**: Store JWT tokens in variables for easier testing
2. **Use jq**: Pipe responses through `jq` for pretty printing
3. **Check logs**: Monitor server console for detailed logs
4. **Database inspection**: Use `psql` to verify database changes
5. **Test isolation**: Each user only sees their own tasks

---

**Happy Testing! 🚀**
