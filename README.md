
# Flutter Task Manager App

## Overview
This Flutter app allows users to manage tasks with the following features:

- Add, delete, and complete tasks.
- Assign and update task priorities (Low, Medium, High).
- Sort tasks automatically by priority (High at the top).
- Save tasks locally using Shared Preferences.
- Toggle between Light and Dark themes.


## Features

### Task Management
- **Add Task**: Enter a task name and select a priority, then tap "Add".
- **Complete Task**: Use the checkbox to mark a task as completed or incomplete.
- **Delete Task**: Tap the delete button to remove a task.
- **Edit Priority**: Change a task's priority anytime using the dropdown next to it.

### Task Priority
- Assign priority when creating a task (Low, Medium, High).
- Sort tasks automatically by priority (High → Medium → Low).
- Change priority after creation and the list will re-sort.

### Persistence
- Tasks are saved locally using Shared Preferences.
- Closing and reopening the app retains all tasks and their status.

### Theming
- Light/Dark mode toggle in the app bar.
- Theme applies to the entire app instantly.

---

## Dependencies
- flutter
- shared_preferences: ^2.1.1

---