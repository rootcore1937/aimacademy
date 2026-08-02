/// Centralized application configuration.
///
/// During DEVELOPMENT, [developmentMode] is `true`, which enables the
/// temporary admin bypass login. Flip it to `false` for production builds.
class AppConfig {
  AppConfig._();

  /// Set to `false` in production to disable the development admin bypass.
  static const bool developmentMode = true;

  /// The temporary development-only admin Student ID.
  static const String devAdminId = '2525';

  /// Available classes shown in dropdowns across the app.
  static const List<String> classOptions = [
    'Nursery',
    'LKG',
    'UKG',
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '10',
    '11',
    '12',
  ];

  /// Available sections shown in dropdowns across the app.
  static const List<String> sectionOptions = ['A', 'B', 'C', 'D', 'E'];

  /// Internal domain used to derive Firebase auth emails from Student IDs.
  /// Example: Student ID `241056` -> `241056@aimacademy.local`.
  static const String emailDomain = '@aimacademy.local';

  /// Builds the internal Firebase email for a given Student ID.
  static String studentIdToEmail(String studentId) =>
      '${studentId.trim()}$emailDomain';
}

