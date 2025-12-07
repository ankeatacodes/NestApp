# NestJS Task Management Backend

A complete, production-ready backend application built with NestJS, featuring authentication, authorization, and task management capabilities. Built for SDE Intern (Backend) assignment.

## 🚀 Features

- **JWT Authentication & Authorization**
  - User registration with password hashing (bcrypt)
  - User login with JWT token generation
  - Role-based access control (Admin/User)
  - JWT authentication guard for protected routes

- **User Management**
  - User entity with TypeORM
  - Email-based authentication
  - Password hashing and validation
  - Role assignment (admin/user)

- **Task Management (CRUD)**
  - Create, Read, Update, Delete tasks
  - Task ownership validation
  - Only authenticated users can manage tasks
  - Users can only modify/delete their own tasks
  - Task status management (pending, in_progress, completed)

- **Database**
  - **Neon PostgreSQL (Cloud)** - No local PostgreSQL required
  - TypeORM with SSL connection
  - Entity relationships (User OneToMany Tasks)
  - Automatic schema synchronization in development
  - Environment-based configuration

- **Code Quality**
  - Clean architecture with modules, controllers, services
  - DTO validation with class-validator
  - Comprehensive unit tests with Jest
  - Global validation pipe
  - Proper error handling (404, 401, 403, 409)
  - Logging throughout the application

## 📋 Tech Stack

- **Framework:** NestJS 10.x
- **Language:** TypeScript
- **Database:** PostgreSQL (Neon Cloud)
- **ORM:** TypeORM
- **Authentication:** JWT (passport-jwt)
- **Password Hashing:** bcrypt
- **Validation:** class-validator, class-transformer
- **Testing:** Jest
- **Node:** v18+ recommended

## 🛠️ Installation

### Prerequisites

- Node.js (v18 or higher)
- npm or yarn
- **No PostgreSQL installation required** - Using Neon cloud database

### Setup Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd NestApp
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Configure environment variables**
   
   Create a `.env` file in the project root:
   ```bash
   # Copy from example
   cp .env.example .env
   ```

   **Update the `.env` file with your credentials:**
   ```env
   # Neon PostgreSQL Connection (Cloud Database)
   DATABASE_URL=postgresql://user:password@host.neon.tech/database?sslmode=require

   # JWT Configuration
   JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
   JWT_EXPIRATION=24h

   # Application
   PORT=3000
   NODE_ENV=development
   ```

   **Important:** Replace `DATABASE_URL` with your actual Neon PostgreSQL connection string.

4. **Run the application**
   ```bash
   # Development mode with hot reload
   npm run start:dev

   # Production mode
   npm run build
   npm run start:prod
   ```

   The application will automatically:
   - Connect to Neon PostgreSQL
   - Create database tables (users, tasks)
   - Start the server on `http://localhost:3000`

5. **Run tests**
   ```bash
   # Run all unit tests
   npm run test

   # Run tests with coverage
   npm run test:cov
   ```

The application will be available at `http://localhost:3000`

## 📚 API Documentation

### Authentication Endpoints

#### Register a new user
```http
POST /auth/register
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123",
  "role": "user"  // optional: "admin" or "user" (default: "user")
}

Response: 200 OK
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

#### Login
```http
POST /auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123"
}

Response: 200 OK
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

### Task Endpoints (Protected - Requires JWT Token)

All task endpoints require the `Authorization` header:
```
Authorization: Bearer <your_jwt_token>
```

#### Create a task
```http
POST /tasks
Authorization: Bearer <token>
Content-Type: application/json

{
  "title": "Complete project",
  "description": "Finish the NestJS backend",
  "status": "pending"  // optional: "pending", "in_progress", "completed"
}

Response: 201 Created
{
  "id": "uuid",
  "title": "Complete project",
  "description": "Finish the NestJS backend",
  "status": "pending",
  "userId": "user-uuid",
  "createdAt": "2025-12-07T10:00:00.000Z",
  "updatedAt": "2025-12-07T10:00:00.000Z"
}
```

