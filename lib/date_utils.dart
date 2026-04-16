import 'package:timezone/timezone.dart' as tz;

/// Returns the next occurrence of a birthday at midnight (00:00)
/// Input format: "dd/MM/yyyy"
/// Returns: TZDateTime set to midnight on the next birthday (this year or next)
tz.TZDateTime getNextBirthdayDate(String date) {
  final parts = date.split('/');
  final int day = int.parse(parts[0]);
  final int month = int.parse(parts[1]);

  final now = tz.TZDateTime.now(tz.local);

  // Create birthday at midnight this year
  tz.TZDateTime nextBirthday = tz.TZDateTime(
    tz.local,
    now.year,
    month,
    day,
    0, // midnight hour
    0, // minute
    0, // second
  );

  // If this year's birthday has already passed (including today after midnight),
  // use next year
  if (nextBirthday.isBefore(now) || nextBirthday.isAtSameMomentAs(now)) {
    nextBirthday = tz.TZDateTime(
      tz.local,
      now.year + 1,
      month,
      day,
      0,
      0,
      0,
    );
  }

  return nextBirthday;
}

/// Returns the number of days until the next birthday
/// 0 = today, 1 = tomorrow, etc.
int getDaysUntilBirthday(String date) {
  final nextBirthday = getNextBirthdayDate(date);
  final now = tz.TZDateTime.now(tz.local);

  // Get today at midnight for accurate day counting
  final today = tz.TZDateTime(
    tz.local,
    now.year,
    now.month,
    now.day,
  );

  return nextBirthday.difference(today).inDays;
}
