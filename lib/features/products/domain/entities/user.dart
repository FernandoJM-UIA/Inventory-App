class UserProfile {
  final String uid;
  final String role;
  final String fullName;
  final String department;
  final String employeeId;
  final String authorizingDirector;
  final String extension;
  final String building;
  final String level;

  UserProfile({
    required this.uid,
    required this.role,
    required this.fullName,
    required this.department,
    required this.employeeId,
    this.authorizingDirector = 'N/A',
    this.extension = 'N/A',
    this.building = 'N/A',
    this.level = 'N/A',
  });
}
