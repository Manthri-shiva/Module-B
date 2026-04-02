# 🚀 Task Manager - Role-Based Productivity Platform

A scalable, production-level task management system featuring a **Flutter Mobile App** and a **Node.js/Express Backend**. This project is built following the *Startup Research & Lead Generation Toolkit* architecture.

---

## 🏗️ Project Architecture

This repository is divided into two main sections: **Frontend (Flutter)** and **Backend (Node.js)**.

### 📱 Frontend (Flutter) - `/lib`
All mobile application files are stored in the `lib/` directory, following a feature-first clean architecture:

- **`lib/core/`**: Global configurations (constants, themes, and shared utility functions).
- **`lib/data/`**: The data layer, including:
  - `models/`: Plain Data Classes (JSON serialization).
  - `repositories/`: Abstracted data access logic.
  - `services/`: API client and network calls.
- **`lib/features/`**: Modularized features (each folder contains its own logic):
  - `auth/`: Login and Registration.
  - `dashboard/`: User/Admin activity overview.
  - `tasks/`: Task listing and details.
  - `submissions/`: Proof of work submission & review.
  - `admin/`: Exclusive tools for Task Assigners.
- **`lib/presentation/`**: UI-specific components:
  - `screens/`: Full-page views.
  - `widgets/`: Reusable UI elements (cards, buttons, inputs).
- **`lib/state/`**: State management (Riverpod providers).

---

## ⚖️ Core Principles & Constraints

To ensure a reliable and focused experience, the project adheres to the following:

- **🚫 No AI APIs**: This system operates strictly on traditional logic and database management. No external AI or LLM-related APIs are used.
- **📶 Offline-First Support**: The application is designed to function in offline mode, allowing users to view and interact with tasks without a constant internet connection.
- **📱💻 Cross-Platform Compatibility**: Built with Flutter, this project is fully compatible with both **Mobile** (Android/iOS) and **Desktop** (Windows/macOS/Linux) environments.

---

## 🛠️ Module Breakdown (4-Part Division)

The total workload is divided into 4 logical modules. Each contributor must select one to maintain focus:

1.  **Module A: Identity & Access Control**  
    - **Backend**: Auth Controllers, JWT, User Models, Role Middleware.
    - **Frontend**: Login/Register Screens, Profile Management, Role-Based Visibility.
2.  **Module B: Task Orchestration**  
    - **Backend**: Task MongoDB Schemas, Assignment Logic, Assignment Routes.
    - **Frontend**: Task List Screens, Task Detail Views, Date/Time Picker integrations.
3.  **Module C: Proof & Delivery System**  
    - **Backend**: AWS S3 Service, Submission Schema, Review Controller.
    - **Frontend**: Image Upload (Before/After), Review Cards, Submission Status Badges.
4.  **Module D: Analytics & Administrative Hub**  
    - **Backend**: Stats Calculation, Leaderboard Aggregation, System-Wide Reports.
    - **Frontend**: Admin Dashboards, Data Visualization, User Management Tables.

---

## 🤖 AI Session Onboarding (MANDATORY)

Every time a new AI session starts (or a new member joins), the AI **MUST** follow these steps:

1.  **Read this README**: Understand the project scope and module breakdown.
2.  **Ask for Contributor Name**: Identity the developer.
3.  **Ask for Module Selection**: Confirm which of the **4 modules** (A, B, C, or D) will be focus of the session.
4.  **Read the ARCHITECTURE.md**: Familiarize itself with the "Developer Contract" and integration standards.
5.  **AI Git Automation**: The AI **must** manage all Git operations (Branching, Committing, and Pull Requests) as part of the session workflow.
6.  **Create/Sync Log**: Create the `name.md` file (e.g., `sanjay.md`) and initialize it with the module's target tasks.

---

## 👥 Contributor Workflow

To ensure seamless collaboration and progress tracking, the following rule applies to all team members:

- **📄 Individual Change Logs**: Every contributor has a dedicated document (named after them, e.g., `sanjay.md`) to track their specific modifications, architectural decisions, and tasks.
- **🤖 AI-Maintained**: These logs are primarily maintained and updated by the AI assistant during each session.
- **🛠️ Knowledge Continuity**: This system ensures that even if AI tool access is interrupted, every member has a clear, human-readable record of their work to continue using other development tools.

---

### ⚙️ Backend (Node.js/Express) - `/server`
The server-side logic is located in the `server/` directory, organized for security and scalability:

- **`server/config/`**: External service configurations (MongoDB connection, AWS S3 settings).
- **`server/controllers/`**: Request handlers and business logic for `auth`, `tasks`, and `submissions`.
- **`server/middleware/`**: Request interceptors (JWT Authentication & Role-Based Access Control).
- **`server/models/`**: Database schemas (Mongoose models for Users, Tasks, and Submissions).
- **`server/routes/`**: API endpoint definitions.
- **`server/services/`**: Integration logic for 3rd party services (e.g., S3 File Uploads).
- **`server/utils/`**: Helper functions and shared constants.

---

## 🛠️ Technology Stack

| Component | Technology |
| :--- | :--- |
| **Frontend** | Flutter (Mobile & Desktop Support) |
| **Backend** | Node.js, Express |
| **Database** | MongoDB (NoSQL) |
| **Local Storage** | SQLite / Hive (for Offline Mode) |
| **Storage** | AWS S3 (for Syncing) |
| **Authentication** | JWT (JSON Web Tokens) |

---

## 🚀 Getting Started

1. **Backend**: `cd server` and run `npm install`.
2. **Frontend**: `cd ..` (root) and run `flutter pub get`.

---

*Generated based on the Startup Research & Lead Generation Toolkit.*
