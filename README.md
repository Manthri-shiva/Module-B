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
| **Frontend** | Flutter (Dart), Riverpod |
| **Backend** | Node.js, Express |
| **Database** | MongoDB (NoSQL) |
| **Storage** | AWS S3 |
| **Authentication** | JWT (JSON Web Tokens) |

---

## 🚀 Getting Started

1. **Backend**: `cd server` and run `npm install`.
2. **Frontend**: `cd ..` (root) and run `flutter pub get`.

---

*Generated based on the Startup Research & Lead Generation Toolkit.*
