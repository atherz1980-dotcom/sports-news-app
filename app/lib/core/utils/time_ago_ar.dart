import 'package:material_ui/material_ui.dart';

String formatTimeAgoAr(DateTime publishedAt, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final diff = reference.difference(publishedAt);

  if (diff.isNegative || diff.inSeconds < 60) {
    return 'الآن';
  }
  final minutes = diff.inMinutes;
  if (minutes == 1) return 'منذ دقيقة';
  if (minutes == 2) return 'منذ دقيقتين';
  if (minutes <= 10) return 'منذ $minutes دقائق';
  if (minutes < 60) return 'منذ $minutes دقيقة';

  final hours = diff.inHours;
  if (hours == 1) return 'منذ ساعة';
  if (hours == 2) return 'منذ ساعتين';
  if (hours <= 10) return 'منذ $hours ساعات';
  if (hours < 24) return 'منذ $hours ساعة';

  final days = diff.inDays;
  if (days == 1) return 'أمس';
  if (days == 2) return 'منذ يومين';
  if (days <= 10) return 'منذ $days أيام';
  if (days < 30) return 'منذ $days يوماً';

  final months = (days / 30).floor();
  if (months == 1) return 'منذ شهر';
  if (months == 2) return 'منذ شهرين';
  return 'منذ $months أشهر';
}

bool isBreakingArticle(DateTime publishedAt, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final diff = reference.difference(publishedAt);
  return !diff.isNegative && diff.inMinutes <= 90;
}

final RegExp _arabicCharsRegex = RegExp(r'[\u0600-\u06FF]');

TextDirection detectTextDirection(String text) {
  return _arabicCharsRegex.hasMatch(text)
      ? TextDirection.rtl
      : TextDirection.ltr;
}
