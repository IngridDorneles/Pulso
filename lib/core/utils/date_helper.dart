/// Funções de data em português (sem depender do pacote intl).
class DateHelper {
  DateHelper._();

  static const List<String> months = [
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
  ];

  /// Semana começando na segunda-feira.
  static const List<String> weekdaysShort = [
    'SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM',
  ];

  static const List<String> weekdaysLong = [
    'Segunda-feira', 'Terça-feira', 'Quarta-feira', 'Quinta-feira',
    'Sexta-feira', 'Sábado', 'Domingo',
  ];

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String two(int value) => value.toString().padLeft(2, '0');

  /// Chave única do dia, ex.: 2026-11-28.
  static String key(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${two(date.month)}-${two(date.day)}';

  /// Ex.: 28/11/2026
  static String formatShort(DateTime date) =>
      '${two(date.day)}/${two(date.month)}/${date.year}';

  static String monthName(DateTime date) => months[date.month - 1];

  static String weekdayLong(DateTime date) => weekdaysLong[date.weekday - 1];

  static int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;
}
