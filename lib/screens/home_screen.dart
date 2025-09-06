import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/excel_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  final ExcelService _excelService = ExcelService();
  bool _isAdmin = false;
  String _userName = 'Demo User';
  List<Map<String, dynamic>> _companies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });
    
    // Check if user is admin
    _isAdmin = _authService.isUserAdmin();
    
    // Get user name
    final user = _authService.currentUser;
    if (user != null) {
      _userName = user['name'] ?? 'Demo User';
    }
    
    // Get companies
    _companies = await _excelService.getAllCompanies();
    
    setState(() {
      _isLoading = false;
    });
  }

  void _signOut() async {
    await _authService.signOut();
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SiteTracker'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _signOut,
            tooltip: 'Logout',
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on,
                    color: Colors.white,
                    size: 50,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'SiteTracker',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _userName,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Dashboard'),
              onTap: () {
                Navigator.pop(context);
                // Already on dashboard
              },
            ),
            ListTile(
              leading: const Icon(Icons.business),
              title: const Text('Companies'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/companies');
              },
            ),
            ListTile(
              leading: const Icon(Icons.bug_report),
              title: const Text('Test Supabase'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/supabase-test');
              },
            ),
            if (_isAdmin) ...[
              const Divider(),
              ListTile(
                leading: const Icon(Icons.upload_file),
                title: const Text('Upload Data'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Upload feature coming soon')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.admin_panel_settings),
                title: const Text('Admin Settings'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Admin settings coming soon')),
                  );
                },
              ),
            ],
            const Divider(),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Settings feature coming soon')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: _signOut,
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, $_userName',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Your centralized platform for company site tracking data.',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 30),
                  
                  // Dashboard cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildDashboardCard(
                          context,
                          'Companies',
                          Icons.business,
                          '${_companies.length} Available',
                          () {
                            // Navigate to companies
                            Navigator.pushNamed(context, '/companies');
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildDashboardCard(
                          context,
                          'Sites',
                          Icons.location_on,
                          'View All Sites',
                          () {
                            // Navigate to sites
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Sites feature coming soon')),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDashboardCard(
                          context,
                          'Search',
                          Icons.search,
                          'Find Data',
                          () {
                            // Navigate to search
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Search feature coming soon')),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildDashboardCard(
                          context,
                          _isAdmin ? 'Upload Data' : 'Reports',
                          _isAdmin ? Icons.upload_file : Icons.bar_chart,
                          _isAdmin ? 'Add New Data' : 'View Reports',
                          () {
                            // Navigate to upload or reports
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(
                                _isAdmin ? 'Upload feature coming soon' : 'Reports feature coming soon'
                              )),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Companies list
                  Text(
                    'Companies',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: _companies.isEmpty
                        ? const Center(
                            child: Text(
                              'No companies available',
                              style: TextStyle(fontStyle: FontStyle.italic),
                            ),
                          )
                        : ListView.builder(
                            itemCount: _companies.length,
                            itemBuilder: (context, index) {
                              final company = _companies[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  leading: const Icon(Icons.business),
                                  title: Text(company['name']),
                                  subtitle: Text(company['description']),
                                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Opening ${company['name']} data (coming soon)')),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add new data or company
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Add feature coming soon')),
          );
        },
        tooltip: 'Add New',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDashboardCard(
    BuildContext context, 
    String title, 
    IconData icon,
    String subtitle,
    VoidCallback onTap
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 40,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
