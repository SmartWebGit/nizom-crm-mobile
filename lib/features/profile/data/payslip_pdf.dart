import 'package:flutter/services.dart' show rootBundle;
import 'package:nizom_crm_mobile/core/enums/payroll_status_label.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/payslip.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Builds the payslip as an A4 PDF in the phone (the backend sends JSON only,
/// `payroll-payslip.md`). Onest is embedded, so Russian and Tajik letters print. A month that is not
/// final carries a "Draft" line, as the doc asks.
///
/// The PDF is a printed page, not app UI: it cannot use the app's `textTheme`, so its own small
/// type scale (points) and spacing live here, in one place.
abstract final class PayslipPdf {
  static const double _title = 20;
  static const double _net = 16;
  static const double _heading = 13;
  static const double _body = 11;
  static const double _small = 10;
  static const double _tiny = 9;
  static const double _gapSmall = 5;
  static const double _gap = 6;
  static const double _gapLarge = 14;
  static const double _margin = 36;

  static Future<pw.Font> _font(String file) async =>
      pw.Font.ttf(await rootBundle.load('assets/fonts/$file'));

  /// `payslip-2026-10.pdf`.
  static String fileName(Payslip payslip) =>
      'payslip-${payslip.year}-${payslip.month.toString().padLeft(2, '0')}.pdf';

  static Future<List<int>> build(Payslip payslip, AppLocalizations l10n) async {
    final regular = await _font('Onest-Regular.ttf');
    final bold = await _font('Onest-Bold.ttf');
    final theme = pw.ThemeData.withFont(base: regular, bold: bold);
    const muted = PdfColor.fromInt(0xFF5B6B82);
    const line = PdfColor.fromInt(0xFFE1E7F0);

    pw.Widget section(String title, List<PayslipLine> lines, num total) =>
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.SizedBox(height: _gapLarge),
            pw.Text(
              title,
              style: pw.TextStyle(font: bold, fontSize: _heading),
            ),
            pw.SizedBox(height: _gap),
            for (final item in lines)
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: _gapSmall),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: line)),
                ),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            item.title,
                            style: const pw.TextStyle(fontSize: _body),
                          ),
                          for (final extra in [?item.details, ?item.note])
                            pw.Text(
                              extra,
                              style: const pw.TextStyle(
                                fontSize: _tiny,
                                color: muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    pw.SizedBox(width: 12),
                    pw.Text(
                      formatTjs(item.amount),
                      style: pw.TextStyle(font: bold, fontSize: _body),
                    ),
                  ],
                ),
              ),
            pw.SizedBox(height: 4),
            pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Text(
                    l10n.payslipTotal,
                    style: const pw.TextStyle(fontSize: _body, color: muted),
                  ),
                ),
                pw.Text(
                  formatTjs(total),
                  style: pw.TextStyle(font: bold, fontSize: _body),
                ),
              ],
            ),
          ],
        );

    pw.Widget info(String label, String value) => pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: _gapSmall - 2),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 90,
            child: pw.Text(
              label,
              style: const pw.TextStyle(fontSize: _small, color: muted),
            ),
          ),
          pw.Expanded(
            child: pw.Text(value, style: const pw.TextStyle(fontSize: _small)),
          ),
        ],
      ),
    );

    final doc = pw.Document(
      title:
          '${l10n.payslipTitle} ${formatMonthYear(l10n, payslip.month, payslip.year)}',
    );
    doc.addPage(
      pw.MultiPage(
        theme: theme,
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(_margin),
        build: (context) => [
          pw.Text(
            l10n.payslipTitle,
            style: pw.TextStyle(font: bold, fontSize: _title),
          ),
          pw.SizedBox(height: 10),
          if (!payslip.isFinal)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 8),
              child: pw.Text(
                l10n.payslipDraftMark,
                style: pw.TextStyle(
                  font: bold,
                  fontSize: _body,
                  color: PdfColors.red700,
                ),
              ),
            ),
          if (payslip.fullName != null)
            info(l10n.payslipEmployee, payslip.fullName!),
          if (payslip.centerName != null)
            info(l10n.payslipCenter, payslip.centerName!),
          info(
            l10n.payslipPeriod,
            formatMonthYear(l10n, payslip.month, payslip.year),
          ),
          info(l10n.filterStatus, payslip.status.payrollLabel(l10n)),
          if (payslip.plannedWorkDays > 0)
            info(
              '',
              l10n.payslipWorkedDays(
                payslip.workedDays,
                payslip.plannedWorkDays,
              ),
            ),
          section(l10n.payslipAccrued, payslip.accruals, payslip.accrualsTotal),
          if (payslip.deductions.isNotEmpty)
            section(
              l10n.payslipDeducted,
              payslip.deductions,
              payslip.deductionsTotal,
            ),
          pw.SizedBox(height: 18),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFFEAF1FF),
              borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Text(
                    l10n.payslipToPay,
                    style: pw.TextStyle(font: bold, fontSize: _heading),
                  ),
                ),
                pw.Text(
                  formatTjs(payslip.netAmount),
                  style: pw.TextStyle(font: bold, fontSize: _net),
                ),
              ],
            ),
          ),
          if (payslip.paidDate != null)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: _gap),
              child: pw.Text(
                l10n.salaryPaidOn(formatDate(payslip.paidDate)),
                style: const pw.TextStyle(fontSize: _small, color: muted),
              ),
            )
          else if (payslip.approvedDate != null)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: _gap),
              child: pw.Text(
                l10n.payslipApprovedOn(formatDate(payslip.approvedDate)),
                style: const pw.TextStyle(fontSize: _small, color: muted),
              ),
            ),
        ],
      ),
    );
    return doc.save();
  }
}
