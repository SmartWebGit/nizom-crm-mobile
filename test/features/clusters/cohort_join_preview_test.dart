import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_add_students_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

/// Adding to a cluster group shows what joining today charges and sends the choice.
void main() {
  testWidgets('one picked student: both sums, the chosen one is sent', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter((request) async {
      if (request.path.endsWith('join-preview')) {
        return jsonBody({
          'data': {
            'periodStart': '2026-12-10',
            'periodEnd': '2027-01-01',
            'amount': 346,
            'choiceRequired': false,
            'periodStatus': 'New',
            'fullOption': {'amount': 500},
            'lessonsOption': {'amount': 346},
          },
        });
      }
      if (request.method == 'POST') {
        return jsonBody({
          'data': {'added': 1, 'insufficientBalance': 0},
        });
      }
      if (request.path.contains('/Student')) {
        return jsonBody({
          'pageNumber': 1,
          'pageSize': 20,
          'totalPages': 1,
          'totalRecords': 1,
          'data': [
            {'id': 501, 'fullName': 'Фотима Каримова', 'groups': <Object>[]},
          ],
        });
      }
      return jsonBody({'data': <Object>[]});
    });
    await tester.binding.setSurfaceSize(const Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => CohortAddStudentsSheet.show(
            context,
            ClusterGroup.fromJson({'id': 7, 'name': 'Kids 1'}),
          ),
          child: const Text('open'),
        ),
      ),
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        isReadOnlyProvider.overrideWithValue(false),
        centerIdFilterProvider.overrideWithValue(null),
      ],
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Фотима Каримова'));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining(_l10n.groupFirstPeriodFull));
    await tester.pumpAndSettle();
    final submit = find.widgetWithText(
      AppButton,
      _l10n.groupAddStudentsSubmit(1),
    );
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    final preview = adapter.requests.firstWhere(
      (request) => request.path.endsWith('join-preview'),
    );
    expect(preview.path, '/ClusterGroup/7/join-preview');
    expect(preview.queryParameters, {'studentId': 501});
    final post = adapter.requests.singleWhere((r) => r.method == 'POST');
    expect(post.path, '/ClusterGroup/7/students');
    expect(post.queryParameters, {'firstPeriod': 'Full'});
  });
}
