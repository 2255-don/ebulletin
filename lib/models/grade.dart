import 'package:hive/hive.dart';
part 'grade.g.dart';
@HiveType(typeId: 2)
class Grade extends HiveObject {
    @HiveField(0)
    late String id;

    @HiveField(1)
    late String studentId; // Cle etrangere vers Student

    @HiveField(2)
    late String subjectId; // Cle etrangere vers Subject

    @HiveField(3)
    late double note; // Note sur 20

    @HiveField(4)
    late String appreciation; // Commentaire du professeur

    @HiveField(5)
    late String periode; // Ex: 'Trimestre 1'

    Grade({
        required this.id,
        required this.studentId,
        required this.subjectId,
        required this.note,
        required this.appreciation,
        required this.periode,
    });

    Grade copyWith({
        String? id, String? studentId, String? subjectId,
        double? note, String? appreciation, String? periode,
    }) {
        return Grade(
            id: id ?? this.id,
            studentId: studentId ?? this.studentId,
            subjectId: subjectId ?? this.subjectId,
            note: note ?? this.note,
            appreciation: appreciation ?? this.appreciation,
            periode: periode ?? this.periode,
        );
    }
}