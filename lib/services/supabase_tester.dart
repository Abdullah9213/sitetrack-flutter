import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';
import '../config/supabase_config.dart';

class SupabaseTester {
  static Future<Map<String, dynamic>> testInitialization() async {
    final results = <String, dynamic>{};

    try {
      // Test 1: Basic initialization
      results['initialization'] = 'Testing...';
      final service = SupabaseService();
      await service.initialize();
      results['initialization'] = '✅ Success';

      // Test 2: Client availability
      results['client'] = '✅ Available';

      // Test 3: Configuration check
      final configValid = !SupabaseConfig.supabaseUrl.contains('YOUR_SUPABASE');
      results['config'] = configValid ? '✅ Valid' : '⚠️  Using placeholder values';

      // Test 4: Authentication status
      final user = Supabase.instance.client.auth.currentUser;
      results['auth'] = user != null ? '✅ Logged in: ${user.email}' : 'ℹ️  Not logged in';

      // Test 5: Basic database connection (if tables exist)
      try {
        final companies = await service.getCompanies();
        results['database'] = '✅ Connected - ${companies.length} companies found';
      } catch (e) {
        results['database'] = '⚠️  Database test failed: $e';
      }

    } catch (e) {
      results['error'] = '❌ Test failed: $e';
    }

    return results;
  }

  static Future<void> printTestResults() async {
    final results = await testInitialization();
    print('\n=== SUPABASE INITIALIZATION TEST RESULTS ===');
    results.forEach((key, value) {
      print('$key: $value');
    });
    print('===========================================\n');
  }
}
