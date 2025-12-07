#!/bin/bash

echo "╔════════════════════════════════════════════════════════╗"
echo "║  NestJS Backend Assignment - Installation Script     ║"
echo "║  Step 1: Complete Project Scaffolding                ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""

# Color codes
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo "📂 Current Directory: $(pwd)"
echo ""

# Step 1: Check if npm is installed
echo "🔍 Checking prerequisites..."
if ! command -v npm &> /dev/null; then
    echo -e "${RED}❌ npm is not installed. Please install Node.js first.${NC}"
    exit 1
fi

if ! command -v psql &> /dev/null; then
    echo -e "${YELLOW}⚠️  PostgreSQL command 'psql' not found. Make sure PostgreSQL is installed.${NC}"
else
    echo -e "${GREEN}✅ PostgreSQL found${NC}"
fi

echo -e "${GREEN}✅ npm found ($(npm --version))${NC}"
echo -e "${GREEN}✅ Node.js $(node --version)${NC}"
echo ""

# Step 2: Install dependencies
echo "📦 Installing dependencies..."
echo "   This may take a few minutes..."
npm install

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Dependencies installed successfully!${NC}"
else
    echo -e "${RED}❌ Failed to install dependencies${NC}"
    exit 1
fi
echo ""

# Step 3: Create .env if it doesn't exist
if [ ! -f ".env" ]; then
    echo "📝 Creating .env file..."
    cp .env.example .env
    echo -e "${GREEN}✅ .env file created${NC}"
    echo -e "${YELLOW}⚠️  Please edit .env with your PostgreSQL credentials!${NC}"
else
    echo -e "${GREEN}✅ .env file already exists${NC}"
fi
echo ""

# Step 4: Database setup instructions
echo "╔════════════════════════════════════════════════════════╗"
echo "║  DATABASE SETUP REQUIRED                              ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""
echo "Run these commands in your PostgreSQL terminal:"
echo ""
echo "  psql -U postgres"
echo "  CREATE DATABASE nestjs_tasks_db;"
echo "  \\q"
echo ""
echo "Or run this one-liner:"
echo ""
echo "  psql -U postgres -c \"CREATE DATABASE nestjs_tasks_db;\""
echo ""
echo "Then update your .env file with the correct credentials."
echo ""

# Step 5: Run tests
echo "╔════════════════════════════════════════════════════════╗"
echo "║  RUNNING TESTS                                        ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""
npm test

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ All tests passed!${NC}"
else
    echo -e "${YELLOW}⚠️  Some tests may have issues (expected if DB not set up)${NC}"
fi
echo ""

# Step 6: Final instructions
echo "╔════════════════════════════════════════════════════════╗"
echo "║  INSTALLATION COMPLETE!                               ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""
echo -e "${GREEN}✅ Step 1: Project scaffolded and dependencies installed${NC}"
echo ""
echo "Next steps:"
echo ""
echo "1. Setup PostgreSQL database:"
echo "   psql -U postgres -c \"CREATE DATABASE nestjs_tasks_db;\""
echo ""
echo "2. Configure .env file with your database credentials"
echo ""
echo "3. Start the development server:"
echo "   npm run start:dev"
echo ""
echo "4. Test the API:"
echo "   - Register: POST http://localhost:3000/auth/register"
echo "   - Login:    POST http://localhost:3000/auth/login"
echo "   - Tasks:    GET  http://localhost:3000/tasks (with JWT)"
echo ""
echo "📚 Documentation:"
echo "   - README.md         - Main documentation"
echo "   - API_TESTING.md    - API testing guide"
echo "   - PROJECT_SUMMARY.md - Project overview"
echo "   - SETUP_COMPLETE.md - Setup checklist"
echo ""
echo -e "${GREEN}🎉 Happy coding!${NC}"
echo ""
