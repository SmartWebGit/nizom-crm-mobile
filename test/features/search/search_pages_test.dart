import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/search/presentation/search_pages.dart';

const _staff = [Role.superAdmin, Role.admin, Role.manager];

void main() {
  test('the search is the staff\'s', () {
    for (final role in Role.values) {
      expect(
        canAccessPath(role, AppRoutes.search),
        _staff.contains(role),
        reason: role.name,
      );
    }
  });

  test('every screen it lists is open to the role, each once', () {
    for (final role in _staff) {
      final pages = searchPages(role);
      final paths = [for (final page in pages) page.path];
      expect(paths.toSet().length, paths.length, reason: role.name);
      expect(paths, isNot(contains(AppRoutes.more)));
      for (final path in paths) {
        expect(canAccessPath(role, path), isTrue, reason: '$role $path');
      }
      expect(pages.first.inBar, isTrue);
      expect(paths, contains(AppRoutes.debtors));
    }
  });

  test('every role that searches may open the lists it searches in', () {
    // `SearchResults` asks for all five without looking at the role.
    for (final role in _staff) {
      for (final path in [
        AppRoutes.studentCard(1),
        AppRoutes.candidates,
        AppRoutes.groupJournal(1),
        AppRoutes.cohort(1),
        AppRoutes.mentorCard(1),
      ]) {
        expect(canAccessPath(role, path), isTrue, reason: '$role $path');
      }
    }
  });
}
