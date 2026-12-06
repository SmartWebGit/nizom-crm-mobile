import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/update_profile_picture_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

// Valid 1x1 PNG bytes.
final _validPngBytes = Uint8List.fromList(<int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

class _FakeImagePicker extends ImagePicker {
  _FakeImagePicker({this.fileToReturn});

  XFile? fileToReturn;
  ImageSource? lastSource;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    lastSource = source;
    return fileToReturn;
  }
}

class _FakeSubscriptionController extends SubscriptionController {
  _FakeSubscriptionController(this._isReadOnly);

  final bool _isReadOnly;

  @override
  SubscriptionState build() => SubscriptionState(isReadOnly: _isReadOnly);
}

class _TestUserRepository extends UserRepository {
  _TestUserRepository({this.updateError}) : super(Dio());

  final Object? updateError;
  int updateCalls = 0;
  String? lastFileName;
  Uint8List? lastBytes;

  @override
  Future<UserProfile> me() async => const UserProfile(
    id: 1,
    fullName: 'Тестовый Пользователь',
    role: Role.admin,
  );

  @override
  Future<void> updateProfilePicture({
    required Uint8List bytes,
    required String fileName,
  }) async {
    updateCalls++;
    lastBytes = bytes;
    lastFileName = fileName;
    final err = updateError;
    if (err != null) throw err;
  }
}

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(AppLocales.ru);
  });

  Widget createSubject({
    required _TestUserRepository repository,
    required _FakeImagePicker picker,
    bool isReadOnly = false,
  }) {
    return ProviderScope(
      overrides: [
        userRepositoryProvider.overrideWithValue(repository),
        subscriptionProvider.overrideWith(
          () => _FakeSubscriptionController(isReadOnly),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocales.delegates,
        supportedLocales: AppLocales.supported,
        locale: AppLocales.ru,
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => UpdateProfilePictureSheet.show(
                  context,
                  picker: picker,
                  userName: 'Тестовый Пользователь',
                ),
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows source options and allows selecting camera', (
    tester,
  ) async {
    final repo = _TestUserRepository();
    final picker = _FakeImagePicker();

    await tester.pumpWidget(createSubject(repository: repo, picker: picker));

    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();

    expect(find.text(l10n.profileChangePhoto), findsOneWidget);
    expect(find.text(l10n.photoSourceCamera), findsOneWidget);
    expect(find.text(l10n.photoSourceGallery), findsOneWidget);
    expect(find.text(l10n.photoSheetSubtitle), findsOneWidget);
    // The person sees the photo being changed.
    expect(find.byType(UserAvatar), findsOneWidget);

    await tester.tap(find.text(l10n.photoSourceCamera));
    await tester.pumpAndSettle();

    expect(picker.lastSource, ImageSource.camera);
  });

  testWidgets(
    'picks image from gallery, shows preview and uploads successfully',
    (tester) async {
      final repo = _TestUserRepository();
      final picker = _FakeImagePicker(
        fileToReturn: XFile.fromData(
          _validPngBytes,
          name: 'my_avatar.jpg',
          path: 'my_avatar.jpg',
        ),
      );

      await tester.pumpWidget(createSubject(repository: repo, picker: picker));

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      // Tap gallery option.
      await tester.tap(find.text(l10n.photoSourceGallery));
      await tester.pumpAndSettle();

      expect(picker.lastSource, ImageSource.gallery);
      // The picked photo stands in the place of the old one.
      expect(find.text(l10n.photoPreviewSubtitle), findsOneWidget);
      expect(find.byType(UserAvatar), findsNothing);
      expect(find.byType(Image), findsOneWidget);
      expect(find.widgetWithText(AppButton, l10n.photoUpload), findsOneWidget);

      // Another one: back to the choice, and picked again.
      await tester.tap(find.widgetWithText(AppButton, l10n.photoPickAnother));
      await tester.pumpAndSettle();
      expect(find.byType(UserAvatar), findsOneWidget);
      await tester.tap(find.text(l10n.photoSourceGallery));
      await tester.pumpAndSettle();

      // Tap upload.
      await tester.tap(find.widgetWithText(AppButton, l10n.photoUpload));
      await tester.pumpAndSettle();

      expect(repo.updateCalls, 1);
      expect(repo.lastFileName, 'my_avatar.jpg');
      expect(repo.lastBytes, isNotEmpty);
      // Modal should be closed upon successful upload.
      expect(find.byType(UpdateProfilePictureSheet), findsNothing);
    },
  );

  testWidgets('rejects file exceeding 5MB size limit', (tester) async {
    final repo = _TestUserRepository();
    // 5MB + 10 bytes
    final oversizedBytes = Uint8List(5 * 1024 * 1024 + 10);
    final picker = _FakeImagePicker(
      fileToReturn: XFile.fromData(
        oversizedBytes,
        name: 'huge.jpg',
        path: 'huge.jpg',
      ),
    );

    await tester.pumpWidget(createSubject(repository: repo, picker: picker));

    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.photoSourceGallery));
    await tester.pumpAndSettle();

    expect(find.text(l10n.photoFileSizeExceeded), findsOneWidget);
    expect(repo.updateCalls, 0);
  });

  testWidgets('displays localized error on API failure', (tester) async {
    final repo = _TestUserRepository(
      updateError: const ApiException(kind: ApiErrorKind.server),
    );
    final picker = _FakeImagePicker(
      fileToReturn: XFile.fromData(
        _validPngBytes,
        name: 'avatar.png',
        path: 'avatar.png',
      ),
    );

    await tester.pumpWidget(createSubject(repository: repo, picker: picker));

    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.photoSourceCamera));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(AppButton, l10n.photoUpload));
    await tester.pumpAndSettle();

    expect(repo.updateCalls, 1);
    expect(find.text(l10n.errorServer), findsOneWidget);
    // Sheet remains open so user can retry or cancel.
    expect(find.byType(UpdateProfilePictureSheet), findsOneWidget);
  });

  testWidgets('disables upload when subscription is read-only', (tester) async {
    final repo = _TestUserRepository();
    final fakeBytes = Uint8List.fromList([1, 2, 3]);
    final picker = _FakeImagePicker(
      fileToReturn: XFile.fromData(fakeBytes, name: 'avatar.png'),
    );

    await tester.pumpWidget(
      createSubject(repository: repo, picker: picker, isReadOnly: true),
    );

    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();

    // The sources are locked and say why instead of opening.
    await tester.tap(find.text(l10n.photoSourceCamera));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(l10n.subscriptionReadOnlyBanner), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(picker.lastSource, isNull);
    expect(repo.updateCalls, 0);
  });
}
