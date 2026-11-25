import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/centers/data/centers_repository.dart';
import 'package:nizom_crm_mobile/features/centers/domain/center_option.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_status.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/screens/mentor_salary_screen.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/screens/mentor_schedule_screen.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/screens/profile_screen.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/screens/profile_settings_screen.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_header.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_header_skeleton.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_wallet_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/subscription_readonly_banner.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/update_profile_picture_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/gender_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/kpi_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _l10n = AppLocalizationsRu();

const _sampleStudentUser = UserProfile(
  id: 52,
  fullName: 'Бобоев Алишер',
  phoneNumber: '931234567',
  email: 'alisher@nizom.tj',
  role: Role.student,
  centerName: 'Nizom Academy',
);

final _sampleAdminProfile = UserProfile(
  id: 14,
  fullName: 'Каримов Фарход',
  phoneNumber: '+992905551122',
  email: 'farkhod@nizom.tj',
  address: 'Душанбе, пр. Рудаки 45',
  dateOfBirth: DateTime(1994, 5, 10),
  age: 32,
  gender: Gender.male,
  activeStatus: GroupStatus.active,
  role: Role.admin,
  centerName: 'Nizom Academy',
);

final _sampleUserRoleProfile = UserProfile(
  id: 19,
  fullName: 'Зокирова Мадина',
  phoneNumber: '+992912223344',
  email: null,
  gender: null,
  activeStatus: GroupStatus.active,
  role: Role.user,
  centerName: 'Nizom Academy',
);

final _sampleMentorProfile = UserProfile(
  id: 21,
  fullName: 'Шарипов Рустам',
  phoneNumber: '+992927778899',
  email: 'rustam@nizom.tj',
  address: 'Худжанд, мкр 18',
  dateOfBirth: DateTime(1990, 3, 15),
  age: 36,
  gender: Gender.female,
  activeStatus: GroupStatus.active,
  role: Role.mentor,
  centerName: 'Nizom Academy',
);

const _sampleSuperAdminProfile = UserProfile(
  id: 1,
  fullName: 'Рахимов Далер',
  phoneNumber: '+992980000001',
  email: 'admin@nizom.tj',
  role: Role.superAdmin,
  centerName: 'Nizom HQ',
);

final _sampleStudentDetail = StudentProfileDetail(
  id: 52,
  fullName: 'Бобоев Алишер',
  email: 'alisher@nizom.tj',
  phone: '931234567',
  address: 'Душанбе, ул. Айни 12',
  birthday: DateTime(2005, 8, 20),
  gender: Gender.male,
  username: 'alisher_52',
  centerName: 'Nizom Academy',
  createdAt: DateTime(2025, 9, 1),
  guardians: const [
    StudentGuardian(id: 1, phoneNumber: '931112233', relation: 'Father'),
  ],
);

final _sampleStudySummary = StudentStudySummary(
  attendanceRatePercent: 94,
  presentCount: 17,
  lateCount: 1,
  absentCount: 1,
  averageGrade: 91,
  scoredLessonsCount: 12,
  activeGroupsCount: 2,
  studyingSince: DateTime(2025, 9, 1),
);

final _samplePaymentSummary = StudentPaymentSummary(
  dueDate: DateTime(2026, 11, 25),
  isOverdue: false,
  previousDebt: 0,
  totalDue: 250,
  items: [
    StudentPaymentItem(
      groupId: 10,
      groupName: 'Flutter Mobile #1',
      originalAmount: 500,
      discountAmount: 0,
      paidAmount: 250,
      balance: 250,
      dueDate: DateTime(2026, 11, 25),
      isOverdue: false,
    ),
  ],
);

const _sampleWalletAccount = StudentWalletAccount(
  accountCode: 'ACC-0052',
  balance: 1200,
  isActive: true,
);

final _sampleStudentGroups = [
  const StudentGroupOverviewItem(
    groupId: 10,
    groupName: 'Flutter Mobile #1',
    courseName: 'Flutter',
    isActiveMembership: true,
    paymentStatus: 1,
    averageScore: 91,
    attendanceRatePercent: 95,
  ),
  const StudentGroupOverviewItem(
    groupId: 11,
    groupName: 'Backend .NET #2',
    courseName: 'C#',
    isActiveMembership: true,
    paymentStatus: 2,
    averageScore: 84,
    attendanceRatePercent: 80,
  ),
  StudentGroupOverviewItem(
    groupId: 8,
    groupName: 'Dart Base #3',
    courseName: 'Dart',
    isActiveMembership: false,
    leaveDate: DateTime(2026, 6, 30),
    paymentStatus: 1,
    averageScore: 98,
    attendanceRatePercent: 100,
  ),
];

final _sampleComments = [
  StudentJournalComment(
    id: 1,
    groupName: 'Flutter Mobile #1',
    comment: 'Отлично справился с заданием на 100 сомони бонуса',
    commentCategory: 1,
    entryDate: DateTime(2026, 10, 14),
    commentAuthorName: 'Шарипов Рустам',
  ),
];

final _sampleMentorDashboard = MentorDashboard(
  stats: const MentorDashboardStats(
    totalStudents: 42,
    activeGroups: 3,
    completedLessons: 18,
    averageRating: 4.9,
  ),
  groups: const [
    MentorDashboardGroup(
      groupId: 10,
      groupName: 'Flutter Mobile #1',
      courseName: 'Flutter',
      lessonDays: '1,3,5',
      startTime: '14:00',
      endTime: '16:00',
      studentCount: 15,
      status: GroupStatus.active,
      classroomName: 'Кабинет 204',
    ),
    MentorDashboardGroup(
      groupId: 11,
      groupName: 'Archived Group #0',
      courseName: 'Dart',
      lessonDays: '2,4',
      startTime: '10:00',
      endTime: '12:00',
      studentCount: 1,
      status: GroupStatus.completed,
    ),
  ],
  recentLessons: [
    // Future date must be filtered out by P0-4.
    MentorDashboardLesson(
      lessonId: 399,
      groupId: 10,
      groupName: 'Flutter Mobile #1',
      lessonDate: DateTime(2099, 1, 1),
      topic: 'Future Lesson Must Not Appear',
      presentCount: 0,
      absentCount: 0,
    ),
    MentorDashboardLesson(
      lessonId: 301,
      groupId: 10,
      groupName: 'Flutter Mobile #1',
      lessonDate: DateTime(2026, 10, 14),
      topic: 'Riverpod State Management',
      presentCount: 14,
      absentCount: 1,
    ),
  ],
  salaryHistory: const [],
  totalPaid: 3500,
  weeklySchedule: const [
    MentorScheduleItem(
      dayOfWeek: 1,
      startTime: '14:00',
      endTime: '16:00',
      groupId: 10,
      groupName: 'Flutter Mobile #1',
      classroomName: 'Кабинет 204',
    ),
  ],
  recentActivities: [
    MentorActivityItem(
      id: 1,
      title: 'Проведён урок в группе Flutter Mobile #1',
      description: 'Бонус 500 сомони (ID: 42)',
      createdAt: parseDate(dushanbeToday()),
    ),
  ],
);

