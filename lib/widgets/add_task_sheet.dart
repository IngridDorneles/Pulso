import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/date_helper.dart';
import '../core/utils/validators.dart';
import 'ink_field.dart';
import 'punch_button.dart';

/// Abre a folha de "Nova tarefa" e devolve o título digitado (ou null).
Future<String?> showAddTaskSheet(BuildContext context, DateTime day) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.night.withAlpha(150),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: AddTaskSheet(day: day),
    ),
  );
}

class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({super.key, required this.day});

  final DateTime day;

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  static const List<String> _suggestions = [
    'Estudar Flutter',
    'Beber água',
    'Revisar anotações',
    'Treinar',
    'Ler 20 páginas',
  ];

  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_title.text.trim());
  }

  void _useSuggestion(String text) {
    _title.text = text;
    _title.selection = TextSelection.collapsed(offset: text.length);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.ink, width: 2.5),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 46,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Nova tarefa',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.cyan,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: AppColors.ink, width: 2),
                    ),
                    child: Text(
                      DateHelper.formatShort(widget.day),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              InkField(
                controller: _title,
                label: 'O que precisa ser feito?',
                hint: 'Ex.: Entregar trabalho de Flutter',
                icon: Icons.edit_note_rounded,
                autofocus: true,
                validator: Validators.taskTitle,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in _suggestions)
                    GestureDetector(
                      onTap: () => _useSuggestion(s),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: AppColors.ink, width: 1.8),
                        ),
                        child: Text(
                          '+ $s',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              PunchButton(
                label: 'Adicionar tarefa',
                icon: Icons.add_rounded,
                color: AppColors.lime,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
