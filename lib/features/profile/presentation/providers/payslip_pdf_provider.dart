import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';

/// Loads the PDF of a payslip from the server (`GET /api/MyPayroll/records/{id}/payslip/pdf`).
/// The screen asks it on "Download PDF" and shares the file; nothing is cached, every tap gets the
/// server's current file.
final payslipPdfLoaderProvider = Provider<Future<Uint8List> Function(int)>(
  (ref) => ref.read(userRepositoryProvider).myPayslipPdf,
);
