import 'task.dart';
import 'exception.dart';

// Manages collection of tasks
class TaskManager {
  // Private list of tasks - only accessible within class
  final List<Task> _tasks = [];
  
  // Private map for quick task lookup by ID
  final Map<String, Task> _taskMap = {};
  
  // Set of task IDs for uniqueness checking
  final Set<String> _taskIds = {};
  
  // Getter for all tasks - returns unmodifiable list
  List<Task> get allTasks => List.unmodifiable(_tasks);
  
  // Getter for pending tasks only
  List<Task> get pendingTasks => 
      _tasks.where((task) => !task.isCompleted).toList();
  
  // Getter for completed tasks only
  List<Task> get completedTasks => 
      _tasks.where((task) => task.isCompleted).toList();
  
  // Add a new task
  bool addTask(Task task) {
    // Check if task ID already exists
    if (_taskIds.contains(task.id)) {
      throw DuplicateTaskException(task.id);
    }

    _tasks.add(task);
    _taskMap[task.id] = task;
    _taskIds.add(task.id);
    return true;
  }
  
  // Find task by ID - returns null if not found
  Task? findTaskById(String id) {
    return _taskMap[id];
  }

  // Get task by ID or throw when not found
  Task getTask(String id) {
    final task = findTaskById(id);
    if (task == null) throw TaskNotFoundException(id);
    return task;
  }

  // Update an existing task. Fields that are null are left unchanged.
  Task updateTask(String id, {
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  }) {
    final task = _taskMap[id];
    if (task == null) throw TaskNotFoundException(id);

    if (title != null && title.isEmpty) {
      throw InvalidTaskDataException('title', 'Title cannot be empty');
    }

    if (title != null) task.title = title;
    if (description != null) task.description = description;
    if (dueDate != null) task.dueDate = dueDate;
    if (isCompleted != null) task.isCompleted = isCompleted;

    return task;
  }
  
  // Remove task by ID
  bool removeTask(String id) {
    final task = _taskMap[id];
    if (task == null) {
      throw TaskNotFoundException(id);
    }
    
    _tasks.remove(task);
    _taskMap.remove(id);
    _taskIds.remove(id);
    return true;
  }

  // Delete task by ID (alias for removeTask that returns deleted Task)
  Task deleteTask(String id) {
    final task = _taskMap[id];
    if (task == null) throw TaskNotFoundException(id);
    removeTask(id);
    return task;
  }
  
  // Get tasks due within specified days
  List<Task> getTasksDueWithin(int days) {
    final deadline = DateTime.now().add(Duration(days: days));
    return _tasks.where((task) {
      final due = task.dueDate;
      return due != null && 
             due.isBefore(deadline) && 
             !task.isCompleted;
    }).toList();
  }
  
  // Count tasks by status
  Map<String, int> getTaskStats() {
    return {
      'total': _tasks.length,
      'pending': pendingTasks.length,
      'completed': completedTasks.length,
      'overdue': _tasks.where((t) => t.isOverdue()).length,
    };
  }

  // Search tasks by title (case-insensitive substring match)
  List<Task> searchTasksByTitle(String query) {
    final q = query.toLowerCase();
    return _tasks.where((t) => t.title.toLowerCase().contains(q)).toList();
  }
}