final _samplePayrollRecords = [
  MentorSalaryItem(
    payrollRecordId: 501,
    month: 10,
    year: 2026,
    amount: 3500,
    status: 3,
    paidDate: DateTime(2026, 10, 31),
    centerName: 'Nizom Academy',
  ),
  const MentorSalaryItem(
    payrollRecordId: 502,
    month: 9,
    year: 2026,
    amount: 3200,
    status: 2,
    centerName: 'Nizom Academy',
  ),
  const MentorSalaryItem(
    payrollRecordId: 503,
    month: 8,
    year: 2026,
    amount: 3100,
    status: 3,
    centerName: 'Nizom Academy',
  ),
  const MentorSalaryItem(
    payrollRecordId: 504,
    month: 7,
    year: 2026,
    amount: 2900,
    status: 3,
    centerName: 'Nizom Academy',
  ),
];

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._session);

  final AuthSession? _session;
  int logouts = 0;

  @override
  Future<AuthSession?> build() async => _session;

  @override
  Future<void> logout() async {
    logouts++;
  }
}

class _FakeCentersRepository extends CentersRepository {
  _FakeCentersRepository() : super(Dio());

  @override
  Future<List<CenterOption>> simple() async => const [
    CenterOption(id: 1, name: 'Nizom Dushanbe'),
    CenterOption(id: 2, name: 'Nizom Khujand'),
  ];
}

class _FakeUserRepository extends UserRepository {
  _FakeUserRepository({
    Future<UserProfile> Function()? onMe,
    Future<MentorDashboard> Function()? onMentorDashboard,
    Future<List<MentorSalaryItem>> Function()? onPayroll,
    Future<StudentProfileDetail> Function()? onStudentDetail,
    Future<StudentStudySummary> Function()? onStudentSummary,
    Future<StudentPaymentSummary> Function()? onStudentPayment,
    Future<List<StudentGroupOverviewItem>> Function()? onStudentGroups,
    Future<StudentWalletAccount?> Function()? onStudentWallet,
    Future<List<StudentJournalComment>> Function()? onStudentComments,
    this.changeEmailError,
    this.changePasswordError,
  }) : _onMe = onMe ?? (() async => _sampleStudentUser),
       _onMentorDashboard =
           onMentorDashboard ?? (() async => _sampleMentorDashboard),
       _onPayroll = onPayroll ?? (() async => _samplePayrollRecords),
       _onStudentDetail = onStudentDetail ?? (() async => _sampleStudentDetail),
       _onStudentSummary =
           onStudentSummary ?? (() async => _sampleStudySummary),
       _onStudentPayment =
           onStudentPayment ?? (() async => _samplePaymentSummary),
       _onStudentGroups = onStudentGroups ?? (() async => _sampleStudentGroups),
       _onStudentWallet = onStudentWallet ?? (() async => _sampleWalletAccount),
       _onStudentComments = onStudentComments ?? (() async => _sampleComments),
       super(Dio());

  Future<UserProfile> Function() _onMe;
  final Future<MentorDashboard> Function() _onMentorDashboard;
  Future<List<MentorSalaryItem>> Function() _onPayroll;
  final Future<StudentProfileDetail> Function() _onStudentDetail;
  final Future<StudentStudySummary> Function() _onStudentSummary;
  final Future<StudentPaymentSummary> Function() _onStudentPayment;
  final Future<List<StudentGroupOverviewItem>> Function() _onStudentGroups;
  final Future<StudentWalletAccount?> Function() _onStudentWallet;
  final Future<List<StudentJournalComment>> Function() _onStudentComments;

  final Object? changeEmailError;
  final Object? changePasswordError;
  int meCalls = 0;
  int payrollCalls = 0;
  int changeEmailCalls = 0;
  int changePasswordCalls = 0;
  String? lastNewEmail;
  String? lastOldPassword;
  String? lastNewPassword;
  String? lastConfirmPassword;

  @override
  Future<UserProfile> me() {
    meCalls++;
    return _onMe();
  }

  @override
  Future<void> changeEmail({required String newEmail}) async {
    changeEmailCalls++;
    lastNewEmail = newEmail;
    final error = changeEmailError;
    if (error != null) throw error;
  }

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    changePasswordCalls++;
    lastOldPassword = oldPassword;
    lastNewPassword = newPassword;
    lastConfirmPassword = confirmPassword;
    final error = changePasswordError;
    if (error != null) throw error;
  }

  @override
  Future<MentorDashboard> mentorDashboard() => _onMentorDashboard();

  @override
  Future<List<MentorSalaryItem>> myPayrollRecords({int? year}) {
    payrollCalls++;
    return _onPayroll();
  }

  @override
  Future<StudentProfileDetail> studentDetail(int studentId) =>
      _onStudentDetail();

  @override
  Future<StudentStudySummary> studentStudySummary(int studentId) =>
      _onStudentSummary();

  @override
  Future<StudentPaymentSummary> studentPaymentSummary(int studentId) =>
      _onStudentPayment();

  @override
  Future<List<StudentGroupOverviewItem>> studentGroupsOverview(int studentId) =>
      _onStudentGroups();

  @override
  Future<StudentWalletAccount?> studentWalletAccount(int studentId) =>
      _onStudentWallet();

  @override
  Future<List<StudentJournalComment>> studentJournalComments(
    int studentId, {
    int pageNumber = 1,
    int pageSize = 20,
  }) => _onStudentComments();
}

