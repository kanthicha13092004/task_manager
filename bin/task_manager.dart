// Main entry point for Task Manager application
import 'dart:io';

import 'package:task_manager/storage.dart';
import 'package:task_manager/task.dart';
import 'package:task_manager/task_manager.dart';
import 'package:task_manager/exception.dart';

// Make main async to use await
Future<void> main(List<String> arguments) async {
  print('Welcome to Task Manager CLI!');
  await runApp();
}

// Returns Dart runtime version information
String getDartVersion() {
  return 'Dart ${Platform.version.split(' ')[0]}';
}

// Main application logic
Future<void> runApp() async {
  var manager = TaskManager();
  final storage = TaskStorage('tasks.json');
  
  // Load existing tasks
  print('\n--- Loading Tasks ---');
  final loadedTasks = await storage.loadTasks();
  for (var task in loadedTasks) {
    manager.addTask(task);
  }
  
  // Add new tasks if none exist
  if (manager.allTasks.isEmpty) {
    print('No tasks found. Adding sample tasks...');
    manager.addTask(Task(
      id: '1',
      title: 'Learn Async Programming',
      dueDate: DateTime.now().add(Duration(days: 3)),
    ));
    manager.addTask(Task(
      id: '2',
      title: 'Master Future and await',
    ));
  }
  
  // Display all tasks
  print('\n--- Current Tasks ---');
  for (var task in manager.allTasks) {
    print(task);
  }

  // Interactive CLI loop
  String? prompt(String message) {
    stdout.write(message);
    return stdin.readLineSync();
  }

  DateTime? parseDate(String? input) {
    if (input == null) return null;
    final s = input.trim();
    if (s.isEmpty) return null;
    try {
      return DateTime.parse(s);
    } catch (_) {
      return null;
    }
  }

  void showMenu() {
    print('\n--- Task Manager Menu ---');
    print('1) List tasks');
    print('2) Add task');
    print('3) Edit task');
    print('4) Search tasks by title');
    print('5) Delete task');
    print('6) Save tasks to JSON');
    print('7) Load tasks from JSON');
    print('0) Exit');
  }

  bool running = true;
  while (running) {
    showMenu();
    final choice = prompt('\nEnter choice: ')?.trim();
    switch (choice) {
      case '1':
        print('\n--- All Tasks ---');
        if (manager.allTasks.isEmpty) {
          print('(no tasks)');
        } else {
          for (var t in manager.allTasks) {
            print(' - ${t.id}: ${t.title} (${t.isCompleted ? 'Completed' : 'Pending'})');
          }
        }
        break;

      case '2': // Add
        final id = prompt('Enter id: ')?.trim();
        final title = prompt('Enter title: ')?.trim();
        final description = prompt('Enter description (optional): ')?.trim() ?? '';
        final dueInput = prompt('Enter due date (ISO YYYY-MM-DD) or leave empty: ');
        final due = parseDate(dueInput);
        if (id == null || id.isEmpty) { print('Invalid id'); break; }
        if (title == null || title.isEmpty) { print('Invalid title'); break; }

        try {
          final newTask = Task(id: id, title: title, description: description, dueDate: due);
          manager.addTask(newTask);
          print('Task added: ${newTask.id}');
        } on DuplicateTaskException catch (e) {
          print('Cannot add task: ${e.message}');
        }
        break;

      case '3': // Edit
        final id = prompt('Enter id of task to edit: ')?.trim();
        if (id == null || id.isEmpty) { print('Invalid id'); break; }
        try {
          final existing = manager.getTask(id);
          print('Editing: ${existing.id}: ${existing.title}');
          final newTitle = prompt('New title (leave empty to keep): ');
          final newDesc = prompt('New description (leave empty to keep): ');
          final newDue = prompt('New due date (YYYY-MM-DD) or leave empty: ');
          final completedInput = prompt('Is completed? (y/n or leave empty): ');

          final updated = manager.updateTask(id,
              title: (newTitle != null && newTitle.trim().isNotEmpty) ? newTitle.trim() : null,
              description: (newDesc != null && newDesc.trim().isNotEmpty) ? newDesc.trim() : null,
              dueDate: parseDate(newDue),
              isCompleted: (completedInput != null && completedInput.trim().toLowerCase() == 'y') ? true :
                           (completedInput != null && completedInput.trim().toLowerCase() == 'n') ? false : null
          );
          print('Updated: ${updated.id}: ${updated.title}');
        } on TaskNotFoundException catch (e) {
          print('Not found: ${e.message}');
        } on InvalidTaskDataException catch (e) {
          print('Invalid data: ${e.message}');
        }
        break;

      case '4': // Search
        final q = prompt('Enter search query: ')?.trim() ?? '';
        final results = manager.searchTasksByTitle(q);
        print('\nSearch results (${results.length}):');
        for (var t in results) print(' - ${t.id}: ${t.title}');
        break;

      case '5': // Delete
        final id = prompt('Enter id to delete: ')?.trim();
        if (id == null || id.isEmpty) { print('Invalid id'); break; }
        try {
          final deleted = manager.deleteTask(id);
          print('Deleted ${deleted.id}');
        } on TaskNotFoundException catch (e) {
          print('Not found: ${e.message}');
        }
        break;

      case '6': // Save
        final ok = await storage.saveTasks(manager.allTasks);
        print(ok ? 'Saved tasks to ${storage.filePath}' : 'Save failed');
        break;

      case '7': // Load
        final loaded = await storage.loadTasks();
        // Replace current manager with a fresh one populated from storage
        manager = TaskManager();
        for (var t in loaded) {
          try { manager.addTask(t); } catch (_) {}
        }
        print('Loaded ${manager.allTasks.length} tasks from ${storage.filePath}');
        break;

      case '0':
      case '':
        running = false;
        break;

      default:
        print('Unknown choice');
    }
  }
  
  // Save tasks
  print('\n--- Saving Tasks ---');
  await storage.saveTasks(manager.allTasks);
  
  // Simulate async operation
  print('\n--- Testing Async Delay ---');
  await storage.simulateNetworkDelay();
  
  print('\nTask Manager session complete!');
}