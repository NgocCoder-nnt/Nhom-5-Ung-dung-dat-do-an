class AuthService {
  static String currentName = 'Khách hàng';
  static String currentPhone = '0900000000';
  static bool isLoggedIn = true;

  static void login(String name, String phone) {
    currentName = name;
    currentPhone = phone;
    isLoggedIn = true;
  }

  static void logout() {
    currentName = 'Khách hàng';
    currentPhone = '';
    isLoggedIn = false;
  }
}