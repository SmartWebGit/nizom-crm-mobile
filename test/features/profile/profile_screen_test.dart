import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/auth/auth_tokens.dart';
import 'package:nizom_crm_mobile/core/auth/token_storage.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/enums/sound_level.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/provider_retry.dart';
import 'package:nizom_crm_mobile/features/centers/data/centers_repository.dart';
import 'package:nizom_crm_mobile/features/centers/domain/center_option.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/screens/mentor_salary_screen.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/screens/mentor_schedule_screen.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/screens/profile_screen.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/screens/student_cabinet_screen.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_hero_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_hero_skeleton.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_mentor_stats.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_row.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_wallet_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/subscription_readonly_banner.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/update_profile_picture_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/gender_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/kpi_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_flag.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/app_fonts.dart';
import '../../support/fake_token_storage.dart';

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

const _sampleUserRoleProfile = UserProfile(
  id: 19,
  fullName: 'Зокирова Мадина',
  phoneNumber: '+992912223344',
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
  createdAt: DateTime(2025, 9),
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
  studyingSince: DateTime(2025, 9),
);

final _samplePaymentSummary = StudentPaymentSummary(
  dueDate: DateTime(2026, 11, 25),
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
    ),
  ],
);

const _sampleWalletAccount = StudentWalletAccount(
  accountCode: 'ACC-0052',
  balance: 1200,
);