/// A very tall window for tests that read many blocks of one long profile.
const _tallScreen = Size(412, 2400);

Future<
  ({
    _FakeAuthController auth,
    _FakeUserRepository repo,
    ProviderContainer container,
  })
>
_pumpProfile(
  WidgetTester tester, {
  _FakeUserRepository? repository,
  ThemeData? theme,
  Locale locale = AppLocales.ru,
  Size size = const Size(412, 915),
  double textScale = 1.0,
  bool isReadOnly = false,
  bool settle = true,
  AuthSession? session,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final auth = _FakeAuthController(session);
  final repo = repository ?? _FakeUserRepository();
  final centersRepo = _FakeCentersRepository();

  final router = GoRouter(
    initialLocation: AppRoutes.profile,
    routes: [
      GoRoute(
        path: AppRoutes.profile,
        builder: (_, _) => const Scaffold(body: ProfileScreen()),
        routes: [
          GoRoute(
            path: 'settings',
            builder: (_, _) => const ProfileSettingsScreen(),
          ),
          GoRoute(
            path: 'schedule',
            builder: (_, _) => const MentorScheduleScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.mySalary,
        builder: (_, _) => const MentorSalaryScreen(),
      ),
      GoRoute(
        path: AppRoutes.groups,
        builder: (_, _) => const Scaffold(body: Text('Groups tab')),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, state) =>
                Scaffold(body: Text('Group ${state.pathParameters['id']}')),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authControllerProvider.overrideWith(() => auth),
        userRepositoryProvider.overrideWithValue(repo),
        centersRepositoryProvider.overrideWithValue(centersRepo),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          final activeLocale = ref.watch(localeProvider);
          return MaterialApp.router(
            theme: theme ?? AppTheme.light,
            locale: locale != AppLocales.ru ? locale : activeLocale,
            supportedLocales: AppLocales.supported,
            localizationsDelegates: AppLocales.delegates,
            routerConfig: router,
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(textScale)),
                child: child!,
              );
            },
          );
        },
      ),
    ),
  );

  final container = ProviderScope.containerOf(
    tester.element(find.byType(ProfileScreen)),
  );
  if (isReadOnly) {
    container.read(subscriptionProvider.notifier).setIsReadOnly(true);
  }
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return (auth: auth, repo: repo, container: container);
}

/// The student's name as shown in the header (the details card repeats it further down).
Finder _headerName(String name) =>
    find.descendant(of: find.byType(ProfileHeader), matching: find.text(name));

