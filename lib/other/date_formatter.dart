
//////////////////////////////////////////DATE FORMATTER//////////////////////////////////////////

String formatAppDate(DateTime date) {

  final localDate = date.toLocal();

  final month = localDate.month.toString().padLeft(2, '0');
  final day = localDate.day.toString().padLeft(2, '0');
  final year = localDate.year;

  final hour = localDate.hour % 12 == 0
      ? 12
      : localDate.hour % 12;

  final minute = localDate.minute.toString().padLeft(2, '0');

  final period = localDate.hour >= 12 ? 'PM' : 'AM';

  return '$month-$day-$year $hour:$minute $period';
}
