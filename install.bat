@echo off
setlocal enabledelayedexpansion

echo ╔════════════════════════════════════════════════════════╗
echo ║  NestJS Backend Assignment - Installation Script     ║
echo ║  Step 1: Complete Project Scaffolding                ║
echo ╚════════════════════════════════════════════════════════╝
echo.

echo 📂 Current Directory: %CD%
echo.

REM Step 1: Check if npm is installed
echo 🔍 Checking prerequisites...
where npm >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ npm is not installed. Please install Node.js first.
    pause
    exit /b 1
)

where psql >nul 2>nul
if %errorlevel% neq 0 (
    echo ⚠️  PostgreSQL command 'psql' not found. Make sure PostgreSQL is installed.
) else (
    echo ✅ PostgreSQL found
)

for /f "tokens=*" %%i in ('npm --version') do set NPM_VERSION=%%i
for /f "tokens=*" %%i in ('node --version') do set NODE_VERSION=%%i

echo ✅ npm found ^(!NPM_VERSION!^)
echo ✅ Node.js !NODE_VERSION!
echo.

REM Step 2: Install dependencies
echo 📦 Installing dependencies...
echo    This may take a few minutes...
call npm install

if %errorlevel% equ 0 (
    echo ✅ Dependencies installed successfully!
) else (
    echo ❌ Failed to install dependencies
    pause
    exit /b 1
)
echo.

REM Step 3: Create .env if it doesn't exist
if not exist ".env" (
    echo 📝 Creating .env file...
    copy .env.example .env
    echo ✅ .env file created
    echo ⚠️  Please edit .env with your PostgreSQL credentials!
) else (
    echo ✅ .env file already exists
)
echo.

REM Step 4: Database setup instructions
echo ╔════════════════════════════════════════════════════════╗
echo ║  DATABASE SETUP REQUIRED                              ║
echo ╚════════════════════════════════════════════════════════╝
echo.
echo Run these commands in your PostgreSQL terminal:
echo.
echo   psql -U postgres
echo   CREATE DATABASE nestjs_tasks_db;
echo   \q
echo.
echo Or run this one-liner:
echo.
echo   psql -U postgres -c "CREATE DATABASE nestjs_tasks_db;"
echo.
echo Then update your .env file with the correct credentials.
echo.

REM Step 5: Run tests
echo ╔════════════════════════════════════════════════════════╗
echo ║  RUNNING TESTS                                        ║
echo ╚════════════════════════════════════════════════════════╝
echo.
call npm test

if %errorlevel% equ 0 (
    echo ✅ All tests passed!
) else (
    echo ⚠️  Some tests may have issues ^(expected if DB not set up^)
)
echo.

REM Step 6: Final instructions
echo ╔════════════════════════════════════════════════════════╗
echo ║  INSTALLATION COMPLETE!                               ║
echo ╚════════════════════════════════════════════════════════╝
echo.
echo ✅ Step 1: Project scaffolded and dependencies installed
echo.
echo Next steps:
echo.
echo 1. Setup PostgreSQL database:
echo    psql -U postgres -c "CREATE DATABASE nestjs_tasks_db;"
echo.
echo 2. Configure .env file with your database credentials
echo.
echo 3. Start the development server:
echo    npm run start:dev
echo.
echo 4. Test the API:
echo    - Register: POST http://localhost:3000/auth/register
echo    - Login:    POST http://localhost:3000/auth/login
echo    - Tasks:    GET  http://localhost:3000/tasks ^(with JWT^)
echo.
echo 📚 Documentation:
echo    - README.md         - Main documentation
echo    - API_TESTING.md    - API testing guide
echo    - PROJECT_SUMMARY.md - Project overview
echo    - SETUP_COMPLETE.md - Setup checklist
echo.
echo 🎉 Happy coding!
echo.

pause
