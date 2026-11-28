import 'package:flutter/material.dart';

import '../controllers/task_controller.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/date_helper.dart';
import 'brutal_box.dart';

/// Calendário feito do zero (sem pacotes), com:
/// - semana começando na segunda;
/// - dia de hoje destacado em lima;
/// - dia selecionado em magenta com sombra dura;
/// - bolinhas indicando tarefas pendentes (magenta) e concluídas (ciano);
/// - troca de mês pelas setas ou arrastando para os lados.
class PulseCalendar extends StatelessWidget {
  const PulseCalendar({
    super.key,
    required this.focusedMonth,
    required this.selectedDay,
    required this.summaries,
    required this.onDaySelected,
    required this.onMonthChanged,
  });

  final DateTime focusedMonth;
  final DateTime selectedDay;
  final Map<String, DaySummary> summaries;
  final ValueChanged<DateTime> onDaySelected;
  final ValueChanged<DateTime> onMonthChanged;

  DateTime get _first => DateTime(focusedMonth.year, focusedMonth.month, 1);

  void _previousMonth() =>
      onMonthChanged(DateTime(_first.year, _first.month - 1, 1));

  void _nextMonth() =>
      onMonthChanged(DateTime(_first.year, _first.month + 1, 1));

  @override
  Widget build(BuildContext context) {
    final first = _first;
    final today = DateHelper.dateOnly(DateTime.now());
    final leading = first.weekday - 1; // células vazias antes do dia 1
    final days = DateHelper.daysInMonth(first.year, first.month);
    final totalCells = ((leading + days) / 7).ceil() * 7;

    return BrutalBox(
      color: AppColors.white,
      shadowColor: AppColors.magenta,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _ArrowButton(
                icon: Icons.chevron_left_rounded,
                tooltip: 'Mês anterior',
                onTap: _previousMonth,
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      DateHelper.monthName(first).toUpperCase(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      '${first.year}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              _ArrowButton(
                icon: Icons.chevron_right_rounded,
                tooltip: 'Próximo mês',
                onTap: _nextMonth,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Center(
                    child: Text(
                      DateHelper.weekdaysShort[i],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                        color: i >= 5 ? AppColors.magenta : AppColors.muted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: (details) {
              final velocity = details.primaryVelocity ?? 0;
              if (velocity < -200) _nextMonth();
              if (velocity > 200) _previousMonth();
            },
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: GridView.builder(
                key: ValueKey(DateHelper.key(first)),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: totalCells,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 6,
                  // altura fixa da célula: evita um calendário enorme
                  // em celulares com tela de alta densidade
                  mainAxisExtent: 42,
                ),
                itemBuilder: (context, index) {
                  final dayNumber = index - leading + 1;
                  if (dayNumber < 1 || dayNumber > days) {
                    return const SizedBox.shrink();
                  }
                  final date = DateTime(first.year, first.month, dayNumber);
                  return _DayCell(
                    date: date,
                    isSelected: DateHelper.isSameDay(date, selectedDay),
                    isToday: DateHelper.isSameDay(date, today),
                    summary: summaries[DateHelper.key(date)],
                    onTap: () => onDaySelected(date),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.ink, width: 2),
          ),
          child: Icon(icon, color: AppColors.ink, size: 26),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.isSelected,
    required this.isToday,
    required this.summary,
    required this.onTap,
  });

  final DateTime date;
  final bool isSelected;
  final bool isToday;
  final DaySummary? summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final highlighted = isSelected || isToday;
    final pending = summary?.pending ?? 0;
    final done = summary?.done ?? 0;

    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Dia ${date.day}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.magenta
                : (isToday ? AppColors.lime : Colors.transparent),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: highlighted ? AppColors.ink : Colors.transparent,
              width: 2,
            ),
            boxShadow: isSelected
                ? const [
                    BoxShadow(
                      color: AppColors.ink,
                      offset: Offset(3, 3),
                      blurRadius: 0,
                    ),
                  ]
                : const [],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: highlighted ? FontWeight.w900 : FontWeight.w700,
                  color: isSelected ? AppColors.white : AppColors.ink,
                ),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 7,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (pending > 0)
                      _Dot(isSelected ? AppColors.white : AppColors.magenta),
                    if (done > 0) const _Dot(AppColors.cyan),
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

class _Dot extends StatelessWidget {
  const _Dot(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink, width: 1),
      ),
    );
  }
}
