import 'package:ebulletin/models/report_card.dart';
import 'package:ebulletin/services/report_card_pdf_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('build generates a valid pdf document', () async {
    const reportCard = ReportCard(
      student: 'Aminata Diallo',
      matricule: 'EL-2026-001',
      classe: 'Terminale A',
      periode: 'Trimestre 1',
      moyenne: 14.75,
      mention: 'Bien',
      rang: 2,
      lines: [
        ReportCardLine(
          subject: 'Mathematiques',
          code: 'MATH',
          coefficient: 4,
          note: 15,
          noteCoeff: 60,
          appreciation: 'Bien',
        ),
        ReportCardLine(
          subject: 'Anglais',
          code: 'ANGL',
          coefficient: 3,
          note: 14,
          noteCoeff: 42,
          appreciation: 'Bien',
        ),
      ],
    );

    final service = ReportCardPdfService();

    final bytes = await service.build(reportCard: reportCard, rang: 2);

    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
