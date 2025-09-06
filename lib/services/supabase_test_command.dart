import 'dart:async';
import '../services/supabase_tester.dart';

class SupabaseTestCommand {
  static Future<void> runTests() async {
    print('\n🚀 Starting Supabase Initialization Tests...\n');

    try {
      final results = await SupabaseTester.testInitialization();

      print('📊 Test Results:');
      print('=' * 50);

      results.forEach((key, value) {
        print('${key.padRight(15)}: $value');
      });

      print('=' * 50);

      // Check if all tests passed
      final hasErrors = results.values.any((value) =>
          value.toString().contains('❌') || value.toString().contains('Test failed'));

      if (hasErrors) {
        print('❌ Some tests failed. Check your Supabase configuration.');
        print('💡 Make sure to:');
        print('   1. Create a Supabase project at https://supabase.com');
        print('   2. Update lib/config/supabase_config.dart with your credentials');
        print('   3. Run the database schema from database_schema.sql');
      } else {
        print('✅ All tests passed! Supabase is properly configured.');
      }

    } catch (e) {
      print('❌ Test execution failed: $e');
    }

    print('\n🏁 Test completed.\n');
  }
}

// Usage in main.dart for testing:
// import 'services/supabase_test_command.dart';
// SupabaseTestCommand.runTests();
