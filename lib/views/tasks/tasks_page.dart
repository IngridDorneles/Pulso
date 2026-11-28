import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helper.dart';
import '../../models/task_model.dart';
import '../../widgets/add_task_sheet.dart';
import '../../widgets/brutal_box.dart';
import '../../widgets/punch_button.dart';
import '../../widgets/task_tile.dart';
import '../../widgets/zigzag_clipper.dart';

/// Lista de tarefas de um dia: pendentes (A–Z) e depois concluídas (A–Z).
class TasksPage extends StatefulWidget {
  const TasksPage({super.key, required this.day});

  final DateTime day;

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  late DateTime _day = DateHelper.dateOnly(widget.day);

  void _changeDay(int delta) {
    setState(() => _day = DateTime(_day.year, _day.month, _day.day + delta));
  }

  Future<void> _addTask() async {
    final tasks = AppScope.of(context).tasks;
    final messenger = ScaffoldMessenger.of(context);
    final day = _day;
    final title = await showAddTaskSheet(context, day);
    if (title == null || title.trim().isEmpty) return;
    await tasks.add(title, day);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${title.trim()}" adicionada como pendente'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _deleteTask(TaskModel task) {
    final tasks = AppScope.of(context).tasks;
    tasks.remove(task.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${task.title}" removida'),
          duration: const Duration(seconds: 4),
          showCloseIcon: true,
          action: SnackBarAction(
            label: 'DESFAZER',
            onPressed: () => tasks.restore(task),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final tasks = AppScope.of(context).tasks;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.cream,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: PunchButton(
          label: 'Nova tarefa',
          icon: Icons.add_rounded,
          color: AppColors.lime,
          expand: false,
          onPressed: _addTask,
        ),
        body: ListenableBuilder(
          listenable: tasks,
          builder: (context, _) {
            final pending = tasks.pendingFor(_day);
            final done = tasks.doneFor(_day);
            final total = pending.length + done.length;

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _DayHeader(
                    day: _day,
                    pending: pending.length,
                    done: done.length,
                    onBack: () => Navigator.of(context).pop(),
                    onPrevious: () => _changeDay(-1),
                    onNext: () => _changeDay(1),
                  ),
                ),
                if (total == 0)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(),
                  )
                else ...[
                  SliverToBoxAdapter(
                    child: _GroupTitle(
                      title: 'Pendentes',
                      count: pending.length,
                      color: AppColors.magenta,
                    ),
                  ),
                  if (pending.isEmpty)
                    const SliverToBoxAdapter(
                      child: _InlineNote(
                        text: 'Tudo feito por hoje! 🎉',
                      ),
                    ),
                  _taskList(pending, tasks.toggle),
                  SliverToBoxAdapter(
                    child: _GroupTitle(
                      title: 'Concluídas',
                      count: done.length,
                      color: AppColors.cyan,
                    ),
                  ),
                  if (done.isEmpty)
                    const SliverToBoxAdapter(
                      child: _InlineNote(
                        text: 'Toque em uma tarefa para marcá-la como concluída.',
                      ),
                    ),
                  _taskList(done, tasks.toggle),
                  const SliverToBoxAdapter(child: SizedBox(height: 120)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _taskList(List<TaskModel> list, Future<void> Function(String) toggle) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 26, 0),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          for (final task in list)
            Padding(
              key: ValueKey(task.id),
              padding: const EdgeInsets.only(bottom: 14),
              child: TaskTile(
                task: task,
                onToggle: () => toggle(task.id),
                onDelete: () => _deleteTask(task),
              ),
            ),
        ]),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.day,
    required this.pending,
    required this.done,
    required this.onBack,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime day;
  final int pending;
  final int done;
  final VoidCallback onBack;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final total = pending + done;
    final progress = total == 0 ? 0.0 : done / total;

    return ClipPath(
      clipper: const ZigzagClipper(),
      child: Container(
        color: AppColors.night,
        padding: EdgeInsets.fromLTRB(20, top + 12, 20, 42),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _SquareButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Voltar ao calendário',
                  color: AppColors.lime,
                  onTap: onBack,
                ),
                const Spacer(),
                _SquareButton(
                  icon: Icons.chevron_left_rounded,
                  tooltip: 'Dia anterior',
                  color: AppColors.cream,
                  onTap: onPrevious,
                ),
                const SizedBox(width: 10),
                _SquareButton(
                  icon: Icons.chevron_right_rounded,
                  tooltip: 'Próximo dia',
                  color: AppColors.cream,
                  onTap: onNext,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  DateHelper.two(day.day),
                  style: const TextStyle(
                    fontSize: 84,
                    height: 0.95,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -4,
                    color: AppColors.lime,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateHelper.weekdayLong(day).toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.magenta,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '${DateHelper.monthName(day)} ${day.year}',
                        style: const TextStyle(
                          color: AppColors.cream,
                          fontWeight: FontWeight.w900,
                          fontSize: 24,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        'Dia ${DateHelper.formatShort(day)}',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _ProgressBar(value: progress),
            const SizedBox(height: 8),
            Text(
              total == 0
                  ? 'Nenhuma tarefa ainda'
                  : '$done de $total concluída${total == 1 ? '' : 's'}',
              style: const TextStyle(
                color: AppColors.cream,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.nightSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cream, width: 2),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: value),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => FractionallySizedBox(
            widthFactor: v.clamp(0.0, 1.0),
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.cyan, AppColors.lime],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SquareButton extends StatelessWidget {
  const _SquareButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.ink, width: 2.5),
          ),
          child: Icon(icon, color: AppColors.ink, size: 26),
        ),
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle({
    required this.title,
    required this.count,
    required this.color,
  });

  final String title;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
      child: Row(
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.6,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.ink, width: 2),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(height: 2.5, color: AppColors.ink),
          ),
        ],
      ),
    );
  }
}

class _InlineNote extends StatelessWidget {
  const _InlineNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: AppColors.muted,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 120),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 140,
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.rotate(
                  angle: 0.22,
                  child: const BrutalBox(
                    color: AppColors.cyan,
                    radius: 18,
                    offset: Offset(4, 4),
                    padding: EdgeInsets.all(34),
                    child: SizedBox.shrink(),
                  ),
                ),
                Transform.rotate(
                  angle: -0.12,
                  child: const BrutalBox(
                    color: AppColors.magenta,
                    radius: 18,
                    offset: Offset(4, 4),
                    padding: EdgeInsets.all(18),
                    child: Icon(
                      Icons.event_available_rounded,
                      size: 40,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Nada por aqui ainda',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Toque em "Nova tarefa" para planejar este dia. '
            'Toda tarefa começa como pendente.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
