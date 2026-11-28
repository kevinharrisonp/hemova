/// Admin credential constants.
///
/// TODO(security): Replace this hard-coded on-device check with Firebase Auth
/// custom claims ("admin": true) checked server-side, so credentials are never
/// shipped in the app bundle. See:
/// https://firebase.google.com/docs/auth/admin/custom-claims
library admin_constants;

class AdminConfig {
  static const email = 'admin@hemova.app';
  static const password = 'Admin@1234';

  /// Used to block this email from normal registration.
  static const emailLower = 'admin@hemova.app';
}
