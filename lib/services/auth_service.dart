import '../models/user.dart';

// This service handles login and tracks failed attempts
class AuthService {
  List<User> users;
  int failedAttempts = 0;

  // How many wrong tries before lockout
  static const int maxAttempts = 3;

  AuthService(this.users);

  // Returns the User if login is correct, or null if wrong
  User? login(String username, String password) {
    // Check if already locked
    if (failedAttempts >= maxAttempts) {
      print('  Account is locked. Too many failed attempts.');
      return null;
    }

    // Search for user by username
    User? foundUser;
    for (User u in users) {
      if (u.username == username) {
        foundUser = u;
        break;
      }
    }

    // Check if user exists and password matches
    if (foundUser == null || foundUser.password != password) {
      failedAttempts++;
      int attemptsLeft = maxAttempts - failedAttempts;

      if (failedAttempts >= maxAttempts) {
        print('  Wrong credentials. Account is now LOCKED.');
      } else {
        print('  Wrong username or password. Attempts left: $attemptsLeft');
      }
      return null;
    }

    // Login successful — reset counter
    failedAttempts = 0;
    return foundUser;
  }

  bool get isLocked => failedAttempts >= maxAttempts;
}
