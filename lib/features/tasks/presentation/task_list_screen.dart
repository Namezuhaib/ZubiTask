import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/data/auth_repository.dart';
import '../data/task_repository.dart';
import '../domain/task_model.dart';
import 'widgets/task_card.dart';
import 'widgets/add_task_sheet.dart';

class TaskListScreen extends ConsumerWidget {
  const TaskListScreen({super.key});

  String _getCategory(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(date.year, date.month, date.day);
    final tomorrow = today.add(const Duration(days: 1));
    final nextWeek = today.add(const Duration(days: 7));

    if (taskDate.isBefore(today)) return 'Overdue';
    if (taskDate.isAtSameMomentAs(today)) return 'Today';
    if (taskDate.isAtSameMomentAs(tomorrow)) return 'Tomorrow';
    if (taskDate.isBefore(nextWeek)) return 'This Week';
    return 'Upcoming';
  }

  void _showTaskSheet(BuildContext context, {TaskModel? task}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddTaskSheet(taskToEdit: task),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksStream = ref.watch(tasksStreamProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'ZubiTask',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: Colors.cyanAccent,
                    size: 20,
                  ),
                  onPressed: () => ref.read(authRepositoryProvider).signOut(),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: tasksStream.when(
            data: (tasks) {
              if (tasks.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.widgets_outlined,
                        size: 50,
                        color: Colors.white.withOpacity(0.2),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No tasks added yet',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                );
              }

              Map<String, List<TaskModel>> groupedTasks = {
                'Overdue': [],
                'Today': [],
                'Tomorrow': [],
                'This Week': [],
                'Upcoming': [],
                'Completed': [],
              };

              for (var task in tasks) {
                if (task.isCompleted) {
                  groupedTasks['Completed']!.add(task);
                } else {
                  final category = _getCategory(task.dueDate);
                  groupedTasks[category]!.add(task);
                }
              }

              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                children: groupedTasks.entries.map((entry) {
                  if (entry.value.isEmpty) return const SizedBox.shrink();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
                        child: Text(
                          entry.key,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            color: entry.key == 'Overdue'
                                ? Colors.redAccent
                                : Colors.cyanAccent.withOpacity(0.8),
                          ),
                        ),
                      ),
                      ...entry.value.map(
                        (task) => TaskCard(
                          task: task,
                          onEdit: () => _showTaskSheet(context, task: task),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(color: Colors.cyanAccent),
            ),
            error: (error, stack) => Center(
              child: Text(
                'Error: $error',
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