void main() {
  group('layout, header and themes', () {
    testWidgets(
      'shows compact student header, gear icon and keeps settings on separate screen',
      (tester) async {
        await _pumpProfile(tester);

        expect(find.text(_l10n.navProfile), findsOneWidget);
        expect(find.byIcon(Icons.settings_outlined), findsOneWidget);

        // Compact header: name, Role · Center (no ID in header), formatted phone.
        expect(_headerName('Бобоев Алишер'), findsOneWidget);
        expect(find.text('Студент · Nizom Academy'), findsOneWidget);
        expect(find.text('+992 93 123 45 67'), findsOneWidget);
        expect(
          tester.getSize(find.byType(ProfileHeader)).height,
          lessThan(183),
        );

        // Settings & logout are not cluttering the root profile screen.
        expect(find.text(_l10n.language), findsNothing);
        expect(find.text(_l10n.theme), findsNothing);
        expect(find.text(_l10n.logout), findsNothing);

        // No raw strings on screen.
        expect(find.textContaining('Withdraw'), findsNothing);
        expect(find.textContaining('сомони'), findsNothing);
        expect(find.textContaining('ALIF-9912'), findsNothing);
        expect(find.textContaining('ACC-0052'), findsNothing);
        expect(find.textContaining('null'), findsNothing);

        // Camera icon in header opens UpdateProfilePictureSheet.
        expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);
        await tester.tap(find.byIcon(Icons.photo_camera_outlined));
        await tester.pumpAndSettle();
        expect(find.byType(UpdateProfilePictureSheet), findsOneWidget);
        expect(find.text(_l10n.photoSourceCamera), findsOneWidget);
        expect(find.text(_l10n.photoSourceGallery), findsOneWidget);
        await tester.tapAt(Offset.zero);
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'renders Student & Mentor without overflow on 360x640, dark theme, all locales and 1.3x scale',
      (tester) async {
        for (final locale in AppLocales.supported) {
          for (final profile in [_sampleStudentUser, _sampleMentorProfile]) {
            await _pumpProfile(
              tester,
              repository: _FakeUserRepository(onMe: () async => profile),
              theme: AppTheme.dark,
              locale: locale,
              size: const Size(360, 640),
              textScale: 1.3,
            );
          }
        }
      },
    );

    testWidgets('handles very long user name and group name without overflow', (
      tester,
    ) async {
      final longNameRepo = _FakeUserRepository(
        onMe: () async => UserProfile(
          id: 52,
          fullName: 'Муҳаммадҷонзода Абдураҳмон Иброҳимович',
          phoneNumber: '+992931234567',
          email: 'very.long.email.address@nizom-academy.tj',
          role: Role.student,
          centerName: 'Филиали маркази таълимии Низом дар шаҳри Душанбе',
        ),
        onStudentGroups: () async => const [
          StudentGroupOverviewItem(
            groupId: 10,
            groupName: 'Интенсивный курс мобильной разработки Flutter + Riverpod для продвинутых групп #2026',
            courseName: 'Мобильная разработка Flutter',
            isActiveMembership: true,
            paymentStatus: 2,
            attendanceRatePercent: 95,
          ),
        ],
      );

      await _pumpProfile(
        tester,
        repository: longNameRepo,
        locale: AppLocales.tg,
        size: const Size(360, 640),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('loading, errors and read-only states', () {
    testWidgets(
      'shows SkeletonGroup while profile loads, then replaces seamlessly',
      (tester) async {
        final completer = Completer<UserProfile>();
        await _pumpProfile(
          tester,
          repository: _FakeUserRepository(onMe: () => completer.future),
          settle: false,
        );

        expect(find.byType(SkeletonGroup), findsOneWidget);
        expect(find.byType(ProfileHeaderSkeleton), findsOneWidget);

        completer.complete(_sampleStudentUser);
        await tester.pumpAndSettle();

        expect(find.byType(ProfileHeaderSkeleton), findsNothing);
        expect(_headerName('Бобоев Алишер'), findsOneWidget);
      },
    );

    testWidgets('shows ErrorState on /User/me failure and retries', (
      tester,
    ) async {
      final repo = _FakeUserRepository(
        onMe: () async =>
            throw const ApiException(kind: ApiErrorKind.noConnection),
      );
      await _pumpProfile(tester, repository: repo);

      expect(find.text(_l10n.errorNoConnection), findsOneWidget);
      expect(find.text(_l10n.retry), findsOneWidget);
      // Gear button remains available even when profile fails to load.
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);

      repo._onMe = () async => _sampleStudentUser;
      await tester.tap(find.text(_l10n.retry));
      await tester.pumpAndSettle();

      expect(_headerName('Бобоев Алишер'), findsOneWidget);
      expect(repo.meCalls, 2);
    });

    testWidgets(
      'one failing block shows BlockErrorCard with retry while remaining blocks stay alive (P0-5)',
      (tester) async {
        final repo = _FakeUserRepository(
          onMe: () async => _sampleMentorProfile,
          onPayroll: () async =>
              throw const ApiException(kind: ApiErrorKind.noConnection),
        );
        await _pumpProfile(tester, repository: repo);

        // Mentor KPIs and dashboard blocks loaded normally despite payroll failure.
        expect(find.text(_l10n.mentorTotalStudents), findsOneWidget);
        expect(find.text('42'), findsOneWidget);
        expect(find.byType(BlockErrorCard), findsOneWidget);
        expect(find.text(_l10n.blockLoadError), findsOneWidget);

        // Retry only reloads the failed block and recovers cleanly.
        repo._onPayroll = () async => _samplePayrollRecords;
        await tester.tap(find.widgetWithText(TextButton, _l10n.retry));
        await tester.pumpAndSettle();

        expect(find.byType(BlockErrorCard), findsNothing);
        expect(find.text(_l10n.blockLoadError), findsNothing);
        expect(find.textContaining('Октябрь 2026'), findsOneWidget);
        expect(repo.payrollCalls, 2);
      },
    );

    testWidgets(
      '403 hides restricted block cleanly without error card, and empty secondary blocks hide',
      (tester) async {
        final repo = _FakeUserRepository(
          onMe: () async => _sampleStudentUser,
          onStudentWallet: () async => throw const ApiException(
            kind: ApiErrorKind.forbidden,
            statusCode: 403,
          ),
          onStudentComments: () async => const [],
          onStudentGroups: () async => const [],
        );
        await _pumpProfile(tester, repository: repo);

        expect(find.text(_l10n.studentWalletAndPayments), findsNothing);
        expect(find.text(_l10n.blockLoadError), findsNothing);
        expect(find.text(_l10n.studentMentorCommentsTitle), findsNothing);
        expect(find.text(_l10n.studentNoActiveGroups), findsOneWidget);
      },
    );

    testWidgets('read-only subscription shows banner and disables mutations', (
      tester,
    ) async {
      await _pumpProfile(tester, isReadOnly: true);

      expect(find.byType(SubscriptionReadOnlyBanner), findsOneWidget);
      expect(find.text(_l10n.subscriptionReadOnlyBanner), findsOneWidget);

      // Tapping photo button in read-only mode does not open sheet
      expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.photo_camera_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(UpdateProfilePictureSheet), findsNothing);

      await tester.scrollUntilVisible(
        find.text('alisher@nizom.tj'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('alisher@nizom.tj'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('alisher@nizom.tj'));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.changeEmailNew), findsNothing);

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(SubscriptionReadOnlyBanner), findsOneWidget);

      await tester.tap(find.text(_l10n.profileChangePassword));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.changePasswordOld), findsNothing);
    });
  });

  group('settings screen, language, theme, email, password, logout', () {
    testWidgets(
      'opens settings via gear icon, switches language/theme, validates email/password and logs out',
      (tester) async {
        final (:auth, :repo, :container) = await _pumpProfile(tester);

        await tester.tap(find.byIcon(Icons.settings_outlined));
        await tester.pumpAndSettle();

        expect(find.text(_l10n.settings), findsOneWidget);

        // Theme switcher shows sun / moon / computer icons next to the labels.
        expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
        expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
        expect(find.byIcon(Icons.computer_outlined), findsOneWidget);

        await tester.tap(find.text('TJ'));
        await tester.pumpAndSettle();
        expect(container.read(localeProvider).languageCode, 'tg');

        await tester.tap(find.text('RU'));
        await tester.pumpAndSettle();

        await tester.tap(find.text(_l10n.themeDark));
        await tester.pumpAndSettle();
        expect(container.read(themeModeProvider), ThemeMode.dark);

        // About app row has version without chevron.
        expect(find.text('1.0.0'), findsOneWidget);

        // Support sheet opens.
        await tester.tap(find.text(_l10n.profileSupport));
        await tester.pumpAndSettle();
        expect(find.text(_l10n.authNeedHelp), findsOneWidget);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        // Change email validation + submission.
        await tester.tap(find.text(_l10n.profileChangeEmail));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField), 'bad-email');
        await tester.pump();
        await tester.tap(find.text(_l10n.forgotSave));
        await tester.pumpAndSettle();
        expect(find.text(_l10n.validationEmailInvalid), findsOneWidget);

        await tester.enterText(
          find.byType(TextFormField),
          'new.alisher@nizom.tj',
        );
        await tester.pump();
        await tester.tap(find.text(_l10n.forgotSave));
        await tester.pumpAndSettle();
        expect(repo.changeEmailCalls, 1);
        expect(repo.lastNewEmail, 'new.alisher@nizom.tj');
        expect(find.text(_l10n.changeEmailSuccess), findsOneWidget);

        // Change password validation + submission.
        await tester.tap(find.text(_l10n.profileChangePassword));
        await tester.pumpAndSettle();
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'old-pass');
        await tester.enterText(fields.at(1), 'new-password-8');
        await tester.enterText(fields.at(2), 'new-password-8');
        await tester.pump();
        await tester.tap(find.text(_l10n.forgotSave));
        await tester.pumpAndSettle();
        expect(repo.changePasswordCalls, 1);
        expect(find.text(_l10n.changePasswordSuccess), findsOneWidget);

        // Logout asks confirmation.
        await tester.scrollUntilVisible(
          find.text(_l10n.logout),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text(_l10n.logout));
        await tester.tap(find.text(_l10n.logout));
        await tester.pumpAndSettle();
        expect(find.text(_l10n.logoutConfirm), findsOneWidget);
        await tester.tap(find.widgetWithText(AppButton, _l10n.logout).last);
        await tester.pumpAndSettle();
        expect(auth.logouts, 1);
      },
    );

    testWidgets(
      'shows localized error on changeEmail and changePassword API failures without leaking raw server text',
      (tester) async {
        final repo = _FakeUserRepository(
          changeEmailError: const ApiException(
            kind: ApiErrorKind.badRequest,
            statusCode: 400,
            serverMessage: 'RAW SERVER EMAIL ERROR',
          ),
          changePasswordError: const ApiException(
            kind: ApiErrorKind.badRequest,
            statusCode: 400,
            serverMessage: 'RAW SERVER PASSWORD ERROR',
          ),
        );
        await _pumpProfile(tester, repository: repo);

        await tester.tap(find.byIcon(Icons.settings_outlined));
        await tester.pumpAndSettle();

        await tester.tap(find.text(_l10n.profileChangeEmail));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField), 'taken@nizom.tj');
        await tester.pump();
        await tester.tap(find.text(_l10n.forgotSave));
        await tester.pumpAndSettle();
        expect(find.text(_l10n.changeEmailError), findsOneWidget);
        expect(find.text('RAW SERVER EMAIL ERROR'), findsNothing);

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        await tester.tap(find.text(_l10n.profileChangePassword));
        await tester.pumpAndSettle();
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'wrong-old');
        await tester.enterText(fields.at(1), 'new-password-8');
        await tester.enterText(fields.at(2), 'new-password-8');
        await tester.pump();
        await tester.tap(find.text(_l10n.forgotSave));
        await tester.pumpAndSettle();
        expect(find.text(_l10n.changePasswordError), findsOneWidget);
        expect(find.text('RAW SERVER PASSWORD ERROR'), findsNothing);
      },
    );

    testWidgets(
      'Change email: save is inactive until a different valid address is typed, and a server error goes away on edit',
      (tester) async {
        final repo = _FakeUserRepository(
          changeEmailError: const ApiException(
            kind: ApiErrorKind.badRequest,
            statusCode: 400,
            serverMessage: 'RAW SERVER EMAIL ERROR',
          ),
        );
        await _pumpProfile(tester, repository: repo);

        await tester.tap(find.byIcon(Icons.settings_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.text(_l10n.profileChangeEmail));
        await tester.pumpAndSettle();

        VoidCallback? onSave() => tester
            .widget<AppButton>(find.widgetWithText(AppButton, _l10n.forgotSave))
            .onPressed;

        // The current address is prefilled: there is nothing to save yet.
        expect(onSave(), isNull);

        await tester.enterText(find.byType(TextFormField), 'bad-email');
        await tester.pump();
        expect(onSave(), isNull);
        expect(find.text(_l10n.validationEmailInvalid), findsOneWidget);

        await tester.enterText(find.byType(TextFormField), 'taken@nizom.tj');
        await tester.pump();
        expect(onSave(), isNotNull);
        expect(find.text(_l10n.validationEmailInvalid), findsNothing);

        await tester.pump();

        await tester.tap(find.text(_l10n.forgotSave));
        await tester.pumpAndSettle();
        expect(find.text(_l10n.changeEmailError), findsOneWidget);

        // One more character: the old server error is gone.
        await tester.enterText(find.byType(TextFormField), 'taken2@nizom.tj');
        await tester.pump();
        expect(find.text(_l10n.changeEmailError), findsNothing);
        expect(onSave(), isNotNull);
      },
    );

    testWidgets(
      'Change password: save is inactive until all three fields are filled in correctly',
      (tester) async {
        await _pumpProfile(tester);

        await tester.tap(find.byIcon(Icons.settings_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.text(_l10n.profileChangePassword));
        await tester.pumpAndSettle();

        VoidCallback? onSave() => tester
            .widget<AppButton>(find.widgetWithText(AppButton, _l10n.forgotSave))
            .onPressed;

        final fields = find.byType(TextFormField);
        expect(onSave(), isNull);

        await tester.enterText(fields.at(0), 'old-pass');
        await tester.enterText(fields.at(1), 'new-password-8');
        await tester.pump();
        expect(onSave(), isNull);

        await tester.enterText(fields.at(2), 'different-8');
        await tester.pump();
        expect(onSave(), isNull);

        await tester.enterText(fields.at(2), 'new-password-8');
        await tester.pump();
        expect(onSave(), isNotNull);
      },
    );
  });

  group('role-specific sections', () {
    testWidgets(
      'SuperAdmin switches center via CenterPickerSheet and logout resets it',
      (tester) async {
        final (:container, :auth, :repo) = await _pumpProfile(
          tester,
          repository: _FakeUserRepository(
            onMe: () async => _sampleSuperAdminProfile,
          ),
        );
        expect(repo.meCalls, 1);
        expect(find.text(_l10n.allCenters), findsWidgets);

        await tester.tap(find.text(_l10n.fieldCenter));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Nizom Khujand'));
        await tester.pumpAndSettle();

        expect(container.read(selectedCenterIdProvider), 2);
        expect(find.text('Nizom Khujand'), findsWidgets);

        await tester.tap(find.byIcon(Icons.settings_outlined));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text(_l10n.logout),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text(_l10n.logout));
        await tester.tap(find.text(_l10n.logout));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(AppButton, _l10n.logout).last);
        await tester.pumpAndSettle();

        expect(auth.logouts, 1);
        expect(container.read(selectedCenterIdProvider), isNull);
      },
    );

    testWidgets(
      'Admin and User roles show PersonalInfoCard without duplicate header info and use gender-agreed muted placeholders',
      (tester) async {
        await _pumpProfile(
          tester,
          repository: _FakeUserRepository(
            onMe: () async => _sampleAdminProfile,
          ),
        );

        expect(find.text(_l10n.profilePersonalInfoTitle), findsOneWidget);
        // Name & phone shown once (only in header, not repeated in personal info card).
        expect(find.text('Каримов Фарход'), findsOneWidget);
        expect(find.text('+992 90 555 11 22'), findsOneWidget);
        expect(find.byType(GenderBadge), findsOneWidget);
        expect(find.text(_l10n.genderMale), findsOneWidget);
        // Active status badge hidden when active (only exceptions show badges).
        expect(find.text(_l10n.groupStatusActive), findsNothing);

        // User role without gender hides Gender row and uses gender-agreed placeholders:
        // birthday -> "Не указана"; email & address -> "Не указан".
        await _pumpProfile(
          tester,
          repository: _FakeUserRepository(
            onMe: () async => _sampleUserRoleProfile,
          ),
        );
        expect(find.text(_l10n.fieldGender), findsNothing);
        expect(find.byType(GenderBadge), findsNothing);
        expect(find.text(_l10n.notSpecifiedFeminine), findsOneWidget);
        expect(find.text(_l10n.notSpecifiedMasculine), findsNWidgets(2));
        expect(find.text(_l10n.notSpecified), findsNothing);
      },
    );

    testWidgets(
      'Mentor shows KpiGrid, 3 salary months -> /my-salary, groups with plural, past-only lessons, formatted activities, schedule link -> full weekdays, GenderBadge',
      (tester) async {
        await _pumpProfile(
          tester,
          repository: _FakeUserRepository(
            onMe: () async => _sampleMentorProfile,
          ),
        );

        expect(find.byType(KpiGrid), findsOneWidget);
        expect(find.text('42'), findsOneWidget);

        // Salary preview shows 3 months formatted as "Месяц YYYY", hides 4th month (July).
        expect(find.textContaining('Октябрь 2026'), findsOneWidget);
        expect(find.textContaining('Сентябрь 2026'), findsOneWidget);
        expect(find.textContaining('Август 2026'), findsOneWidget);
        expect(find.textContaining('Июль 2026'), findsNothing);

        // Open All -> /my-salary while salary card is in view.
        await tester.tap(find.text(_l10n.showAll).first);
        await tester.pumpAndSettle();

        expect(find.byType(MentorSalaryScreen), findsOneWidget);
        expect(find.textContaining('Июль 2026'), findsOneWidget);

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // Groups show plural count and badge only on completed group, not active.
        final scrollable = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text(_l10n.mentorMyGroups),
          300,
          scrollable: scrollable,
        );
        expect(find.textContaining('15 студентов'), findsOneWidget);
        expect(find.textContaining('1 студент'), findsOneWidget);
        expect(find.text(_l10n.groupStatusActive), findsNothing);
        expect(find.text(_l10n.groupStatusCompleted), findsOneWidget);

        // Recent lessons filter out future dates (P0-4).
        await tester.scrollUntilVisible(
          find.text(_l10n.mentorRecentLessons),
          300,
          scrollable: scrollable,
        );
        expect(find.text('Riverpod State Management'), findsOneWidget);
        expect(find.text('Future Lesson Must Not Appear'), findsNothing);

        // Activities group by day ("Сегодня") and sanitize somoni -> TJS and strip IDs (P0-3, P1-3).
        await tester.scrollUntilVisible(
          find.text(_l10n.mentorActivitiesTitle),
          300,
          scrollable: scrollable,
        );
        expect(find.text(_l10n.dateToday), findsOneWidget);
        expect(find.textContaining('Бонус 500 TJS'), findsOneWidget);
        expect(find.textContaining('сомони'), findsNothing);
        expect(find.textContaining('ID: 42'), findsNothing);

        // Female GenderBadge in personal info block.
        await tester.scrollUntilVisible(
          find.byType(GenderBadge),
          300,
          scrollable: scrollable,
        );
        expect(find.text(_l10n.genderFemale), findsOneWidget);

        // Navigate to MentorWeeklySchedule and verify full weekday headings ("Понедельник").
        await tester.scrollUntilVisible(
          find.text(_l10n.mentorWeeklySchedule),
          300,
          scrollable: scrollable,
        );
        // Bring the row to the middle: at the very top it sits under the fixed profile header.
        await Scrollable.ensureVisible(
          tester.element(find.text(_l10n.mentorWeeklySchedule)),
          alignment: 0.5,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(_l10n.mentorWeeklySchedule));
        await tester.pumpAndSettle();

        expect(find.byType(MentorScheduleScreen), findsOneWidget);
        expect(find.text(_l10n.dayMonday), findsOneWidget);
        expect(find.text('14:00–16:00 · Кабинет 204'), findsOneWidget);
      },
    );

    testWidgets(
      'Mentor recent lesson without a topic uses the group as its title instead of a cut "no topic" placeholder',
      (tester) async {
        final repo = _FakeUserRepository(
          onMe: () async => _sampleMentorProfile,
          onMentorDashboard: () async => MentorDashboard(
            stats: const MentorDashboardStats(
              totalStudents: 10,
              activeGroups: 1,
              completedLessons: 5,
              averageRating: 4.5,
            ),
            recentLessons: [
              MentorDashboardLesson(
                lessonId: 1,
                groupId: 10,
                groupName: 'Математика 9 класс',
                lessonDate: DateTime(2026, 10, 14),
                topic: null,
                presentCount: 0,
                absentCount: 0,
              ),
            ],
          ),
        );

        await _pumpProfile(tester, repository: repo, size: _tallScreen);

        expect(find.text(_l10n.mentorNoTopic), findsNothing);
        expect(find.text('Математика 9 класс'), findsOneWidget);
        expect(find.text('14.10.2026'), findsOneWidget);
        expect(find.text(_l10n.mentorAttendanceNotMarked), findsOneWidget);
      },
    );

    testWidgets(
      'Mentor hides raw ID=276/service-code and money activities, collapses duplicates, caps at 3, and skips the rating tile when null',
      (tester) async {
        final today = parseDate(dushanbeToday())!;
        final yesterday = today.subtract(const Duration(days: 1));
        final repo = _FakeUserRepository(
          onMe: () async => _sampleMentorProfile,
          onMentorDashboard: () async => MentorDashboard(
            stats: const MentorDashboardStats(
              totalStudents: 10,
              activeGroups: 1,
              completedLessons: 5,
              averageRating: null,
            ),
            recentActivities: [
              MentorActivityItem(
                id: 9,
                type: 'group_charge_failed_insufficient',
                title:
                    'Не удалось списать оплату за группу: недостаточно средств',
                createdAt: today,
              ),
              MentorActivityItem(id: 1, title: 'Урок ID=276', createdAt: today),
              MentorActivityItem(
                id: 2,
                title: 'LessonCreated',
                createdAt: today,
              ),
              MentorActivityItem(
                id: 3,
                title: 'status=active',
                createdAt: today,
              ),
              MentorActivityItem(
                id: 4,
                title: 'Проведён урок в группе Flutter #1',
                description: 'Занятия (ID=276)',
                createdAt: today,
              ),
              MentorActivityItem(
                id: 5,
                title: 'Проведён урок в группе Flutter #1',
                description: 'Занятия (ID=276)',
                createdAt: today,
              ),
              MentorActivityItem(
                id: 6,
                title: 'Оплата (ID=276) · 500 сомони',
                createdAt: today,
              ),
              MentorActivityItem(
                id: 7,
                title: 'Обновлено расписание группы Dart Base',
                createdAt: yesterday,
              ),
              MentorActivityItem(
                id: 8,
                title: 'Четвёртая строка не должна показаться',
                createdAt: yesterday,
              ),
            ],
          ),
        );

        // Tall window: the whole profile is built, so no row hides below the scroll cache.
        await _pumpProfile(tester, repository: repo, size: _tallScreen);

        // A missing rating is not drawn at all (no "Not specified" tile).
        expect(find.text(_l10n.mentorAverageRating), findsNothing);
        expect(find.text(_l10n.notSpecifiedMasculine), findsNothing);

        final scrollable = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text(_l10n.mentorActivitiesTitle),
          300,
          scrollable: scrollable,
        );

        expect(find.textContaining('ID=276'), findsNothing);
        expect(find.textContaining('недостаточно средств'), findsNothing);
        expect(find.text('LessonCreated'), findsNothing);
        expect(find.text('status=active'), findsNothing);
        expect(find.text('Проведён урок в группе Flutter #1'), findsOneWidget);
        expect(find.text('Оплата · 500 TJS'), findsOneWidget);
        expect(find.text(_l10n.dateToday), findsOneWidget);
        expect(find.text(_l10n.dateYesterday), findsOneWidget);
        expect(
          find.text('Обновлено расписание группы Dart Base'),
          findsOneWidget,
        );
        expect(
          find.text('Четвёртая строка не должна показаться'),
          findsNothing,
        );
      },
    );

    testWidgets(
      'Mentor hides activity card completely when all backend activities are raw IDs/codes',
      (tester) async {
        final repo = _FakeUserRepository(
          onMe: () async => _sampleMentorProfile,
          onMentorDashboard: () async => MentorDashboard(
            stats: const MentorDashboardStats(
              totalStudents: 10,
              activeGroups: 1,
              completedLessons: 5,
              averageRating: 4.5,
            ),
            recentActivities: [
              MentorActivityItem(
                id: 1,
                title: 'ID=276',
                createdAt: parseDate(dushanbeToday()),
              ),
              MentorActivityItem(
                id: 2,
                title: 'LessonCreated',
                createdAt: parseDate(dushanbeToday()),
              ),
            ],
          ),
        );

        await _pumpProfile(tester, repository: repo);

        final scrollable = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text(_l10n.mentorWeeklySchedule),
          300,
          scrollable: scrollable,
        );
        expect(find.text(_l10n.mentorActivitiesTitle), findsNothing);
      },
    );

    testWidgets(
      'Student shows KpiGrid, filled wallet hero card, debt badge only on unpaid, short comment author, guardians formatted phone, full name instead of ID',
      (tester) async {
        await _pumpProfile(tester, size: _tallScreen);

        expect(find.byType(KpiGrid), findsOneWidget);
        expect(
          find.text(_l10n.studentStudyingSinceDate('01.09.2025')),
          findsOneWidget,
        );
        expect(find.textContaining('Учится · учится с'), findsNothing);
        expect(
          find.descendant(
            of: find.byType(ProfileHeader),
            matching: find.textContaining('ID 52'),
          ),
          findsNothing,
        );

        // Wallet is its own filled card (not a plain AppCard) with the balance and the debt.
        expect(find.byType(StudentWalletCard), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(StudentWalletCard),
            matching: find.byType(AppCard),
          ),
          findsNothing,
        );
        expect(find.text(_l10n.studentWalletAndPayments), findsOneWidget);
        expect(find.textContaining('1\u00A0200 TJS'), findsOneWidget);
        // "To pay" lives only in the wallet card, not duplicated in the KPI grid.
        expect(find.text(_l10n.studentToPay), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(StudentWalletCard),
            matching: find.text(_l10n.studentToPay),
          ),
          findsOneWidget,
        );

        final scrollable = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text(_l10n.mentorMyGroups),
          300,
          scrollable: scrollable,
        );
        expect(find.text(_l10n.studentPaid), findsNothing);
        expect(find.text(_l10n.studentUnpaid), findsOneWidget);

        // Past groups expand on tap.
        await tester.tap(find.text(_l10n.studentPastGroups(1)));
        await tester.pumpAndSettle();
        expect(find.text('Dart Base #3'), findsOneWidget);

        // Comments use short author name "Шарипов Р." and sanitized currency.
        await tester.scrollUntilVisible(
          find.text(_l10n.studentMentorCommentsTitle),
          300,
          scrollable: scrollable,
        );
        expect(find.textContaining('Шарипов Р.'), findsOneWidget);
        expect(find.textContaining('100 TJS'), findsOneWidget);

        // Profile & guardians: no technical ID, no login code, no repeated full name; formatted
        // guardian phone and GenderBadge.
        await tester.scrollUntilVisible(
          find.text(_l10n.studentProfileAndGuardiansTitle),
          300,
          scrollable: scrollable,
        );
        expect(find.textContaining('ID 52'), findsNothing);
        expect(find.text(_l10n.fieldFullName), findsNothing);
        expect(find.text(_l10n.authUsername), findsNothing);
        expect(find.text('alisher_52'), findsNothing);
        expect(find.text(_l10n.studentRegistered), findsNothing);
        expect(find.text('Бобоев Алишер'), findsOneWidget);
        expect(find.text('+992 93 111 22 33'), findsOneWidget);
        expect(find.byType(GenderBadge), findsOneWidget);

        // Tapping Email row in details opens ChangeEmailSheet.
        await tester.ensureVisible(find.text('alisher@nizom.tj'));
        await tester.tap(find.text('alisher@nizom.tj'));
        await tester.pumpAndSettle();
        expect(find.text(_l10n.changeEmailNew), findsOneWidget);
      },
    );

    testWidgets(
      'Student skips empty KPI tiles and renders muted gender-agreed placeholders for wallet and details',
      (tester) async {
        final repo = _FakeUserRepository(
          onMe: () async => const UserProfile(
            id: 52,
            fullName: 'Бобоев Алишер',
            phoneNumber: '931234567',
            role: Role.student,
            centerName: 'Nizom Academy',
          ),
          onStudentSummary: () async => const StudentStudySummary(
            attendanceRatePercent: 0,
            presentCount: 0,
            lateCount: 0,
            absentCount: 0,
            averageGrade: null,
            scoredLessonsCount: 0,
            activeGroupsCount: 1,
          ),
          onStudentWallet: () async => null,
          onStudentDetail: () async => const StudentProfileDetail(
            id: 52,
            fullName: 'Бобоев Алишер',
            phone: '931234567',
            guardians: [],
          ),
        );

        await _pumpProfile(tester, repository: repo);

        // KPI tiles without a value (no lessons yet, no grade) are not drawn.
        final kpiGrid = find.byType(KpiGrid);
        expect(
          find.descendant(
            of: kpiGrid,
            matching: find.text(_l10n.studentActiveGroups),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: kpiGrid,
            matching: find.text(_l10n.studentAttendance),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: kpiGrid,
            matching: find.text(_l10n.studentAverageGrade),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: kpiGrid,
            matching: find.textContaining(_l10n.notSpecifiedMasculine),
          ),
          findsNothing,
        );

        // Wallet missing balance uses muted masculine placeholder inside the wallet card.
        expect(find.textContaining(_l10n.studentWalletBalance), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(StudentWalletCard),
            matching: find.text(_l10n.notSpecifiedMasculine),
          ),
          findsOneWidget,
        );

        // Details section uses gender-agreed placeholders across missing fields.
        final scrollable = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text(_l10n.studentNoGuardians),
          300,
          scrollable: scrollable,
        );
        final detailsCard = find.ancestor(
          of: find.text(_l10n.studentProfileAndGuardiansTitle),
          matching: find.byType(AppCard),
        );
        // Masculine: email, gender, address = 3 Text widgets.
        expect(
          find.descendant(
            of: detailsCard,
            matching: find.text(_l10n.notSpecifiedMasculine),
          ),
          findsNWidgets(3),
        );
        // Feminine: birthday = 1 Text widget.
        expect(
          find.descendant(
            of: detailsCard,
            matching: find.text(_l10n.notSpecifiedFeminine),
          ),
          findsOneWidget,
        );
        // No neuter placeholders are left in the details card.
        expect(
          find.descendant(
            of: detailsCard,
            matching: find.text(_l10n.notSpecified),
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'Student surfaces payment error via BlockErrorCard and omits To Pay on 403',
      (tester) async {
        // Real error on payment summary shows BlockErrorCard in the wallet block only (not masked as
        // "Не указано"); the KPI block does not depend on payments.
        final errorRepo = _FakeUserRepository(
          onStudentPayment: () async =>
              throw const ApiException(kind: ApiErrorKind.noConnection),
        );
        await _pumpProfile(tester, repository: errorRepo);

        expect(find.byType(BlockErrorCard), findsOneWidget);
        expect(find.text(_l10n.studentToPay), findsNothing);

        // 403 on payment summary omits only the "To pay" tile and keeps remaining 3 KPIs.
        final forbiddenRepo = _FakeUserRepository(
          onStudentPayment: () async => throw const ApiException(
            kind: ApiErrorKind.forbidden,
            statusCode: 403,
          ),
        );
        await _pumpProfile(tester, repository: forbiddenRepo);

        final kpiGrid = find.byType(KpiGrid);
        expect(kpiGrid, findsOneWidget);
        expect(
          find.descendant(of: kpiGrid, matching: find.text(_l10n.studentToPay)),
          findsNothing,
        );
        expect(
          find.descendant(
            of: kpiGrid,
            matching: find.text(_l10n.studentActiveGroups),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: kpiGrid,
            matching: find.text(_l10n.studentAttendance),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: kpiGrid,
            matching: find.text(_l10n.studentAverageGrade),
          ),
          findsOneWidget,
        );
        expect(find.byType(BlockErrorCard), findsNothing);
      },
    );
  });
}
