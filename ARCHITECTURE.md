# 🏗️ Global Architecture & Integration Standards

This document defines the technical "Contract" for the **Task Manager** project. To ensure all 4 modules (A, B, C, and D) can be merged without errors, every contributor and AI session **MUST** strictly adhere to these standards.

---

## ⚙️ Backend Standards (Node.js)

### 1. API Response Format
All controllers must wrap their responses in the following JSON structure to maintain frontend consistency:
```json
{
  "success": true,
  "data": { ... },
  "message": "Human-readable status message"
}
```

### 2. Route Naming Conventions
- All API routes must use the prefix `/api/v1/`.
- Endpoint paths should be plural and descriptive (e.g., `/api/v1/tasks`, `/api/v1/users`).
- Use HTTP verbs correctly: `GET` (fetch), `POST` (create), `PUT` (update), `DELETE` (remove).

### 3. Error Handling
- Use standard HTTP status codes:
  - `200/201`: Success
  - `400`: Validation/Client Error
  - `401`: Unauthorized (Missing/Invalid Token)
  - `403`: Forbidden (Incorrect Role)
  - `404`: Not Found
  - `500`: Internal Server Error

---

## 📱 Frontend Standards (Flutter)

### 1. State Management
- **Riverpod**: No local state for global data. Use `StateProvider` or `StateNotifierProvider` for shared data across screens.
- **Provider Placement**: Store providers in the `lib/state/` directory.

### 2. API Communication
- All network calls must be handled within the `lib/data/services/` directory.
- Use a dedicated `api_client.dart` (or similar) to handle headers (`Authorization: Bearer <token>`) centrally.

### 3. Theming & Widgets
- **Colors & Fonts**: Use the constants defined in `lib/core/theme/` and `lib/core/constants/`.
- **Atomic Widgets**: If a UI element (like a Button or Card) is used more than once, it must be created in `lib/presentation/widgets/`.

---

## 🛠️ Integration & Communication

### 1. Authentication
- The system uses **JWT**.
- Every protected request must include the `Authorization` header:
  `Authorization: Bearer <TOKEN_HERE>`

### 2. Folder Isolation
- **Strict Separation**: Files in `features/module_a/` should **NOT** import files from `features/module_b/`.
- **Shared Code**: Any code needed by multiple modules must be moved to `lib/core/` or `lib/presentation/widgets/` to prevent circular dependencies.

---

## 🚜 Merging Rules
To support contributors who may not be familiar with Git/GitHub, the AI **MUST** handle all technical version control steps.

1. **AI Automated Branching**: The AI must create a descriptive feature branch (e.g., `feature/auth-module`) before starting work.
2. **AI Automated Commits**: The AI must stage and commit changes with clear, imperative messages (e.g., `feat: implement login controller`).
3. **AI Automated Pull Requests**: Upon completion, the AI must push the branch and open a **Pull Request (PR)** on GitHub for the maintainer (Sanjay) to review and merge.
4. **Pre-Merge Check**: The AI must ensure no hardcoded API keys or environment-specific values are committed.

---
*Failure to follow these standards will result in broken builds and merge conflicts.*
