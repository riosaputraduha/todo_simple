# Pengingat Tugas Kuliah (College Task Reminder)

A simple **task and timetable manager for university students**, built with **Flutter**.  
This app helps students keep track of their assignments and weekly class schedule in one place, with a clean and minimal interface.

Data is stored in the cloud using a lightweight **REST API** powered by [MockAPI](https://mockapi.io/).

---

## Table of Contents

- [Features](#features)
- [Tech Stack](#tech-stack)
- [App Architecture](#app-architecture)
- [API Design](#api-design)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Screenshots](#screenshots)
- [Roadmap](#roadmap)
- [License](#license)
- [Contact](#contact)

---

## Features

### 1. Dashboard

- Summary cards:
  - Total tasks
  - Pending tasks
  - Completed tasks
- Progress bar showing completion percentage.
- Short list of pending tasks for quick attention.

### 2. Task Management

- Create new tasks with:
  - Course name
  - Task title
  - Deadline (text-based)
- Mark tasks as **done / not done** with a single tap.
- Filter tasks by status:
  - All
  - Pending
  - Completed
- Delete tasks with confirmation.
- All task data is persisted via a `tasks` REST API resource.

### 3. Class Timetable

- Weekly timetable grouped by day (Monday–Saturday).
- For each schedule entry:
  - Course
  - Day
  - Start time
  - End time
  - Room
- Create, update, and delete timetable entries.
- All schedule data is persisted via a `timetables` REST API resource.

### 4. UI/UX

- Minimal, clean, and student-friendly design.
- Material 3 with a single accent color.
- Consistent spacing and typography.
- Bottom navigation bar with three main sections:
  - Dashboard
  - Tasks
  - Timetable

---

## Tech Stack

- **Framework**: Flutter  
- **Language**: Dart  
- **UI**: Material Design 3  
- **HTTP Client**: `package:http/http.dart`  
- **Backend (mock)**: [MockAPI](https://mockapi.io/) – simple REST API for prototyping  

Target platforms:

- Android (emulator or physical device)  
- Web (tested on Chrome)  

---

## App Architecture

This project follows a simple layered structure:

- **Models**
  - `Task`
  - `ScheduleItem`

- **Services (Data Layer)**
  - `TaskApiService`
    - Handles CRUD operations for `/tasks`
  - `TimetableApiService`
    - Handles CRUD operations for `/timetables`

- **Screens (Presentation Layer)**
  - `HomePage`
    - Contains bottom navigation for Dashboard, Tasks, and Timetable
  - `DashboardPage`
    - Shows summary cards, progress bar, and a short list of pending tasks
  - `TaskListPage`
    - Shows tasks with tab-based filtering and CRUD actions
  - `TimetablePage`
    - Shows schedules grouped by day, with CRUD actions

- **Reusable Widgets**
  - `StatCard` – summary card for dashboard
  - `TaskTile` – single task row (title, course, deadline, status, delete)
  - `ScheduleTile` – single timetable row (course, time, room, edit, delete)

This separation of concerns makes the code easier to read, maintain, and extend.

---

## API Design

The app expects two main resources on MockAPI:

### 1. `tasks` Resource

- **Endpoint** (example)  

  ```text
  https://your-mockapi-base-url.mockapi.io/tasks
  ```

- **Sample JSON**

  ```json
  {
    "id": "1",
    "course": "Pemrograman Mobile",
    "title": "Tugas 1 - Layout Login",
    "deadline": "20 Des 2025",
    "isDone": false
  }
  ```

- **Mapped to**: `Task` model

### 2. `timetables` Resource

- **Endpoint** (example)  

  ```text
  https://your-mockapi-base-url.mockapi.io/timetables
  ```

- **Sample JSON**

  ```json
  {
    "id": "1",
    "course": "Basis Data",
    "day": "Rabu",
    "start": "10:00",
    "end": "11:40",
    "room": "R-301"
  }
  ```

- **Mapped to**: `ScheduleItem` model

Both resources implement standard REST operations:

- `GET /resource` – get all items  
- `POST /resource` – create new item  
- `PUT /resource/{id}` – update existing item  
- `DELETE /resource/{id}` – delete item  

---

## Project Structure

```text
lib/
  main.dart                 # App entry point & global theme

  models/
    task.dart               # Task model (assignments)
    schedule_item.dart      # ScheduleItem model (timetable entries)

  services/
    task_api_service.dart         # REST API client for /tasks
    timetable_api_service.dart    # REST API client for /timetables

  screens/
    home_page.dart          # Bottom navigation (Dashboard / Tasks / Timetable)
    dashboard_page.dart     # Summary & progress of tasks
    task_list_page.dart     # Task list with tabs & CRUD
    timetable_page.dart     # Timetable grouped by day with CRUD

  widgets/
    stat_card.dart          # Summary card widget for dashboard
    task_tile.dart          # Task list item widget
    schedule_tile.dart      # Timetable list item widget
```

---

## Getting Started

### Prerequisites

Make sure you have:

- [Flutter SDK](https://flutter.dev/docs/get-started/install) installed  
- A device/emulator or Chrome for Web  
- A MockAPI account with:
  - a `tasks` resource
  - a `timetables` resource

### 1. Clone the Repository

```bash
git clone https://github.com/riosaputraduha/todo_simple.git
cd todo_simple
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure API Endpoints

Open:

- `lib/services/task_api_service.dart`
- `lib/services/timetable_api_service.dart`

and set your MockAPI endpoints:

```dart
class TaskApiService {
  static const String tasksEndpoint =
      'https://your-mockapi-base-url.mockapi.io/tasks';
  // ...
}

class TimetableApiService {
  static const String timetablesEndpoint =
      'https://your-mockapi-base-url.mockapi.io/timetables';
  // ...
}
```

### 4. Run the App

Run on Android:

```bash
flutter run
```

Run on Chrome (Web):

```bash
flutter run -d chrome
```

For a smoother Web experience (without debug overhead):

```bash
flutter run -d chrome --release
```

---

## Screenshots


```markdown
![Dashboard](screenshots/dashboard.png)
![Tasks](screenshots/tasks.png)
![Timetable](screenshots/timetable.png)
```


---

## Roadmap

Potential future improvements:

- [ ] Use `DatePicker` and `TimePicker` for deadlines and class times  
- [ ] Highlight overdue tasks based on deadline  
- [ ] Add local notifications as reminders for tasks  
- [ ] Add grade management per course  
- [ ] Replace MockAPI with a real backend (Firebase / Supabase)  
- [ ] Add authentication (per-student accounts)  

---

## License

This project is currently shared for learning and portfolio purposes.  
You may adapt or extend it for your own educational use.

---

## Contact

Created by **Rio Saputra**  
- Email: `doehario@gmail.com`  
- GitHub: [@riosaputraduha](https://github.com/riosaputraduha)

Feel free to reach out if you have questions, suggestions, or want to collaborate.
