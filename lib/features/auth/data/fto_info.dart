class FTOInfo {
  final String id;
  final String name;
  final String location;
  final String contactEmail;
  final String approvalStatus;

  const FTOInfo({
    required this.id,
    required this.name,
    required this.location,
    required this.contactEmail,
    required this.approvalStatus,
  });

  factory FTOInfo.fromJson(Map<String, dynamic> json) => FTOInfo(
        id: json['id'] as String,
        name: json['name'] as String,
        location: json['location'] as String,
        contactEmail: json['contact_email'] as String,
        approvalStatus: json['approval_status'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'location': location,
        'contact_email': contactEmail,
        'approval_status': approvalStatus,
      };
}