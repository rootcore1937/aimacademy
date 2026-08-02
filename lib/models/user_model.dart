/// Firestore user model for AIM Academy.
///
/// This single model covers all three roles:
///   - **student**:  [className]/[section] = their class, [studentId] = student ID
///   - **teacher**:  [className]/[section] = the class they are assigned to,
///                   [subject] = subject they teach, [studentId] = teacher ID
///   - **admin**:    no class/subject assignment
class AppUser {
  final String uid;
  final String name;
  final String email;
  final String studentId;
  final String role;
  final String status;
  final String className;
  final String section;
  final String subject;
  final DateTime createdAt;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.studentId,
    this.role = 'student',
    this.status = 'pending',
    this.className = '',
    this.section = '',
    this.subject = '',
    required this.createdAt,
  });

  factory AppUser.fromFirestore(Map<String, dynamic> data, String uid) {
    return AppUser(
      uid: uid,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      studentId: data['studentId'] as String? ?? '',
      role: data['role'] as String? ?? 'student',
      status: data['status'] as String? ?? 'pending',
      className: data['className'] as String? ?? '',
      section: data['section'] as String? ?? '',
      subject: data['subject'] as String? ?? '',
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'studentId': studentId,
      'role': role,
      'status': status,
      'className': className,
      'section': section,
      'subject': subject,
      'createdAt': createdAt,
    };
  }

  AppUser copyWith({
    String? uid,
    String? name,
    String? email,
    String? studentId,
    String? role,
    String? status,
    String? className,
    String? section,
    String? subject,
    DateTime? createdAt,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      studentId: studentId ?? this.studentId,
      role: role ?? this.role,
      status: status ?? this.status,
      className: className ?? this.className,
      section: section ?? this.section,
      subject: subject ?? this.subject,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
