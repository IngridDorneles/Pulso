import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/task_model.dart';

/// Cartão de tarefa:
/// - toque no cartão (ou no quadrado) para marcar/desmarcar como concluída;
/// - arraste para a esquerda ou toque no X para remover.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  final TaskModel task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final done = task.isDone;

    return Dismissible(
      key: ValueKey('dismiss-${task.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: AppColors.tangerine,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.ink, width: 2.5),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'REMOVER',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
                color: AppColors.ink,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.delete_rounded, color: AppColors.ink),
          ],
        ),
      ),
      child: Semantics(
        button: true,
        checked: done,
        label: task.title,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onToggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
            decoration: BoxDecoration(
              color: done ? AppColors.doneTile : AppColors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.ink, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: done ? AppColors.cyan : AppColors.magenta,
                  offset: const Offset(5, 5),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Row(
              children: [
                _CheckSquare(checked: done),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: done
                              ? AppColors.ink.withAlpha(120)
                              : AppColors.ink,
                          decoration: done
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          decorationColor: AppColors.magenta,
                          decorationThickness: 2.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        done ? 'concluída' : 'em andamento',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                          color: done ? AppColors.doneText : AppColors.magenta,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remover tarefa',
                  onPressed: onDelete,
                  icon: const Icon(Icons.close_rounded, color: AppColors.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckSquare extends StatelessWidget {
  const _CheckSquare({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: checked ? AppColors.cyan : AppColors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.ink, width: 2.5),
      ),
      child: AnimatedScale(
        scale: checked ? 1 : 0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: const Icon(Icons.check_rounded, size: 20, color: AppColors.ink),
      ),
    );
  }
}
