import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/task_model.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

class TaskRepository {
  final FirebaseFirestore _firestore;

  TaskRepository(this._firestore);

  CollectionReference get _tasksCollection => _firestore.collection('tasks');

  Future<void> addTask(TaskModel task) async {
    try {
      await _tasksCollection.doc(task.id).set(task.toMap());
    } catch (e) {
      throw Exception('Failed to add task: $e');
    }
  }

  Stream<List<TaskModel>> getUserTasks(String userId) {
    return _tasksCollection
        .where('userId', isEqualTo: userId)
        .orderBy('dueDate')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return TaskModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Future<void> updateTask(TaskModel task) async {
    try {
      await _tasksCollection.doc(task.id).update(task.toMap());
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await _tasksCollection.doc(taskId).delete();
    } catch (e) {
      throw Exception('Failed to delete task: $e');
    }
  }
}

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return TaskRepository(firestore);
});

final tasksStreamProvider = StreamProvider<List<TaskModel>>((ref) {
  final user = ref.watch(authRepositoryProvider).currentUser;
  
  if (user == null) {
    return Stream.value([]);
  }

  final repository = ref.watch(taskRepositoryProvider);
  return repository.getUserTasks(user.uid);
});