final _sampleStudentGroups = [
  const StudentGroupOverviewItem(
    groupId: 10,
    groupName: 'Flutter Mobile #1',
    courseName: 'Flutter',
    paymentStatus: PaymentStatus.paid,
    averageScore: 91,
    attendanceRatePercent: 95,
  ),
  const StudentGroupOverviewItem(
    groupId: 11,
    groupName: 'Backend .NET #2',
    courseName: 'C#',
    paymentStatus: PaymentStatus.pending,
    averageScore: 84,
    attendanceRatePercent: 80,
  ),
  StudentGroupOverviewItem(
    groupId: 8,
    groupName: 'Dart Base #3',
    courseName: 'Dart',
    isActiveMembership: false,
    leaveDate: DateTime(2026, 6, 30),
    paymentStatus: PaymentStatus.paid,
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
      lessonDate: DateTime(2099),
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
    status: PayrollStatus.paid,
    paidDate: DateTime(2026, 10, 31),
    centerName: 'Nizom Academy',
  ),
  const MentorSalaryItem(
    payrollRecordId: 502,
    month: 9,
    year: 2026,
    amount: 3200,
    status: PayrollStatus.approved,
    centerName: 'Nizom Academy',
  ),
  const MentorSalaryItem(
    payrollRecordId: 503,
    month: 8,
    year: 2026,
    amount: 3100,
    status: PayrollStatus.paid,
    centerName: 'Nizom Academy',
  ),
  const MentorSalaryItem(
    payrollRecordId: 504,
    month: 7,
    year: 2026,
    amount: 2900,
    status: PayrollStatus.paid,
    centerName: 'Nizom Academy',
  ),
];

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._session);

  final AuthSession? _session;
  int logouts = 0;
  int forgets = 0;

  @override
  Future<AuthSession?> build() async => _session;

  @override
  Future<void> logout() async {
    logouts++;
  }

  @override
  Future<void> forgetSession() async {
    forgets++;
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
  final Future<List<MentorSalaryItem>> Function() _onPayroll;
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
  Future<AuthTokens> changePassword({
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
    return tokenPair('after-password');
  }

  int logoutAllCalls = 0;

  @override
  Future<void> logoutAll() async => logoutAllCalls++;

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
  final tokens = FakeTokenStorage(tokenPair('before'));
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
            path: 'cabinet',
            builder: (_, _) => const StudentCabinetScreen(),
          ),
          GoRoute(
            path: 'schedule',
            // A Monday, in the middle of the sample lesson.
            builder: (_, _) =>
                MentorScheduleScreen(now: DateTime(2026, 11, 23, 14, 30)),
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
            path: 'students',
            builder: (_, _) => const Scaffold(body: Text('My students')),
          ),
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
      retry: noProviderRetry,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authControllerProvider.overrideWith(() => auth),
        tokenStorageProvider.overrideWithValue(tokens),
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
                child: AppToastHost(child: child!),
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
Finder _headerName(String name) => find.descendant(
  of: find.byType(ProfileHeroCard),
  matching: find.text(name),
);

/// A row of the profile list, brought into view and tapped.
Future<void> _tapRow(
  WidgetTester tester,
  String title, {
  bool settle = true,
}) async {
  await tester.ensureVisible(find.text(title));
  await tester.pumpAndSettle();
  await tester.tap(find.text(title));
  if (settle) await tester.pumpAndSettle();
}

/// The "×" of the sheet on screen.
Future<void> _closeSheet(WidgetTester tester) async {
  await tester.tap(find.byIcon(LucideIcons.x));
  await tester.pumpAndSettle();
}

Future<void> _openCabinet(WidgetTester tester) =>
    _tapRow(tester, _l10n.profileCabinet);

Future<void> _logout(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text(_l10n.logout),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await _tapRow(tester, _l10n.logout);
  expect(find.text(_l10n.logoutConfirm), findsOneWidget);
  expect(find.text(_l10n.profileLogoutHint), findsOneWidget);
  await tester.tap(find.widgetWithText(AppButton, _l10n.logout).last);
  await tester.pumpAndSettle();
}

void main() {
  // The test font is much wider and says nothing about what fits.
  setUpAll(loadAppFonts);
  // The Sounds setting writes AppSounds.level, a static: leave it as other tests expect.
  tearDown(() {
    AppSounds.level = SoundLevel.off;
    AppSounds.debugPlayed = null;
  });

  group('layout, header and themes', () {
    testWidgets(
      'one screen: the card, the rows in groups and Sign out; no phone in the card',
      (tester) async {
        await _pumpProfile(tester);

        expect(find.text(_l10n.navProfile), findsOneWidget);
        expect(_headerName('Бобоев Алишер'), findsOneWidget);
        expect(find.text(_l10n.roleStudent), findsOneWidget);
        expect(find.text('Nizom Academy'), findsOneWidget);
        expect(find.text('+992 93 123 45 67'), findsNothing);

        expect(find.text(_l10n.profileSectionWork), findsNothing);
        expect(find.text(_l10n.profileSectionAccount), findsOneWidget);
        expect(find.text(_l10n.profileSectionApp), findsOneWidget);
        // The rows say what is set now.
        expect(find.text('alisher@nizom.tj'), findsOneWidget);
        expect(find.text('Русский'), findsOneWidget);
        expect(find.text(_l10n.themeSystem), findsOneWidget);
        expect(find.byType(ProfileRow), findsNWidgets(7));
        expect(find.byType(LanguageFlag), findsNothing);
        expect(find.text(_l10n.logout), findsOneWidget);
        expect(find.textContaining('1.0.0'), findsOneWidget);
        // A student's figures and wallet are behind the cabinet button.
        expect(find.byType(KpiGrid), findsNothing);
        expect(find.byType(StudentWalletCard), findsNothing);
        expect(find.byType(ProfileMentorStats), findsNothing);

        // The avatar is the photo button.
        await tester.tap(find.byTooltip(_l10n.profileChangePhoto));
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
            expect(tester.takeException(), isNull);
            await tester.pumpWidget(const SizedBox());
          }
        }
      },
    );

    testWidgets('handles very long user name and group name without overflow', (
      tester,
    ) async {
      final longNameRepo = _FakeUserRepository(
        onMe: () async => const UserProfile(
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
            paymentStatus: PaymentStatus.pending,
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
      await tester.ensureVisible(find.byIcon(LucideIcons.graduationCap));
      await tester.tap(find.byIcon(LucideIcons.graduationCap));
      await tester.pumpAndSettle();
      expect(find.byType(StudentCabinetScreen), findsOneWidget);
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
        expect(find.byType(ProfileHeroSkeleton), findsOneWidget);

        completer.complete(_sampleStudentUser);
        await tester.pumpAndSettle();

        expect(find.byType(ProfileHeroSkeleton), findsNothing);
        expect(_headerName('Бобоев Алишер'), findsOneWidget);
      },
    );

    testWidgets('a failed /User/me leaves the rest usable and retries', (
      tester,
    ) async {
      final repo = _FakeUserRepository(
        onMe: () async =>
            throw const ApiException(kind: ApiErrorKind.noConnection),
      );
      await _pumpProfile(tester, repository: repo);

      expect(find.byType(BlockErrorCard), findsOneWidget);
      expect(find.text(_l10n.errorNoConnection), findsOneWidget);
      // Language, theme and Sign out do not depend on the card.
      expect(find.text(_l10n.profileChangePassword), findsOneWidget);
      expect(find.text(_l10n.logout), findsOneWidget);

      repo._onMe = () async => _sampleStudentUser;
      await tester.tap(find.text(_l10n.retry));
      await tester.pumpAndSettle();

      expect(_headerName('Бобоев Алишер'), findsOneWidget);
      expect(repo.meCalls, 2);
    });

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
        await _openCabinet(tester);

        expect(find.text(_l10n.studentWalletAndPayments), findsNothing);
        expect(find.text(_l10n.blockLoadError), findsNothing);
        expect(find.text(_l10n.studentMentorCommentsTitle), findsNothing);
        expect(find.text(_l10n.studentNoActiveGroups), findsOneWidget);
      },
    );

    testWidgets('read-only subscription locks the mutations and says why', (
      tester,
    ) async {
      await _pumpProfile(tester, isReadOnly: true);

      expect(find.byType(SubscriptionReadOnlyBanner), findsOneWidget);
      expect(find.text(_l10n.subscriptionReadOnlyBanner), findsOneWidget);
      // No camera on the photo; the e-mail row has a lock and explains it in a toast.
      expect(find.byTooltip(_l10n.profileChangePhoto), findsNothing);
      await _tapRow(tester, _l10n.fieldEmail, settle: false);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(_l10n.subscriptionReadOnlyBanner), findsNWidgets(2));
      expect(find.byType(TextFormField), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // The password changes only the person's own sign-in: the backend allows it (auth.md).
      await _tapRow(tester, _l10n.profileChangePassword);
      expect(find.text(_l10n.changePasswordSubtitle), findsOneWidget);
      await _closeSheet(tester);

      await _tapRow(tester, _l10n.language);
      expect(find.byType(LanguageFlag), findsNWidgets(3));
    });
  });

  group('language, theme, email, password, logout', () {
    testWidgets('Sounds: all by default, the sheet saves "important only"', (
      tester,
    ) async {
      final (auth: _, repo: _, :container) = await _pumpProfile(tester);
      final row = find.widgetWithText(ProfileRow, _l10n.sounds);
      expect(
        find.descendant(of: row, matching: find.text(_l10n.soundsAll)),
        findsOneWidget,
      );

      final played = AppSounds.debugPlayed = [];
      await _tapRow(tester, _l10n.sounds);
      expect(find.text(_l10n.soundsSubtitle), findsOneWidget);
      expect(find.text(_l10n.soundsImportantHint), findsOneWidget);
      await tester.tap(find.text(_l10n.soundsImportant));
      await tester.pumpAndSettle();

      expect(container.read(soundsLevelProvider), SoundLevel.important);
      // A choice is not a dismissal: the sheet opens with a sound and closes silently.
      expect(played, ['open']);
      expect(
        find.descendant(of: row, matching: find.text(_l10n.soundsImportant)),
        findsOneWidget,
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('sounds_level'), 'important');
    });

    testWidgets('sign out on all devices asks first, then ends the session', (
      tester,
    ) async {
      final (:auth, :repo, container: _) = await _pumpProfile(tester);

      await _tapRow(tester, _l10n.logoutAll);
      expect(find.text(_l10n.logoutAllConfirmTitle), findsOneWidget);
      expect(find.text(_l10n.logoutAllConfirmMessage), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, _l10n.logoutAllConfirm));
      await tester.pumpAndSettle();

      expect(repo.logoutAllCalls, 1);
      expect(auth.forgets, 1);
      expect(auth.logouts, 0);
    });

    testWidgets(
      'switches language and theme, validates email and password, and logs out',
      (tester) async {
        final (:auth, :repo, :container) = await _pumpProfile(tester);

        await _tapRow(tester, _l10n.language);
        expect(find.text(_l10n.languageSubtitle), findsOneWidget);
        await tester.tap(find.text('Тоҷикӣ'));
        await tester.pumpAndSettle();
        expect(container.read(localeProvider).languageCode, 'tg');
        expect(find.byType(LanguageFlag), findsNothing);

        await _tapRow(tester, 'Тоҷикӣ');
        await tester.tap(find.text('Русский'));
        await tester.pumpAndSettle();
        expect(container.read(localeProvider).languageCode, 'ru');

        await _tapRow(tester, _l10n.theme);
        expect(find.text(_l10n.themeSubtitle), findsOneWidget);
        expect(find.text(_l10n.themeSystemHint), findsOneWidget);
        await tester.tap(find.text(_l10n.themeDark));
        await tester.pumpAndSettle();
        expect(container.read(themeModeProvider), ThemeMode.dark);
        // The row shows the new choice.
        expect(find.text(_l10n.themeDark), findsOneWidget);

        // Support sheet opens.
        await _tapRow(tester, _l10n.profileSupport);
        expect(find.text(_l10n.authNeedHelp), findsOneWidget);
        await _closeSheet(tester);

        // Change email validation + submission.
        await _tapRow(tester, _l10n.fieldEmail);
        expect(find.text(_l10n.changeEmailSubtitle), findsOneWidget);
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
        await _tapRow(tester, _l10n.profileChangePassword);
        expect(find.text(_l10n.changePasswordSubtitle), findsOneWidget);
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'old-pass');
        await tester.enterText(fields.at(1), 'new-password-8');
        await tester.enterText(fields.at(2), 'new-password-8');
        await tester.pump();
        await tester.tap(find.text(_l10n.forgotSave));
        await tester.pumpAndSettle();
        expect(repo.changePasswordCalls, 1);
        expect(find.text(_l10n.changePasswordSuccess), findsOneWidget);
        // The old refresh token is revoked: the pair from the answer is kept.
        await expectLater(
          container.read(tokenStorageProvider).read(),
          completion(
            isA<AuthTokens>().having(
              (t) => t.refreshToken,
              'refreshToken',
              'refresh-after-password',
            ),
          ),
        );

        // Logout asks confirmation.
        await _logout(tester);
        expect(auth.logouts, 1);
      },
    );

    testWidgets(
      'changeEmail shows its own text, changePassword the server reason',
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

        await _tapRow(tester, _l10n.fieldEmail);
        await tester.enterText(find.byType(TextFormField), 'taken@nizom.tj');
        await tester.pump();
        await tester.tap(find.text(_l10n.forgotSave));
        await tester.pumpAndSettle();
        expect(find.text(_l10n.changeEmailError), findsOneWidget);
        expect(find.text('RAW SERVER EMAIL ERROR'), findsNothing);

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        await _tapRow(tester, _l10n.profileChangePassword);
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'wrong-old');
        await tester.enterText(fields.at(1), 'new-password-8');
        await tester.enterText(fields.at(2), 'new-password-8');
        await tester.pump();
        await tester.tap(find.text(_l10n.forgotSave));
        await tester.pumpAndSettle();
        // A refused new or old password: the server's reason, in the app language since
        // 2026-12-06, says more than the form's own words.
        expect(find.text('RAW SERVER PASSWORD ERROR'), findsOneWidget);
        expect(find.text(_l10n.changePasswordError), findsNothing);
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

        await _tapRow(tester, _l10n.fieldEmail);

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

        await _tapRow(tester, _l10n.profileChangePassword);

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

        expect(find.text(_l10n.profileSectionWork), findsOneWidget);
        await _tapRow(tester, _l10n.fieldCenter);
        await tester.tap(find.text('Nizom Khujand'));
        await tester.pumpAndSettle();

        expect(container.read(selectedCenterIdProvider), 2);
        // In the card and in the row.
        expect(find.text('Nizom Khujand'), findsNWidgets(2));

        await _logout(tester);

        expect(auth.logouts, 1);
        expect(container.read(selectedCenterIdProvider), isNull);
      },
    );

    testWidgets(
      'Admin and User open Personal details in a sheet, with gender-agreed muted placeholders',
      (tester) async {
        await _pumpProfile(
          tester,
          repository: _FakeUserRepository(
            onMe: () async => _sampleAdminProfile,
          ),
        );

        await _tapRow(tester, _l10n.profilePersonalInfoTitle);
        // The name is in the card only, the phone in the sheet only.
        expect(find.text('Каримов Фарход'), findsOneWidget);
        expect(find.text('+992 90 555 11 22'), findsOneWidget);
        expect(find.byType(GenderBadge), findsOneWidget);
        expect(find.text(_l10n.genderMale), findsOneWidget);
        // Active status badge hidden when active (only exceptions show badges).
        expect(find.text(_l10n.groupStatusActive), findsNothing);

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        // User role without gender hides Gender row and uses gender-agreed placeholders:
        // birthday -> "Не указана"; email & address -> "Не указан".
        await _pumpProfile(
          tester,
          repository: _FakeUserRepository(
            onMe: () async => _sampleUserRoleProfile,
          ),
        );
        await _tapRow(tester, _l10n.profilePersonalInfoTitle);
        expect(find.text(_l10n.fieldGender), findsNothing);
        expect(find.byType(GenderBadge), findsNothing);
        expect(find.text(_l10n.notSpecifiedFeminine), findsOneWidget);
        // Email and address in the sheet, email in the row behind it.
        expect(find.text(_l10n.notSpecifiedMasculine), findsNWidgets(3));
        expect(find.text(_l10n.notSpecified), findsNothing);
      },
    );

    testWidgets(
      'Mentor: three numbers, no blocks of other tabs, the details and the week',
      (tester) async {
        await _pumpProfile(
          tester,
          repository: _FakeUserRepository(
            onMe: () async => _sampleMentorProfile,
          ),
        );

        // Active groups, students, lessons passed; no rating.
        for (final number in ['3', '42', '18']) {
          expect(find.text(number), findsOneWidget);
        }
        expect(find.text(_l10n.profileStatLessons(18)), findsOneWidget);
        expect(find.textContaining('4.9'), findsNothing);
        expect(find.byType(KpiGrid), findsNothing);
        expect(find.textContaining('Октябрь 2026'), findsNothing);
        expect(find.text(_l10n.mentorMyGroups), findsNothing);
        expect(find.text(_l10n.profileCabinet), findsNothing);

        await _tapRow(tester, _l10n.profilePersonalInfoTitle);
        expect(find.byType(GenderBadge), findsOneWidget);
        expect(find.text(_l10n.genderFemale), findsOneWidget);
        await _closeSheet(tester);

        await _tapRow(tester, _l10n.mentorWeeklySchedule);
        expect(find.byType(MentorScheduleScreen), findsOneWidget);
        expect(find.text(_l10n.scheduleWeekCount(1)), findsOneWidget);
        expect(find.text('${_l10n.dateToday} · 23 нояб'), findsOneWidget);
        expect(
          find.text('${_l10n.scheduleUntil('16:00')} · Кабинет 204'),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(StatusBadge, _l10n.todayBadgeNow),
          findsOneWidget,
        );
      },
    );

    testWidgets('Mentor: the numbers lead on', (tester) async {
      await _pumpProfile(
        tester,
        repository: _FakeUserRepository(onMe: () async => _sampleMentorProfile),
      );

      await tester.tap(find.text(_l10n.profileStatLessons(18)));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.profileStatLessonsHint), findsOneWidget);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();
      expect(find.text(_l10n.profileStatLessonsHint), findsNothing);

      await tester.tap(find.text(_l10n.profileStatStudents(42)));
      await tester.pumpAndSettle();
      expect(find.text('My students'), findsOneWidget);
    });

    testWidgets('Mentor: active groups open the groups tab', (tester) async {
      await _pumpProfile(
        tester,
        repository: _FakeUserRepository(onMe: () async => _sampleMentorProfile),
      );
      await tester.tap(find.text(_l10n.profileStatGroups(3)));
      await tester.pumpAndSettle();
      expect(find.text('Groups tab'), findsOneWidget);
    });

    testWidgets('Mentor: numbers that fail to load are not drawn', (
      tester,
    ) async {
      await _pumpProfile(
        tester,
        repository: _FakeUserRepository(
          onMe: () async => _sampleMentorProfile,
          onMentorDashboard: () async =>
              throw const ApiException(kind: ApiErrorKind.noConnection),
        ),
      );

      expect(find.byType(BlockErrorCard), findsNothing);
      expect(find.text(_l10n.profileStatLessons(18)), findsNothing);

      // The week says what happened and offers to retry.
      await _tapRow(tester, _l10n.mentorWeeklySchedule);
      expect(find.text(_l10n.errorNoConnection), findsOneWidget);
      expect(find.text(_l10n.retry), findsOneWidget);
    });

    testWidgets('a week without lessons, and a free day in a busy week', (
      tester,
    ) async {
      Future<void> openWeek(List<MentorScheduleItem> schedule) async {
        await _pumpProfile(
          tester,
          repository: _FakeUserRepository(
            onMe: () async => _sampleMentorProfile,
            onMentorDashboard: () async => MentorDashboard(
              stats: _sampleMentorDashboard.stats,
              weeklySchedule: schedule,
            ),
          ),
        );
        await _tapRow(tester, _l10n.mentorWeeklySchedule);
      }

      await openWeek(const []);
      expect(find.text(_l10n.mentorNoSchedule), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await openWeek(const [
        MentorScheduleItem(
          dayOfWeek: 0,
          startTime: '10:00',
          endTime: '11:00',
          groupId: 10,
          groupName: 'Sunday group',
        ),
      ]);
      expect(find.text(_l10n.todayNoLessons), findsOneWidget);
      expect(find.text('${_l10n.daySunday} · 29 нояб'), findsOneWidget);

      await tester.tap(find.text('Sunday group'));
      await tester.pumpAndSettle();
      expect(find.text('Group 10'), findsOneWidget);
    });

    testWidgets(
      'Student shows KpiGrid, filled wallet hero card, debt badge only on unpaid, short comment author, guardians formatted phone, full name instead of ID',
      (tester) async {
        await _pumpProfile(tester, size: _tallScreen);

        expect(
          find.text(_l10n.studentStudyingSinceDate('01.09.2025')),
          findsOneWidget,
        );
        expect(find.textContaining('Учится · учится с'), findsNothing);
        expect(
          find.descendant(
            of: find.byType(ProfileHeroCard),
            matching: find.textContaining('ID 52'),
          ),
          findsNothing,
        );

        await _openCabinet(tester);
        expect(find.byType(KpiGrid), findsOneWidget);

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
        expect(find.text('Бобоев Алишер'), findsNothing);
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
          onStudentSummary: () async =>
              const StudentStudySummary(activeGroupsCount: 1),
          onStudentWallet: () async => null,
          onStudentDetail: () async => const StudentProfileDetail(
            id: 52,
            fullName: 'Бобоев Алишер',
            phone: '931234567',
          ),
        );

        await _pumpProfile(tester, repository: repo);
        await _openCabinet(tester);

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
        await _openCabinet(tester);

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
        await _openCabinet(tester);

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
