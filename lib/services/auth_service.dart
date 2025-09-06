class AuthService {
  // Mock user data
  final Map<String, Map<String, dynamic>> _users = {
    'admin@example.com': {
      'email': 'admin@example.com',
      'password': 'admin123',
      'name': 'Admin User',
      'role': 'super_admin',
    },
    'user@example.com': {
      'email': 'user@example.com',
      'password': 'user123',
      'name': 'Regular User',
      'role': 'user',
    },
  };

  // Current logged in user
  Map<String, dynamic>? _currentUser;

  // Get current user
  Map<String, dynamic>? get currentUser => _currentUser;

  // Sign in with email and password
  Future<Map<String, dynamic>> signInWithEmailAndPassword(String email, String password) async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      
      if (_users.containsKey(email) && _users[email]!['password'] == password) {
        _currentUser = Map<String, dynamic>.from(_users[email]!);
        _currentUser!.remove('password'); // Don't include password in returned user
        
        return {
          'success': true,
          'user': _currentUser,
        };
      } else {
        return {
          'success': false,
          'message': 'Invalid email or password',
        };
      }
    } catch (e) {
      print('Error signing in: $e');
      return {
        'success': false,
        'message': 'An error occurred: $e',
      };
    }
  }

  // Register with email and password
  Future<Map<String, dynamic>> registerWithEmailAndPassword(
      String email, String password, String name, String role) async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      
      if (_users.containsKey(email)) {
        return {
          'success': false,
          'message': 'Email already in use',
        };
      }
      
      // Add new user to mock database
      _users[email] = {
        'email': email,
        'password': password,
        'name': name,
        'role': role, // 'user', 'company_admin', 'super_admin'
        'createdAt': DateTime.now().toIso8601String(),
      };
      
      // Set current user
      _currentUser = Map<String, dynamic>.from(_users[email]!);
      _currentUser!.remove('password'); // Don't include password in returned user
      
      return {
        'success': true,
        'user': _currentUser,
      };
    } catch (e) {
      print('Error registering user: $e');
      return {
        'success': false,
        'message': 'An error occurred: $e',
      };
    }
  }

  // Sign out
  Future<void> signOut() async {
    _currentUser = null;
  }

  // Check if user is admin
  bool isUserAdmin() {
    if (_currentUser == null) return false;
    return _currentUser!['role'] == 'company_admin' || _currentUser!['role'] == 'super_admin';
  }
}
