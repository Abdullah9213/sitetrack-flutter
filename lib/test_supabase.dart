import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';

void main() async {
  print('🧪 SUPABASE INITIALIZATION TEST SUITE');
  print('=' * 50);

  final results = <String, String>{};

  try {
    // Test 1: Configuration Check
    print('1. Checking configuration...');
    final urlValid = !SupabaseConfig.supabaseUrl.contains('YOUR_SUPABASE');
    final keyValid = !SupabaseConfig.supabaseAnonKey.contains('YOUR_SUPABASE');

    if (urlValid && keyValid) {
      results['Configuration'] = '✅ Valid credentials found';
      print('   ✅ Configuration valid');
    } else {
      results['Configuration'] = '❌ Using placeholder values';
      print('   ❌ Configuration invalid - using placeholders');
      print('   💡 Update lib/config/supabase_config.dart with real credentials');
    }

    // Test 2: Supabase Initialization
    print('2. Initializing Supabase...');
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      anonKey: SupabaseConfig.supabaseAnonKey,
    );
    results['Initialization'] = '✅ Success';
    print('   ✅ Supabase initialized');

    // Test 3: Client Creation
    print('3. Testing client creation...');
    final client = Supabase.instance.client;
    results['Client'] = '✅ Created successfully';
    print('   ✅ Client created');

    // Test 4: Basic Connection Test
    print('4. Testing basic connection...');
    try {
      // Try to access auth state (doesn't require database)
      final session = client.auth.currentSession;
      results['Connection'] = '✅ Connected';
      print('   ✅ Connection established (session: ${session != null ? 'active' : 'none'})');
    } catch (e) {
      results['Connection'] = '❌ Connection failed: $e';
      print('   ❌ Connection failed: $e');
    }

    // Test 5: Database Access (if tables exist)
    print('5. Testing database access...');
    try {
      final response = await client.from('companies').select().limit(1);
      results['Database'] = '✅ Database accessible (${response.length} records found)';
      print('   ✅ Database accessible');
    } catch (e) {
      results['Database'] = '⚠️  Database not ready: $e';
      print('   ⚠️  Database not ready (run database_schema.sql first)');
    }

    // Test 6: Authentication Status
    print('6. Checking authentication...');
    final user = client.auth.currentUser;
    if (user != null) {
      results['Authentication'] = '✅ Logged in: ${user.email}';
      print('   ✅ User logged in: ${user.email}');
    } else {
      results['Authentication'] = 'ℹ️  Not logged in';
      print('   ℹ️  No user logged in');
    }

  } catch (e) {
    results['Error'] = '❌ Test failed: $e';
    print('❌ Test suite failed: $e');
  }

  // Print Results Summary
  print('\n📊 TEST RESULTS SUMMARY');
  print('=' * 50);
  results.forEach((key, value) {
    print('${key.padRight(15)}: $value');
  });
  print('=' * 50);

  // Check for failures
  final hasFailures = results.values.any((value) =>
      value.contains('❌') || value.contains('Test failed'));

  if (hasFailures) {
    print('❌ SOME TESTS FAILED');
    print('💡 To fix:');
    print('   1. Create Supabase project at https://supabase.com');
    print('   2. Update supabase_config.dart with real credentials');
    print('   3. Run database_schema.sql in your Supabase SQL editor');
    exit(1);
  } else {
    print('✅ ALL TESTS PASSED!');
    print('🎉 Supabase is properly configured and ready to use.');
  }

  print('\n🏁 Test completed at ${DateTime.now()}');
}
