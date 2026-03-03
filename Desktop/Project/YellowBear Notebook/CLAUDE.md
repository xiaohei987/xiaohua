# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

YellowBear Notebook is a full-stack note-taking application built with Vue 3 + Express, supporting question/answer management with daily reminder notifications (Feishu/WeChat). The project also supports building to Android APK via Capacitor.

## Common Commands

### Backend
```bash
cd backend
npm install          # Install dependencies
npm start            # Start production server (port 3000)
npm run dev          # Start development server
```

### Frontend
```bash
cd frontend
npm install          # Install dependencies
npm run dev          # Start Vite dev server (port 5173)
npm run build        # Build for web deployment
npm run android     # Build Android APK (Capacitor)
```

### Database
```bash
# Initialize MySQL database
mysql -u root -p < database/init.sql
```

## Architecture

### Backend (Express + MySQL)
- **Routes**: `backend/routes/auth.js` (login/register), `backend/routes/questions.js` (CRUD)
- **Middleware**: `backend/middleware/auth.js` (JWT authentication)
- **Services**: Notification services for Feishu and WeChat reminders
- **Config**: `backend/config/database.js` (MySQL connection)
- Entry: `backend/app.js`

### Frontend (Vue 3 + Vite + Pinia)
- **Views**: Login, Register, QuestionList, QuestionAdd, QuestionDetail
- **Router**: `frontend/src/router/index.js`
- **State**: Pinia stores for auth/user state
- **API**: Axios configured in `frontend/src/api/index.js`

### Database Schema
- **users**: id, username, account (unique), password, phone
- **questions**: id, user_id (FK), title, content, answer, note

## API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/health` | GET | Health check |
| `/api/auth/register` | POST | User registration |
| `/api/auth/login` | POST | User login (returns JWT) |
| `/api/questions` | GET | Get user's questions |
| `/api/questions` | POST | Create question |
| `/api/questions/:id` | GET/PUT/DELETE | CRUD operations |

## Environment Setup

1. Create `backend/.env.local` with:
   - `DB_HOST`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`
   - `JWT_SECRET`
   - `PORT=3000`
   - Feishu/WeChat webhook credentials for notifications

2. Ensure MySQL 8.0+ is running and execute `database/init.sql`

## Android Build Notes

- APK builds to `frontend/android/app/build/outputs/apk/debug/app-debug.apk`
- API URL is hardcoded in `frontend/src/api/index.js` - update for production
- Requires Java 17+ and Android SDK API 35+
- Use `frontend/android/local.properties` to set SDK path on Windows: `sdk.dir=C:\\Android\\Sdk`
