import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/report_card.dart';

class ReportCardPdfService {
  Future<ByteData> _loadFont(String path) {
    return rootBundle.load(path);
  }

  Future<Uint8List> build({
    required ReportCard reportCard,
    int? rang,
  }) async {
    final baseFont = pw.Font.ttf(
      await _loadFont('assets/fonts/DejaVuSans.ttf'),
    );
    final boldFont = pw.Font.ttf(
      await _loadFont('assets/fonts/DejaVuSans-Bold.ttf'),
    );

    final document = pw.Document(
      title: 'Bulletin_${reportCard.matricule}_${reportCard.periode}',
    );

    document.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          margin: const pw.EdgeInsets.all(28),
          theme: pw.ThemeData.withFont(
            base: baseFont,
            bold: boldFont,
          ),
        ),
        build: (context) => [
          _buildHeader(reportCard),
          pw.SizedBox(height: 16),
          _buildStudentCard(reportCard, rang),
          pw.SizedBox(height: 18),
          _buildGradesTable(reportCard),
          pw.SizedBox(height: 18),
          _buildSummary(reportCard),
          pw.SizedBox(height: 24),
          _buildFooter(),
        ],
      ),
    );

    return document.save();
  }

  pw.Widget _buildHeader(ReportCard reportCard) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(18),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#0553B1'),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'BULLETIN DE NOTES SCOLAIRES',
            style: const pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
              fontSize: 17,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            '${reportCard.classe} - ${reportCard.periode}',
            style: const pw.TextStyle(
              color: PdfColors.white,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildStudentCard(ReportCard reportCard, int? rang) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#E8F0FE'),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
        border: pw.Border.all(color: PdfColor.fromHex('#B8CCF3')),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Eleve : ${reportCard.student}',
            style: const pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text('Matricule : ${reportCard.matricule}'),
          pw.Text('Classe : ${reportCard.classe}'),
          if (rang != null) pw.Text('Rang : ${rang}e dans la classe'),
        ],
      ),
    );
  }

  pw.Widget _buildGradesTable(ReportCard reportCard) {
    final headers = ['Matiere', 'Code', 'Coef', 'Note', 'Pts', 'Appreciation'];
    final data = reportCard.lines
        .map(
          (line) => [
            line.subject,
            line.code,
            line.coefficient.toStringAsFixed(
              line.coefficient.truncateToDouble() == line.coefficient ? 0 : 1,
            ),
            line.note.toStringAsFixed(2),
            line.noteCoeff.toStringAsFixed(2),
            line.appreciation,
          ],
        )
        .toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: const pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
        fontSize: 10,
      ),
      headerDecoration: const pw.BoxDecoration(
        color: PdfColor.fromInt(0xFF0553B1),
      ),
      cellStyle: const pw.TextStyle(fontSize: 9),
      rowDecoration: const pw.BoxDecoration(color: PdfColors.white),
      oddRowDecoration: const pw.BoxDecoration(
        color: PdfColor.fromInt(0xFFF7F9FC),
      ),
      cellAlignment: pw.Alignment.centerLeft,
      headerAlignment: pw.Alignment.centerLeft,
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      columnWidths: {
        0: const pw.FlexColumnWidth(2.8),
        1: const pw.FlexColumnWidth(1),
        2: const pw.FlexColumnWidth(0.8),
        3: const pw.FlexColumnWidth(0.9),
        4: const pw.FlexColumnWidth(0.9),
        5: const pw.FlexColumnWidth(2),
      },
    );
  }

  pw.Widget _buildSummary(ReportCard reportCard) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        _buildSummaryCard(
          label: 'MOYENNE',
          value: '${reportCard.moyenne.toStringAsFixed(2)}/20',
          backgroundColor: PdfColor.fromHex('#E8F0FE'),
          textColor: PdfColor.fromHex('#0553B1'),
        ),
        _buildSummaryCard(
          label: 'MENTION',
          value: reportCard.mention,
          backgroundColor: _mentionBackground(reportCard.mention),
          textColor: _mentionText(reportCard.mention),
        ),
      ],
    );
  }

  pw.Widget _buildSummaryCard({
    required String label,
    required String value,
    required PdfColor backgroundColor,
    required PdfColor textColor,
  }) {
    return pw.Expanded(
      child: pw.Container(
        margin: const pw.EdgeInsets.symmetric(horizontal: 4),
        padding: const pw.EdgeInsets.all(16),
        decoration: pw.BoxDecoration(
          color: backgroundColor,
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
          border: pw.Border.all(color: textColor),
        ),
        child: pw.Column(
          children: [
            pw.Text(
              label,
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              value,
              style: pw.TextStyle(
                color: textColor,
                fontWeight: pw.FontWeight.bold,
                fontSize: 18,
              ),
              textAlign: pw.TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  pw.Widget _buildFooter() {
    final generatedAt = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Divider(color: PdfColors.grey400),
        pw.SizedBox(height: 8),
        pw.Text(
          'Document genere le $generatedAt par eBulletin.',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
      ],
    );
  }

  PdfColor _mentionBackground(String mention) {
    switch (mention) {
      case 'Tres Bien':
        return PdfColor.fromHex('#E8F5E9');
      case 'Bien':
        return PdfColor.fromHex('#E3F2FD');
      case 'Assez Bien':
        return PdfColor.fromHex('#E0F2F1');
      case 'Passable':
        return PdfColor.fromHex('#FFF3E0');
      default:
        return PdfColor.fromHex('#FDECEA');
    }
  }

  PdfColor _mentionText(String mention) {
    switch (mention) {
      case 'Tres Bien':
        return PdfColor.fromHex('#1B5E20');
      case 'Bien':
        return PdfColor.fromHex('#0D47A1');
      case 'Assez Bien':
        return PdfColor.fromHex('#00695C');
      case 'Passable':
        return PdfColor.fromHex('#E65100');
      default:
        return PdfColor.fromHex('#B71C1C');
    }
  }
}
