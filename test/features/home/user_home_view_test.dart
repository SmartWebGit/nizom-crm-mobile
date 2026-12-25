import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/user_home_view.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/unread_notifications.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';

import '../../support/test_app.dart';

void main() {
  const user = AuthUser(id: '42', fullName: 'Саидов Акмал', role: Role.user);

  testWidgets(
    'UserHomeView uses total unread count (even after seen) and shows quick links',
    (tester) async {
      await pumpApp(
        tester,
        const UserHomeView(user: user),
        overrides: [
          unreadNotificationsCountProvider.overrideWith(
            (ref) async => const UnreadNotifications(total: 3, unseen: 0),
          ),
        ],
      );

      expect(find.text('Саидов Акмал'), findsOneWidget);
      expect(find.text('Доступ пока не настроен'), findsOneWidget);
      expect(find.text('Мои задачи'), findsOneWidget);
      expect(find.text('Уведомления'), findsOneWidget);
      expect(find.text('Непрочитанных: 3'), findsOneWidget);
      expect(find.text('Профиль'), findsOneWidget);
    },
  );

  testWidgets('UserHomeView shows no-new-messages text when total is 0', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const UserHomeView(user: user),
      overrides: [
        unreadNotificationsCountProvider.overrideWith(
          (ref) async => UnreadNotifications.none,
        ),
      ],
    );

    expect(find.text('Новых сообщений нет'), findsOneWidget);
  });
}
