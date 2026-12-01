# College Notice Board

A responsive web application where college admins post notices and students view them by department and category. Built with Flutter Web and Firebase.

## Features

- Landing page with student registration and login
- Role-based access: **Admin** (post, edit, delete) and **Student** (view)
- Department-wise notices plus college-wide announcements
- Categories: General, Exams, Events, Placements, Holidays, with colour-coded badges
- Urgent notices with a red badge and a bell counter
- Search, department filter and sort (latest / oldest)
- File attachments (PDF, images, documents up to 10 MB)
- Notice detail panel and a responsive layout (sidebar on desktop, drawer on mobile)

## Tech Stack

| Layer | Technology |
|---|---|
| Frontend | Flutter Web (Dart) |
| Authentication | Firebase Authentication (email and password) |
| Database | Cloud Firestore with security rules |
| File uploads | Cloudinary (unsigned upload preset) |

## Screenshots

| Landing page | Dashboard |
|---|---|
| ![Landing](screenshots/landing.png) | ![Dashboard](screenshots/dashboard.png) |

| Notice details | Login |
|---|---|
| ![Details](screenshots/detail.png) | ![Login](screenshots/login.png) |

## Project Structure

```
lib/
├── main.dart
├── firebase_options.dart
├── core/        constants and theme
├── models/      Notice, AppUser
├── services/    auth, notices, file upload
├── screens/     landing, auth gate, login, home, add notice, notice detail
└── widgets/     sidebar, notice card, badges, stat cards, detail panel
```

## Getting Started

**Prerequisites:** Flutter SDK, Node.js, a Firebase account and a Cloudinary account.

1. Clone the repository and install packages:
   ```bash
   git clone https://github.com/MuthojuVyshnavi/college-notice-board.git
   cd college-notice-board
   flutter pub get
   ```
2. Create a Firebase project, enable **Email/Password** sign-in, and create a **Firestore** database.
3. Connect Flutter to your Firebase project (this regenerates `lib/firebase_options.dart`):
   ```bash
   dart pub global activate flutterfire_cli
   dart pub global run flutterfire_cli:flutterfire configure
   ```
4. Publish the Firestore rules below in the Firebase console.
5. In Cloudinary, create an **unsigned** upload preset named `notice_board_unsigned`, then set your cloud name in `lib/services/upload_service.dart`.
6. Run the app:
   ```bash
   flutter run -d chrome --web-port 5000
   ```
7. Register an account, then in Firestore open `users` → your document and change `role` from `student` to `admin`.

## Firestore Rules

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function isAdmin() {
      return request.auth != null &&
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }

    match /users/{uid} {
      allow read: if request.auth != null && (request.auth.uid == uid || isAdmin());
      allow create: if request.auth != null
                    && request.auth.uid == uid
                    && request.resource.data.role == 'student';
      allow update, delete: if false;
    }

    match /notices/{id} {
      allow read: if request.auth != null;
      allow create, update, delete: if isAdmin();
    }
  }
}
```

## Author

Built by **Vyshnavi**, Computer Science Engineering student at TRR College of Technology.
GitHub: [MuthojuVyshnavi](https://github.com/MuthojuVyshnavi)