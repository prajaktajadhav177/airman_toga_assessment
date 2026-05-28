class InstructorInfo {
  final String id;
  final String name;
  final String licenseNumber;
  final String specialization;
  final String contactEmail;

  const InstructorInfo({
    required this.id,
    required this.name,
    required this.licenseNumber,
    required this.specialization,
    required this.contactEmail,
  });

  factory InstructorInfo.fromJson(Map<String, dynamic> json) => InstructorInfo(
        id: json['id'] as String,
        name: json['name'] as String,
        licenseNumber: json['license_number'] as String,
        specialization: json['specialization'] as String,
        contactEmail: json['contact_email'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'license_number': licenseNumber,
        'specialization': specialization,
        'contact_email': contactEmail,
      };
}