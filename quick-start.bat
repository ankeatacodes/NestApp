@echo off
echo ========================================
echo 🚀 NestJS Backend - Quick Start Script
echo ========================================
echo.

REM Check if node_modules exists
if not exist "node_modules\" (
    echo 📦 Installing dependencies...
    call npm install
    echo ✅ Dependencies installed!
    echo.
) else (
    echo ✅ Dependencies already installed
    echo.
)

REM Check if .env exists
if not exist ".env" (
    echo ⚠️  .env file not found!
    echo 📝 Creating .env from .env.example...
    copy .env.example .env
    echo ✅ .env file created!
    echo.
    echo ⚠️  IMPORTANT: Edit .env file with your PostgreSQL credentials!
    echo.
) else (
    echo ✅ .env file exists
    echo.
)

echo 📊 Database Setup Required:
echo 1. Ensure PostgreSQL is running
echo 2. Create database: CREATE DATABASE nestjs_tasks_db;
echo 3. Update .env with your credentials
echo.

echo 🧪 Running Tests...
call npm test
echo.

echo ✅ Setup Complete!
echo.
echo To start the application:
echo   npm run start:dev
echo.
echo API will be available at: http://localhost:3000
echo.
echo Test Endpoints:
echo   POST http://localhost:3000/auth/register
echo   POST http://localhost:3000/auth/login
echo   GET  http://localhost:3000/tasks (requires JWT)
echo.

pause
