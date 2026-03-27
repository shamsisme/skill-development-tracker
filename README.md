# Skill Tracker App

A sleek, dark-themed **Flutter** application designed to help users track their learning progress across various skills. The app allows users to create skill categories, manage specific tasks within those categories, and visualize their overall progress through intuitive progress bars.

## 🚀 Features

* **Skill Management:** Add and delete major skill categories (e.g., Web Development, Java, App Development).
* **Progress Tracking:** Visual progress bars that update automatically based on completed tasks.
* **Sub-Task Checklist:** Each skill contains a list of specific topics or tasks (e.g., Flutter, Dart, Bloc) with toggleable completion states.
* **Responsive UI:** A modern, dark-mode interface built with custom containers and smooth transitions.
* **Dynamic Calculations:** Progress percentages are calculated in real-time based on the ratio of completed tasks.

## 🛠️ Tech Stack

* **Framework:** [Flutter](https://flutter.dev/)
* **Language:** [Dart](https://dart.dev/)


## 🏁 Getting Started

### Prerequisites

* Flutter SDK installed on your machine.
* Android Studio / VS Code with Flutter and Dart extensions.

### Installation

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/shamsisme/skill-development-tracker
    ```
2.  **Navigate to the project directory:**
    ```bash
    cd skill-development-tracker
    ```
3.  **Install dependencies:**
    ```bash
    flutter pub get
    ```
4.  **Run the app:**
    ```bash
    flutter run
    ```

## 📂 Project Structure

```text
lib/
├── models/      # Data models for Skills and Tasks
├── pages/     # UI screens (Home, Task Details)
├── widgets/     # Reusable UI components (Progress bars, Skill cards)
└── main.dart    # Entry point of the application
```

---
