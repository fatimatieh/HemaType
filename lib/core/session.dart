class Session {
  static String hospitalId = '';
  static String staffId = '';

  // "admin" or "user"
  static String role = 'user';

  static String city = '';
  static String country = 'Lebanon'; // ✅ ADD THIS

  // ✅ Compatibility: if some code still uses Session.isAdmin
  static bool get isAdmin => role == 'admin';
  static set isAdmin(bool value) => role = value ? 'admin' : 'user';

  static void clear() {
    hospitalId = '';
    staffId = '';
    role = 'user';
    city = '';
    country = 'Lebanon';
  }

}