#### Get all tasks (for current user)
```http
GET /tasks
Authorization: Bearer <token>

Response: 200 OK
[
  {
    "id": "uuid",
    "title": "Complete project",
    "description": "Finish the NestJS backend",
    "status": "pending",
    "userId": "user-uuid",
    "createdAt": "2025-12-07T10:00:00.000Z",
    "updatedAt": "2025-12-07T10:00:00.000Z"
  }
]
```

#### Get a specific task
```http
GET /tasks/:id
Authorization: Bearer <token>

Response: 200 OK
{
  "id": "uuid",
  "title": "Complete project",
  "description": "Finish the NestJS backend",
  "status": "pending",
  "userId": "user-uuid",
  "createdAt": "2025-12-07T10:00:00.000Z",
  "updatedAt": "2025-12-07T10:00:00.000Z"
}
```

#### Update a task
```http
PATCH /tasks/:id
Authorization: Bearer <token>
Content-Type: application/json

{
  "title": "Updated title",
  "status": "completed"
}

Response: 200 OK
{
  "id": "uuid",
  "title": "Updated title",
  "description": "Finish the NestJS backend",
  "status": "completed",
  "userId": "user-uuid",
  "createdAt": "2025-12-07T10:00:00.000Z",
  "updatedAt": "2025-12-07T10:30:00.000Z"
}
```

#### Delete a task
```http
DELETE /tasks/:id
Authorization: Bearer <token>

Response: 200 OK
{
  "message": "Task deleted successfully"
}
```

**Note:** Users can only update/delete their own tasks. Attempting to modify another user's task will result in a `403 Forbidden` error.

## 🧪 Testing

### Run all tests
```bash
npm test
```

### Run tests in watch mode
```bash
npm run test:watch
```

### Run tests with coverage
```bash
npm run test:cov
```

### Test files included:
- `src/auth/auth.service.spec.ts` - Authentication service tests
- `src/tasks/tasks.service.spec.ts` - Task service tests

Tests cover:
- ✅ User registration (success and duplicate email)
- ✅ User login (success and invalid credentials)
- ✅ Task CRUD operations
- ✅ Task ownership validation
- ✅ Error handling (NotFoundException, ForbiddenException, etc.)

## 📁 Project Structure

```
src/
├── auth/
│   ├── decorators/
│   │   ├── get-user.decorator.ts      # Extract user from request
│   │   └── roles.decorator.ts         # Role-based access decorator
│   ├── dto/
│   │   ├── login.dto.ts               # Login validation DTO
│   │   └── register.dto.ts            # Registration validation DTO
│   ├── guards/
│   │   ├── jwt-auth.guard.ts          # JWT authentication guard
│   │   └── roles.guard.ts             # Role-based authorization guard
│   ├── strategies/
│   │   └── jwt.strategy.ts            # Passport JWT strategy
│   ├── auth.controller.ts             # Auth endpoints
│   ├── auth.module.ts                 # Auth module configuration
│   ├── auth.service.ts                # Auth business logic
│   └── auth.service.spec.ts           # Auth service tests
├── tasks/
│   ├── dto/
│   │   ├── create-task.dto.ts         # Task creation validation
│   │   └── update-task.dto.ts         # Task update validation
│   ├── entities/
│   │   └── task.entity.ts             # Task TypeORM entity
│   ├── enums/
│   │   └── task-status.enum.ts        # Task status enum
│   ├── tasks.controller.ts            # Task CRUD endpoints
│   ├── tasks.module.ts                # Tasks module configuration
│   ├── tasks.service.ts               # Task business logic
│   └── tasks.service.spec.ts          # Task service tests
├── users/
│   ├── entities/
│   │   └── user.entity.ts             # User TypeORM entity
│   ├── enums/
│   │   └── user-role.enum.ts          # User role enum
│   ├── users.module.ts                # Users module configuration
│   └── users.service.ts               # User business logic
├── app.module.ts                      # Root application module
└── main.ts                            # Application entry point
```

