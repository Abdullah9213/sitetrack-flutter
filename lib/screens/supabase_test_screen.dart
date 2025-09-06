import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

class SupabaseTestScreen extends StatefulWidget {
  const SupabaseTestScreen({super.key});

  @override
  State<SupabaseTestScreen> createState() => _SupabaseTestScreenState();
}

class _SupabaseTestScreenState extends State<SupabaseTestScreen> {
  final List<String> _testResults = [];
  bool _isTesting = false;

  void _addResult(String result) {
    setState(() {
      _testResults.add('${DateTime.now().toString().substring(11, 19)}: $result');
    });
  }

  Future<void> _runAllTests() async {
    setState(() {
      _isTesting = true;
      _testResults.clear();
    });

    try {
      await _testSupabaseInitialization();
      await _testSupabaseConnection();
      await _testDatabaseAccess();
      await _testAuthenticationStatus();
    } catch (e) {
      _addResult('❌ Test suite failed: $e');
    } finally {
      setState(() {
        _isTesting = false;
      });
    }
  }

  Future<void> _testSupabaseInitialization() async {
    _addResult('🔄 Testing Supabase initialization...');

    try {
      final service = SupabaseService();
      await service.initialize();

      _addResult('✅ Supabase initialized successfully');
    } catch (e) {
      _addResult('❌ Supabase initialization failed: $e');
    }
  }

  Future<void> _testSupabaseConnection() async {
    _addResult('🔄 Testing Supabase connection...');

    try {
      final client = Supabase.instance.client;

      // Test basic connection by checking if we can access the client
      final user = client.auth.currentUser;
      _addResult('✅ Connection established. Current user: ${user?.email ?? 'None'}');
    } catch (e) {
      _addResult('❌ Connection test failed: $e');
    }
  }

  Future<void> _testDatabaseAccess() async {
    _addResult('🔄 Testing database access...');

    try {
      final service = SupabaseService();

      // Test if we can query the companies table
      final companies = await service.getCompanies();
      _addResult('✅ Database access successful. Companies count: ${companies.length}');
    } catch (e) {
      _addResult('❌ Database access failed: $e');
    }
  }

  Future<void> _testAuthenticationStatus() async {
    _addResult('🔄 Testing authentication status...');

    try {
      final client = Supabase.instance.client;
      final session = client.auth.currentSession;

      if (session != null) {
        _addResult('✅ User is authenticated: ${session.user.email}');
      } else {
        _addResult('ℹ️  No active session (user not logged in)');
      }
    } catch (e) {
      _addResult('❌ Authentication status check failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supabase Test Suite'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: _isTesting ? null : _runAllTests,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(_isTesting ? 'Running Tests...' : 'Run All Tests'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Test Results:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.builder(
                  itemCount: _testResults.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        _testResults[index],
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Configuration Check:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Configuration: Check supabase_config.dart for URL and Key',
              style: TextStyle(fontFamily: 'monospace'),
            ),
          ],
        ),
      ),
    );
  }
}
