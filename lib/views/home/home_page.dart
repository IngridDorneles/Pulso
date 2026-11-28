import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helper.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../widgets/brutal_box.dart';
import '../../widgets/pulse_calendar.dart';
import '../../widgets/punch_button.dart';
import '../../widgets/zigzag_clipper.dart';
import '../tasks/tasks_page.dart';

/// Tela de boas-vindas + calendário.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late DateTime _selected;
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final today = DateHelper.dateOnly(DateTime.now());
    _selected = today;
    _month = DateTime(today.year, today.month, 1);
  }

  void _selectDay(DateTime day) {
    // Tocar de novo no dia já selecionado abre a lista.
    if (DateHelper.isSameDay(day, _selected)) {
      _openDay();
      return;
    }
    setState(() => _selected = day);
  }

  void _openDay() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TasksPage(day: _selected)),
    );
  }

  Future<void> _confirmLogout() async {
    final scope = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.cream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.ink, width: 2.5),
        ),
        title: const Text(
          'Sair da conta?',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: const Text(
          'Suas tarefas continuam salvas neste aparelho.',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Cancelar',
              style: TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Sair',
              style: TextStyle(
                color: AppColors.magenta,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    scope.tasks.clear();
    await scope.auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.cream,
        body: ListenableBuilder(
          listenable: Listenable.merge([scope.auth, scope.tasks]),
          builder: (context, _) {
            final user = scope.auth.user;
            if (user == null) return const SizedBox.shrink();
            final tasks = scope.tasks;
            final dayTasks = tasks.tasksFor(_selected);

            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(
                    user: user,
                    pending: tasks.totalPending,
                    done: tasks.totalDone,
                    onLogout: _confirmLogout,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 26, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _SectionLabel(
                          text: 'escolha um dia',
                          color: AppColors.lime,
                        ),
                        const SizedBox(height: 14),
                        PulseCalendar(
                          focusedMonth: _month,
                          selectedDay: _selected,
                          summaries: tasks.summaries(),
                          onDaySelected: _selectDay,
                          onMonthChanged: (month) =>
                              setState(() => _month = month),
                        ),
                        const SizedBox(height: 24),
                        _DayPreview(day: _selected, tasks: dayTasks),
                        const SizedBox(height: 22),
                        PunchButton(
                          label: 'Abrir ${DateHelper.formatShort(_selected)}',
                          icon: Icons.arrow_forward_rounded,
                          color: AppColors.lime,
                          onPressed: _openDay,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.user,
    required this.pending,
    required this.done,
    required this.onLogout,
  });

  final UserModel user;
  final int pending;
  final int done;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;

    return ClipPath(
      clipper: const ZigzagClipper(),
      child: Container(
        color: AppColors.night,
        padding: EdgeInsets.fromLTRB(22, top + 18, 22, 44),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: -70,
              top: 40,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.nightSoft, width: 18),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Bem-vindo(a),',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            '${user.firstName}!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.cream,
                              fontWeight: FontWeight.w900,
                              fontSize: 40,
                              height: 1.05,
                              letterSpacing: -1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Tooltip(
                      message: 'Sair',
                      child: GestureDetector(
                        onTap: onLogout,
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.lime,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.ink, width: 2.5),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.magenta,
                                offset: Offset(3, 3),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.logout_rounded,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.lime,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: AppColors.ink, width: 2),
                  ),
                  child: Text(
                    'MEU RA  •  ${user.ra}',
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'pendentes',
                        value: pending,
                        color: AppColors.magenta,
                        shadow: AppColors.lime,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _StatCard(
                        label: 'concluídas',
                        value: done,
                        color: AppColors.cyan,
                        shadow: AppColors.tangerine,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.shadow,
  });

  final String label;
  final int value;
  final Color color;
  final Color shadow;

  @override
  Widget build(BuildContext context) {
    return BrutalBox(
      color: color,
      shadowColor: shadow,
      radius: 18,
      offset: const Offset(4, 4),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
              height: 1.1,
            ),
          ),
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.ink, width: 2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          text.toUpperCase(),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.6,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}

/// Prévia do dia selecionado: até 3 tarefas já na ordem correta.
class _DayPreview extends StatelessWidget {
  const _DayPreview({required this.day, required this.tasks});

  final DateTime day;
  final List<TaskModel> tasks;

  @override
  Widget build(BuildContext context) {
    final pending = tasks.where((t) => !t.isDone).length;
    final done = tasks.length - pending;
    final preview = tasks.take(3).toList();

    return BrutalBox(
      color: AppColors.cream,
      shadowColor: AppColors.cyan,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateHelper.weekdayLong(day),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
              color: AppColors.magenta,
            ),
          ),
          Text(
            '${day.day} de ${DateHelper.monthName(day).toLowerCase()}',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          if (tasks.isEmpty)
            const Text(
              'Dia livre por enquanto. Toque de novo no dia ou no botão abaixo para planejar.',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            )
          else ...[
            Text(
              '$pending pendente${pending == 1 ? '' : 's'}  ·  '
              '$done concluída${done == 1 ? '' : 's'}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 10),
            for (final task in preview)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: task.isDone ? AppColors.cyan : AppColors.magenta,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.ink, width: 1.5),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                          decoration: task.isDone
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (tasks.length > preview.length)
              Text(
                '+ ${tasks.length - preview.length} tarefa(s)',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.muted,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
