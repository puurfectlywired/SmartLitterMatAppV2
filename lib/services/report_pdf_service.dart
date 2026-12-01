
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

// MODELS
import '../models/cat_report_model.dart';


//////////////////////////////////////////CAT REPORT PDF SERVICE//////////////////////////////////////////
class CatReportPdfService {

  //////////////////////////////////////////FORMAT DATE//////////////////////////////////////////
  static String _formatDate(DateTime date) {
    final d = date.toLocal();

    return '${d.month}/${d.day}/${d.year}';
  }


  //////////////////////////////////////////FORMAT VALUE//////////////////////////////////////////
  static String _value(Object? value) {
    return value?.toString() ?? 'Not available';
  }


  //////////////////////////////////////////GENERATE PDF//////////////////////////////////////////
  static Future<Uint8List> generatePdf({
    required String catName,
    required String breed,
    required String sex,
    required String age,
    required DateTime startDate,
    required DateTime endDate,
    required CatReportData report,
    required String Function(double?) formatWeight,
    required String Function(double?) formatWeightChange,
  }) async {

    final pdf = pw.Document();

    final pink = PdfColor.fromHex('#B66D89');

    pw.Widget reportRow(String label, String value) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 6),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(label),
            pw.SizedBox(width: 15),
            pw.Flexible(
              child: pw.Text(
                value,
                textAlign: pw.TextAlign.right,
              ),
            ),
          ],
        ),
      );
    }

    pw.Widget section(
      String title,
      List<pw.Widget> children,
    ) {
      return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(height: 20),
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
              color: pink,
            ),
          ),
          pw.Divider(),
          ...children,
        ],
      );
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),

        build: (context) => [

          // REPORT HEADER
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(
                  catName,
                  style: pw.TextStyle(
                    fontSize: 26,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 5),

                pw.Text(
                  'Health Report',
                  style: pw.TextStyle(
                    fontSize: 17,
                    color: pink,
                  ),
                ),

                pw.SizedBox(height: 8),

                pw.Text(
                  '${_formatDate(startDate)} - '
                  '${_formatDate(endDate)}',
                ),
              ],
            ),
          ),

          // CAT PROFILE
          section('Profile', [
            reportRow('Breed', breed.isEmpty ? 'Not provided' : breed),
            reportRow('Sex', sex),
            reportRow('Age', age),
          ]),

          // SUMMARY
          section('Summary', [
            reportRow(
              'End Weight',
              formatWeight(report.endingWeight),
            ),
            reportRow(
              'Average Visits/Day',
              _value(report.averageVisitsPerDay?.toStringAsFixed(1)),
            ),
            reportRow(
              'Total Alerts',
              '${report.alerts.length}',
            ),
          ]),

          // WEIGHT
          section('Weight', [
            reportRow(
              'Start of Period',
              formatWeight(report.startingWeight),
            ),
            reportRow(
              'End of Period',
              formatWeight(report.endingWeight),
            ),
            reportRow(
              'Weight Change',
              formatWeightChange(report.weightChange),
            ),
          ]),

          // LITTER BOX ACTIVITY
          section('Litter Box Activity', [
            reportRow(
              'Total Visits',
              _value(report.totalVisits),
            ),
            reportRow(
              'Daily Average',
              report.averageVisitsPerDay == null
                  ? 'Not available'
                  : '${report.averageVisitsPerDay!.toStringAsFixed(1)} visits',
            ),
            reportRow(
              'Highest Daily Count',
              report.highestDailyVisits == null
                  ? 'Not available'
                  : '${report.highestDailyVisits} visits',
            ),
          ]),

          // ALERT HISTORY
          section('Weight & Frequency Alerts', [
            if (report.alerts.isEmpty)
              pw.Text('No alert data available'),

            ...report.alerts.map(
              (alert) => reportRow(
                alert.title,
                _formatDate(alert.timestamp),
              ),
            ),
          ]),

          pw.SizedBox(height: 25),

          pw.Text(
            'Generated by PUUR',
            style: pw.TextStyle(
              fontSize: 10,
              color: PdfColors.grey600,
            ),
          ),
        ],
      ),
    );

    return pdf.save();
  }


  //////////////////////////////////////////SHARE PDF//////////////////////////////////////////
  static Future<void> sharePdf({
    required Uint8List pdfBytes,
    required String fileName,
  }) async {

    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: fileName,
    );
  }
}