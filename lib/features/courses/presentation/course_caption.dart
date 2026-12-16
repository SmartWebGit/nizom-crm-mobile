import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// "450 TJS a month · 6 months" under a course's name; the parts the course has, in this order.
/// A SuperAdmin, who sees every branch, gets the branch too.
String courseCaption(
  AppLocalizations l10n,
  Course course, {
  bool withCenter = true,
}) {
  final price = course.price;
  final months = course.durationInMonth;
  return [
    if (price != null) l10n.coursesPricePerMonth(formatTjs(price)),
    if (months != null) l10n.coursesMonths(months),
    if (withCenter && course.centerName != null) course.centerName!,
  ].join(' · ');
}
