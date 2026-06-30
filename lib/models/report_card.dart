// Pas d'annotation Hive — ce modele est calcule, pas stocke
/// Une ligne du bulletin : une matiere avec sa note
class ReportCardLine {
    final String subject; // Nom de la matiere
    final String code; // Code de la matiere
    final double coefficient; // Coefficient
    final double note; // Note /20
    final double noteCoeff; // note x coefficient
    final String appreciation; // Appreciation textuelle
    const ReportCardLine({
    required this.subject,
    required this.code,
    required this.coefficient,
    required this.note,
    required this.noteCoeff,
    required this.appreciation,
    });
}
/// Le bulletin complet d'un eleve pour une periode
class ReportCard {
    final String student; // Nom complet
    final String matricule; // Matricule
    final String classe; // Classe
    final String periode; // Periode
    final List<ReportCardLine> lines; // Lignes du bulletin
    final double moyenne; // Moyenne generale
    final String mention; // Mention attribuee
    final int? rang; // Rang dans la classe
    const ReportCard({
        required this.student,
        required this.matricule,
        required this.classe,
        required this.periode,
        required this.lines,
        required this.moyenne,
        required this.mention,
        this.rang,
    });
}