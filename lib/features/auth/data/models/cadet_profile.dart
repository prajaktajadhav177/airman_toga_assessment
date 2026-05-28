class CadetProfile {
  final String id;
  final String name;
  final String role;
  final String course;
  final String trainingStage;
  final String ftoName;
  final String instructorName;
  final String base;
  final String token;

  const CadetProfile({
    required this.id,
    required this.name,
    required this.role,
    required this.course,
    required this.trainingStage,
    required this.ftoName,
    required this.instructorName,
    required this.base,
    required this.token,
  });

  factory CadetProfile.fromJson(Map<String, dynamic> json) => CadetProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        role: json['role'] as String,
        course: json['course'] as String,
        trainingStage: json['training_stage'] as String,
        ftoName: json['fto_name'] as String,
        instructorName: json['instructor_name'] as String,
        base: json['base'] as String,
        token: json['token'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'course': course,
        'training_stage': trainingStage,
        'fto_name': ftoName,
        'instructor_name': instructorName,
        'base': base,
        'token': token,
      };

  CadetProfile copyWith({String? token}) => CadetProfile(
        id: id,
        name: name,
        role: role,
        course: course,
        trainingStage: trainingStage,
        ftoName: ftoName,
        instructorName: instructorName,
        base: base,
        token: token ?? this.token,
      );
}