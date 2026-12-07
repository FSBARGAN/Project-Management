# Project Management App

A cross-platform Flutter app for planning a project's **tasks**, managing its **resources**, assigning resources to tasks, and calculating the **cost** of each task and of the whole project. Data is stored in **Cloud Firestore**, so it stays in sync across devices.

## Features

- **Tasks**: add tasks with an ID, name, start date and finish date. The duration in days is calculated automatically.
- **Resources**: add resources of three types:
  - **Work**: people or equipment billed by the hour (standard rate in $/hr and maximum units).
  - **Material**: consumables with a material label and a standard rate.
  - **Cost**: fixed costs such as fees or travel.
- **Assign Resources**: pick one or more resources for each task from a multi-select dialog.
- **Tasks & Resources**: a table showing every task with the resources assigned to it.
- **Cost**: the calculated cost of each task.
- **Project Cost**: a breakdown of all task costs plus the total project cost.

## How costs are calculated

| Resource type | Formula |
|---|---|
| Work | standard rate × 8 hours × task duration (days) |
| Material | standard rate × 10 (material `0`) or × 100 (material `00`) |
| Cost | fixed cost amount |

A task's cost is the sum of its assigned resources. The project cost is the sum of all task costs.

## Tech stack

- **Flutter / Dart** (SDK `>=3.3.4 <4.0.0`)
- **Firebase**: `firebase_core`, `cloud_firestore`, `firebase_auth`
- **UI**: `google_fonts`, `lottie` animations, `intl` for date formatting
- Platforms: Android, iOS, Web, Windows, macOS and Linux

## Project structure

```
lib/
├── main.dart                # App entry point, initializes Firebase
├── firebase_options.dart    # Firebase configuration
├── model/                   # Data models (Task, Resource)
├── screens/
│   ├── Home.dart            # Home screen: Add Task / Add Resource / Assign Resource
│   ├── AddTask.dart
│   ├── AddResources.dart
│   ├── AssignResources.dart
│   ├── Tasks.dart           # All tasks
│   ├── Resources.dart       # All resources
│   ├── TR.dart              # Tasks with their assigned resources
│   ├── Cost.dart            # Cost per task
│   ├── TotalCost.dart       # Total project cost
│   └── drawer.dart          # Side navigation menu
├── service/                 # Firebase service helpers
└── widgets/                 # Reusable widgets
assets/
├── images/
└── animations/              # Lottie animations
```

## Firestore collections

| Collection | Contents |
|---|---|
| `tasks` | `id`, `name`, `duration`, `startDate`, `endDate` |
| `resources` | `id`, `resourceName`, `type`, plus `St.rate`, `Max`, `Cost` or `material` depending on the type |
| `assignment` | one document per task ID, holding the list of assigned resource IDs |
| `counters` | auto-increment counters for task and resource IDs |

## Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.x
- A Firebase project with Cloud Firestore enabled

### Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/FSBARGAN/Project-Management.git
   cd Project-Management
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Connect your own Firebase project (recommended), which regenerates `lib/firebase_options.dart` and the platform config files:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
4. Run the app:
   ```bash
   flutter run
   ```

## Usage

1. From **Home**, add your tasks with their start and finish dates.
2. Add the resources the project needs (Work, Material or Cost).
3. Open **Assign Resource** and assign resources to each task.
4. Use the side menu to view tasks, resources, cost per task and the total project cost.