## 🔒 Security Features

- **Password Security:** All passwords are hashed using bcrypt with 10 salt rounds
- **JWT Authentication:** Stateless authentication using signed JWT tokens
- **Authorization Guards:** Role-based and ownership-based access control
- **Input Validation:** All DTOs are validated using class-validator
- **SQL Injection Protection:** TypeORM provides protection against SQL injection
- **CORS:** Enabled for cross-origin requests (configurable)

## 🎯 Design Patterns & Best Practices

- **Clean Architecture:** Separation of concerns with modules, controllers, services
- **Repository Pattern:** TypeORM repository pattern for data access
- **DTO Pattern:** Data Transfer Objects for validation and type safety
- **Dependency Injection:** Leveraging NestJS DI container
- **Guard Pattern:** Authentication and authorization guards
- **Decorator Pattern:** Custom decorators for user extraction and roles
- **Error Handling:** Proper HTTP exceptions (NotFoundException, ForbiddenException, etc.)
- **Logging:** Strategic logging for debugging and monitoring

## 🐛 Error Responses

The API returns appropriate HTTP status codes and error messages:

### 400 Bad Request
```json
{
  "statusCode": 400,
  "message": ["email must be an email", "password must be longer than or equal to 6 characters"],
  "error": "Bad Request"
}
```

### 401 Unauthorized
```json
{
  "statusCode": 401,
  "message": "Invalid credentials",
  "error": "Unauthorized"
}
```

### 403 Forbidden
```json
{
  "statusCode": 403,
  "message": "You can only delete your own tasks",
  "error": "Forbidden"
}
```

### 404 Not Found
```json
{
  "statusCode": 404,
  "message": "Task with ID xyz not found",
  "error": "Not Found"
}
```

### 409 Conflict
```json
{
  "statusCode": 409,
  "message": "User with this email already exists",
  "error": "Conflict"
}
```

## 🚢 Production Deployment

### Environment Configuration

For production, ensure:
1. Set `NODE_ENV=production`
2. Use a strong, random `JWT_SECRET`
3. Set `synchronize: false` in TypeORM (use migrations instead)
4. Configure proper database credentials
5. Enable HTTPS
6. Set appropriate CORS origins

### Build for production
```bash
npm run build
npm run start:prod
```

## 📝 Notes

- **Database Synchronization:** Currently set to `true` for development. In production, use TypeORM migrations.
- **JWT Expiration:** Set to 24 hours by default. Adjust `JWT_EXPIRATION` in `.env` as needed.
- **Role Management:** Roles can be extended in `user-role.enum.ts` as needed.

## 🤝 Contributing

This is an interview assignment project. For production use:
1. Add database migrations
2. Implement refresh tokens
3. Add rate limiting
4. Implement proper logging service
5. Add API documentation (Swagger/OpenAPI)
6. Add integration tests
7. Implement caching (Redis)
8. Add health checks

## 📄 License

MIT License - feel free to use this project as a template or learning resource.

## ✅ Assignment Checklist

- ✅ NestJS framework
- ✅ PostgreSQL database
- ✅ TypeORM for ORM
- ✅ JWT authentication & authorization
- ✅ class-validator & DTOs
- ✅ Clean architecture (modules, controllers, services)
- ✅ User entity with roles
- ✅ Task entity with relationships
- ✅ Auth endpoints (register/login)
- ✅ Task CRUD endpoints
- ✅ Password hashing with bcrypt
- ✅ JWT guards
- ✅ Role guards
- ✅ Ownership validation
- ✅ Unit tests with Jest
- ✅ Proper error handling
- ✅ Global validation pipe
- ✅ Environment configuration
- ✅ Comprehensive documentation

---

**Built with ❤️ using NestJS**
