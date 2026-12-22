import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';

void main() {
  group('Sync counts', () {
    test('AppAction has 110 actions and routeRoles has 55 route patterns', () {
      expect(AppAction.values.length, 110);
      expect(appActionRoles.length, 110);
      expect(routeRoles.length, 55);
    });
  });

  group('can() action permissions per role', () {
    test('SuperAdmin has platform and center actions', () {
      expect(can(Role.superAdmin, AppAction.centersView), isTrue);
      expect(can(Role.superAdmin, AppAction.billingView), isTrue);
      expect(can(Role.superAdmin, AppAction.scheduleEditPast), isTrue);
      expect(can(Role.superAdmin, AppAction.homeView), isTrue);
    });

    test(
      'Manager has scheduleEditPast, contracts, cashControl, audit, employees',
      () {
        expect(can(Role.manager, AppAction.scheduleEditPast), isTrue);
        expect(can(Role.manager, AppAction.employeesContract), isTrue);
        expect(can(Role.manager, AppAction.cashControlView), isTrue);
        expect(can(Role.manager, AppAction.smsCashDeskDisable), isTrue);
        expect(can(Role.manager, AppAction.auditView), isTrue);
        expect(can(Role.manager, AppAction.centersView), isFalse);
      },
    );

    test('Admin has employees CRUD and cash desk, but not scheduleEditPast or contracts', () {
      expect(can(Role.admin, AppAction.employeesCreate), isTrue);
      expect(can(Role.admin, AppAction.employeesEdit), isTrue);
      expect(can(Role.admin, AppAction.employeesDelete), isTrue);
      expect(can(Role.admin, AppAction.studentsViewSensitive), isTrue);
      expect(can(Role.admin, AppAction.scheduleEditPast), isFalse);
      expect(can(Role.admin, AppAction.employeesContract), isFalse);
      expect(can(Role.admin, AppAction.smsCashDeskDisable), isFalse);
      expect(can(Role.admin, AppAction.cashControlView), isFalse);
    });

    test('Mentor has journalEdit, groupsViewLeftReason, homeView', () {
      expect(can(Role.mentor, AppAction.journalEdit), isTrue);
      expect(can(Role.mentor, AppAction.groupsViewLeftReason), isTrue);
      expect(can(Role.mentor, AppAction.homeView), isTrue);
      expect(can(Role.mentor, AppAction.studentsEdit), isFalse);
      expect(can(Role.mentor, AppAction.journalLessonMentor), isFalse);
      expect(can(Role.mentor, AppAction.scheduleEditPast), isFalse);
      expect(can(Role.mentor, AppAction.studentsViewSensitive), isFalse);
    });

    test('Student has read access to studentsView and settingsView only', () {
      expect(can(Role.student, AppAction.studentsView), isTrue);
      expect(can(Role.student, AppAction.settingsView), isTrue);
      expect(can(Role.student, AppAction.studentsViewSensitive), isFalse);
      expect(can(Role.student, AppAction.journalEdit), isFalse);
      expect(can(Role.student, AppAction.groupsViewLeftReason), isFalse);
    });

    test('User and null have no restricted actions', () {
      for (final action in AppAction.values) {
        expect(can(Role.user, action), isFalse);
        expect(can(null, action), isFalse);
      }
    });
  });

  group('canAccessPath() route permissions per role', () {
    test('a trailing * covers the prefix and everything under it', () {
      for (final path in [
        '/dashboard',
        '/dashboard/finance',
        '/dashboard/a/b',
      ]) {
        expect(canAccessPath(Role.admin, path), isTrue, reason: path);
        expect(canAccessPath(Role.manager, path), isTrue, reason: path);
        expect(canAccessPath(Role.student, path), isFalse, reason: path);
        expect(canAccessPath(Role.mentor, path), isFalse, reason: path);
      }
    });

    test('mobile-only routes: schedule for mentors, wallet for students', () {
      expect(canAccessPath(Role.mentor, '/profile/schedule'), isTrue);
      expect(canAccessPath(Role.student, '/profile/schedule'), isFalse);
      expect(canAccessPath(Role.admin, '/profile/schedule'), isFalse);
      expect(canAccessPath(Role.student, '/profile/wallet'), isTrue);
      expect(canAccessPath(Role.mentor, '/profile/wallet'), isFalse);
      expect(canAccessPath(Role.superAdmin, '/profile/wallet'), isFalse);
      expect(canAccessPath(Role.admin, '/students/5/wallet'), isTrue);
      expect(canAccessPath(Role.manager, '/students/5/wallet'), isTrue);
      expect(canAccessPath(Role.mentor, '/students/5/wallet'), isFalse);
      expect(canAccessPath(Role.student, '/students/5/wallet'), isFalse);
      // the mentor's students win over `/groups/:id`
      expect(canAccessPath(Role.mentor, '/groups/students'), isTrue);
      expect(canAccessPath(Role.student, '/groups/students'), isFalse);
      expect(canAccessPath(Role.admin, '/groups/students'), isFalse);
      // the profile itself stays open to every role
      expect(canAccessPath(Role.student, '/profile'), isTrue);
      expect(canAccessPath(Role.mentor, '/profile'), isTrue);
    });

    test("the student's schedule, wallet and comments are the student's", () {
      expect(canAccessPath(Role.student, '/schedule'), isTrue);
      expect(canAccessPath(Role.mentor, '/schedule'), isFalse);
      expect(canAccessPath(Role.student, '/profile/wallet'), isTrue);
      expect(canAccessPath(Role.admin, '/profile/wallet'), isFalse);
      expect(canAccessPath(Role.student, '/profile/wallet/history'), isTrue);
      expect(canAccessPath(Role.mentor, '/profile/wallet/history'), isFalse);
      expect(canAccessPath(Role.student, '/profile/comments'), isTrue);
      expect(canAccessPath(Role.mentor, '/profile/comments'), isFalse);
    });

    test('notifications: every role has a bell (web, 2026-12-11)', () {
      for (final role in Role.values) {
        expect(canAccessPath(role, '/notifications'), isTrue);
      }
    });

    test(
      'SuperAdmin accesses platform and center routes, except Mentor my-salary',
      () {
        expect(canAccessPath(Role.superAdmin, '/centers'), isTrue);
        expect(canAccessPath(Role.superAdmin, '/centers/10/edit'), isTrue);
        expect(canAccessPath(Role.superAdmin, '/billing'), isTrue);
        expect(canAccessPath(Role.superAdmin, '/cash-control'), isTrue);
        expect(canAccessPath(Role.superAdmin, '/my-salary'), isFalse);
        expect(canAccessPath(Role.superAdmin, '/my-salary/5'), isFalse);
      },
    );

    test('Manager accesses salary, cash-control, audit, notifications, but not platform routes', () {
      expect(canAccessPath(Role.manager, '/finance/salary'), isTrue);
      expect(
        canAccessPath(Role.manager, '/finance/salary/month-close'),
        isTrue,
      );
      expect(canAccessPath(Role.manager, '/cash-control'), isTrue);
      expect(canAccessPath(Role.manager, '/settings/audit'), isTrue);
      expect(canAccessPath(Role.manager, '/settings/login-log'), isTrue);
      expect(canAccessPath(Role.manager, '/notifications'), isTrue);
      expect(canAccessPath(Role.manager, '/centers'), isFalse);
      expect(canAccessPath(Role.manager, '/billing'), isFalse);
    });

    test('Admin accesses operational routes, blocked from salary, cash-control, audit', () {
      expect(canAccessPath(Role.admin, '/finance/income'), isTrue);
      expect(canAccessPath(Role.admin, '/employees/12'), isTrue);
      expect(canAccessPath(Role.admin, '/unmarked-lessons'), isTrue);
      expect(canAccessPath(Role.admin, '/settings/sms-logs/new'), isTrue);
      expect(canAccessPath(Role.admin, '/finance/salary'), isFalse);
      expect(canAccessPath(Role.admin, '/cash-control'), isFalse);
      expect(canAccessPath(Role.admin, '/settings/audit'), isFalse);
      expect(canAccessPath(Role.admin, '/timesheet'), isFalse);
    });

    test('Mentor accesses my-salary, notifications, groups and journals, blocked from create/edit', () {
      expect(canAccessPath(Role.mentor, '/my-salary'), isTrue);
      expect(canAccessPath(Role.mentor, '/my-salary/42'), isTrue);
      expect(canAccessPath(Role.mentor, '/notifications'), isTrue);
      expect(canAccessPath(Role.mentor, '/groups/5/journal'), isTrue);
      expect(canAccessPath(Role.mentor, '/employees'), isFalse);
    });

    test('Student accesses groups, journals, student detail, blocked from mutations and staff routes', () {
      expect(canAccessPath(Role.student, '/groups'), isTrue);
      expect(canAccessPath(Role.student, '/groups/5'), isTrue);
      expect(canAccessPath(Role.student, '/groups/5/journal'), isTrue);
      expect(canAccessPath(Role.student, '/students/99'), isTrue);
      expect(canAccessPath(Role.student, '/mentors'), isFalse);
      expect(canAccessPath(Role.student, '/notifications'), isTrue);
    });

    test('User accesses only unlisted routes', () {
      expect(canAccessPath(Role.user, '/profile'), isTrue);
      expect(canAccessPath(Role.user, '/login'), isTrue);
      expect(canAccessPath(Role.user, '/forgot-password'), isTrue);
      expect(canAccessPath(Role.user, '/r/receipt-123'), isTrue);
      expect(canAccessPath(Role.user, '/create/candidate/1'), isTrue);
      expect(canAccessPath(Role.user, '/students'), isFalse);
      expect(canAccessPath(Role.user, '/groups/5'), isFalse);
      expect(canAccessPath(Role.user, '/settings'), isFalse);
    });

    test(
      'matches multi-param segments and most specific pattern wins over :param',
      () {
        // Multi-param route: /cluster-groups/:id/subgroups/:subgroupId/journal
        expect(
          canAccessPath(Role.mentor, '/cluster-groups/4/subgroups/19/journal'),
          isTrue,
        );
        expect(
          canAccessPath(Role.student, '/cluster-groups/4/subgroups/19/journal'),
          isTrue,
        );
        expect(
          canAccessPath(Role.user, '/cluster-groups/4/subgroups/19/journal'),
          isFalse,
        );

        // Legacy multi-param route: /students/:id/cards/:cardId (staff only)
        expect(canAccessPath(Role.admin, '/students/7/cards/3'), isTrue);
        expect(canAccessPath(Role.student, '/students/7/cards/3'), isFalse);

        expect(canAccessPath(Role.student, '/students/42'), isTrue);

        // '/mentors' is staff only, one card '/mentors/:id' is open to a mentor too
        expect(canAccessPath(Role.mentor, '/mentors/7'), isTrue);
        expect(canAccessPath(Role.mentor, '/mentors'), isFalse);

        // Specificity: '/cluster-groups/create' must win over '/cluster-groups/:id'
        expect(canAccessPath(Role.student, '/cluster-groups/8'), isTrue);
        expect(canAccessPath(Role.student, '/cluster-groups/create'), isFalse);
      },
    );
  });

  group('roleRank, canManageRole, and getEmployeeRowAccess', () {
    test(
      'roleRank matches SuperAdmin(3) > Manager(2) > Admin(1) > others(0)',
      () {
        expect(getRoleRank(Role.superAdmin), 3);
        expect(getRoleRank(Role.manager), 2);
        expect(getRoleRank(Role.admin), 1);
        expect(getRoleRank(Role.mentor), 0);
        expect(getRoleRank(Role.student), 0);
        expect(getRoleRank(Role.user), 0);
        expect(getRoleRank(null), 0);
      },
    );

    test(
      'canManageRole enforces strict rank hierarchy with SuperAdmin override',
      () {
        expect(canManageRole(Role.superAdmin, Role.superAdmin), isTrue);
        expect(canManageRole(Role.superAdmin, Role.manager), isTrue);
        expect(canManageRole(Role.superAdmin, Role.admin), isTrue);
        expect(canManageRole(Role.superAdmin, Role.user), isTrue);

        expect(canManageRole(Role.manager, Role.superAdmin), isFalse);
        expect(canManageRole(Role.manager, Role.manager), isFalse);
        expect(canManageRole(Role.manager, Role.admin), isTrue);
        expect(canManageRole(Role.manager, Role.user), isTrue);

        expect(canManageRole(Role.admin, Role.superAdmin), isFalse);
        expect(canManageRole(Role.admin, Role.manager), isFalse);
        expect(canManageRole(Role.admin, Role.admin), isFalse);
        expect(canManageRole(Role.admin, Role.user), isTrue);

        expect(canManageRole(Role.mentor, Role.user), isFalse);
        expect(canManageRole(Role.student, Role.user), isFalse);
        expect(canManageRole(Role.user, Role.user), isFalse);
        expect(canManageRole(null, Role.user), isFalse);
      },
    );

    test('getEmployeeRowAccess handles self, SuperAdmin target, and rank hierarchy', () {
      const viewOnly = EmployeeRowAccess(
        canView: true,
        canEdit: false,
        canDelete: false,
      );
      const fullAccess = EmployeeRowAccess(
        canView: true,
        canEdit: true,
        canDelete: true,
      );

      // Own record is always view-only
      expect(
        getEmployeeRowAccess(
          actorRole: Role.superAdmin,
          employeeRole: Role.manager,
          actorId: '10',
          employeeId: 10,
        ),
        viewOnly,
      );

      // SuperAdmin row is view-only for another SuperAdmin and hidden for lower roles
      expect(
        getEmployeeRowAccess(
          actorRole: Role.superAdmin,
          employeeRole: Role.superAdmin,
          actorId: '1',
          employeeId: '2',
        ),
        viewOnly,
      );
      expect(
        getEmployeeRowAccess(
          actorRole: Role.manager,
          employeeRole: Role.superAdmin,
          actorId: '3',
          employeeId: '2',
        ),
        EmployeeRowAccess.none,
      );

      // Manager can manage Admin and User, but not another Manager
      expect(
        getEmployeeRowAccess(
          actorRole: Role.manager,
          employeeRole: Role.admin,
          actorId: '3',
          employeeId: '4',
        ),
        fullAccess,
      );
      expect(
        getEmployeeRowAccess(
          actorRole: Role.manager,
          employeeRole: Role.manager,
          actorId: '3',
          employeeId: '5',
        ),
        EmployeeRowAccess.none,
      );

      // Admin can manage User, but not another Admin
      expect(
        getEmployeeRowAccess(
          actorRole: Role.admin,
          employeeRole: Role.user,
          actorId: '4',
          employeeId: '6',
        ),
        fullAccess,
      );
      expect(
        getEmployeeRowAccess(
          actorRole: Role.admin,
          employeeRole: Role.admin,
          actorId: '4',
          employeeId: '7',
        ),
        EmployeeRowAccess.none,
      );
    });
  });

  test('bottom bar shows modules per role', () {
    List<String> paths(Role r) => visibleModules(r).map((m) => m.path).toList();
    expect(paths(Role.admin), [
      '/',
      '/groups',
      '/students',
      '/more',
      '/profile',
    ]);
    expect(paths(Role.manager), [
      '/',
      '/groups',
      '/students',
      '/more',
      '/profile',
    ]);
    expect(paths(Role.student), ['/', '/groups', '/schedule', '/profile']);
    expect(paths(Role.user), ['/', '/profile']);
    expect(paths(Role.mentor), [
      '/',
      '/groups',
      '/cluster-groups',
      '/my-salary',
      '/profile',
    ]);
  });
}
