# ZubiTask - Premium Task Management Application

A sleek, modern, and production-ready task management application built using Flutter. The app features a high-fidelity Glassmorphic UI with dynamic state management, reactive local caching, and seamless gesture-driven workflows.

## 🚀 Key Features

- **Dynamic Workspaces:** Real-time synchronization and classification of tasks into logical time-frames (*Overdue, Today, Tomorrow, This Week, Upcoming, Completed*).
- **Daily Schedule Planner (Calendar View):** A laser-focused vertical timeline scroller mapping out scheduled tasks for the next 30 days.
- **Gesture-Driven Interactions (Native UX):** - *Swipe Left:* Triggers a swift delete action with visual warnings.
  - *Swipe Right:* Seamlessly opens the dynamic editing modal sheet.
- **Premium UI/UX Theme:** Deep slate gradients combined with neon cyan accents, offering a premium dark-mode appearance with fluid structural animations.

## 🛠️ Tech Stack & Architecture

- **Framework:** Flutter (Dart)
- **State Management:** Flutter Riverpod (Notifier & StreamProvider architecture)
- **Backend/Database:** Firebase Firestore (Real-time reactive streams)
- **Design Pattern:** Clean Architecture / Feature-First Directory Structure

## ⚙️ How To Run Locally

1. Clone the repository.
2. Ensure you have Flutter SDK installed.
3. Run the following commands in the root directory:
   ```bash
   flutter pub get
   flutter run