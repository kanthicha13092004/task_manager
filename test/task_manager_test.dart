import 'package:task_manager/task_manager.dart';
import 'package:task_manager/task.dart';
import 'package:task_manager/exception.dart';
import 'package:test/test.dart';

void main() {
  group('TaskManager CRUD', () {
    late TaskManager manager;

    setUp(() {
      manager = TaskManager();
    });

    test('create and read task', () {
      final task = Task(id: 't1', title: 'Test task');
      final added = manager.addTask(task);
      expect(added, isTrue);

      final fetched = manager.getTask('t1');
      expect(fetched.id, equals('t1'));
      expect(fetched.title, equals('Test task'));
    });

    test('update task', () {
      final task = Task(id: 't2', title: 'Old title');
      manager.addTask(task);

      final updated = manager.updateTask('t2', title: 'New title', isCompleted: true);
      expect(updated.title, equals('New title'));
      expect(updated.isCompleted, isTrue);
    });

    test('delete task', () {
      final task = Task(id: 't3', title: 'To be deleted');
      manager.addTask(task);

      final deleted = manager.deleteTask('t3');
      expect(deleted.id, equals('t3'));
      expect(() => manager.getTask('t3'), throwsA(isA<TaskNotFoundException>()));
    });
  });
}
