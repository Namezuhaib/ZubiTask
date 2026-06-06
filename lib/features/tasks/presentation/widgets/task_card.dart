import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zubitask/core/glass_card.dart';
import '../../data/task_repository.dart';
import '../../domain/task_model.dart';

class TaskCard extends ConsumerWidget {
  final TaskModel task;
  final VoidCallback onEdit;

  const TaskCard({super.key, required this.task, required this.onEdit});

  Color _getPriorityColor() {
    switch (task.priority) {
      case 'High':
        return Colors.redAccent;
      case 'Medium':
        return Colors.orangeAccent;
      case 'Low':
      default:
        return Colors.cyanAccent;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formattedDate = DateFormat('MMM dd, yyyy').format(task.dueDate);
    final priorityColor = _getPriorityColor();

    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.horizontal,
      background: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        decoration: BoxDecoration(
          color: Colors.cyanAccent.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Icon(Icons.edit_rounded, color: Colors.black87, size: 30),
      ),
      secondaryBackground: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        decoration: BoxDecoration(
          color: Colors.redAccent.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
          size: 30,
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          ref.read(taskRepositoryProvider).deleteTask(task.id);
          return true;
        } else if (direction == DismissDirection.startToEnd) {
          onEdit();
          return false;
        }
        return false;
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: GlassCard(
          padding: 16.0,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  final updatedTask = task.copyWith(
                    isCompleted: !task.isCompleted,
                  );
                  ref.read(taskRepositoryProvider).updateTask(updatedTask);
                },
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: task.isCompleted
                        ? Colors.cyanAccent.withOpacity(0.2)
                        : Colors.transparent,
                    border: Border.all(
                      color: task.isCompleted
                          ? Colors.cyanAccent
                          : Colors.white.withOpacity(0.4),
                      width: 2,
                    ),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: task.isCompleted
                      ? const Icon(
                          Icons.check,
                          size: 16,
                          color: Colors.cyanAccent,
                        )
                      : const SizedBox(width: 16, height: 16),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: task.isCompleted
                            ? Colors.white.withOpacity(0.4)
                            : Colors.white,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.description,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.6),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 12,
                          color: Colors.white.withOpacity(0.5),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          formattedDate,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.5),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: task.isCompleted
                                ? Colors.transparent
                                : priorityColor.withOpacity(0.1),
                            border: Border.all(
                              color: task.isCompleted
                                  ? Colors.grey
                                  : priorityColor.withOpacity(0.3),
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: task.isCompleted
                                      ? Colors.grey
                                      : priorityColor,
                                  boxShadow: task.isCompleted
                                      ? []
                                      : [
                                          BoxShadow(
                                            color: priorityColor.withOpacity(
                                              0.5,
                                            ),
                                            blurRadius: 4,
                                          ),
                                        ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                task.priority,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: task.isCompleted
                                      ? Colors.grey
                                      : priorityColor,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
