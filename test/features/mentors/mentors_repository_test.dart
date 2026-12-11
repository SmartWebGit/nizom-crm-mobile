import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/mentors/data/mentors_repository.dart';

import '../../support/fake_http_adapter.dart';

void main() {
  test(
    'active mentors come from one big page, dismissed dropped, by name',
    () async {
      final adapter = FakeHttpAdapter.json({
        'pageNumber': 1,
        'pageSize': 200,
        'totalPages': 1,
        'totalRecords': 3,
        'data': [
          {
            'id': 2,
            'fullName': 'Саидова Мадина',
            'activeStatus': 0,
            'hasActiveContract': false,
          },
          {
            'id': 3,
            'fullName': 'Ушедший Учитель',
            'activeStatus': 1,
            'hasActiveContract': true,
          },
          {
            'id': 1,
            'fullName': 'Рахимов Фируз',
            'activeStatus': 0,
            'hasActiveContract': true,
          },
        ],
      });

      final mentors = await MentorsRepository(fakeDio(adapter))
          .getActive(centerId: 3);

      expect(mentors.map((m) => m.id), [1, 2]);
      expect(mentors.last.hasActiveContract, isFalse);
      final request = adapter.requests.single;
      expect(request.path, '/Mentor/paginated');
      expect(request.queryParameters, {
        'pageNumber': 1,
        'pageSize': 200,
        'centerId': 3,
      });
    },
  );
}
