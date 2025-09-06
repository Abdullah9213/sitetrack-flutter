import 'package:flutter/material.dart';
import '../services/excel_service.dart';
import 'file_upload_screen.dart';
import 'company_detail_screen.dart';

class CompaniesScreen extends StatefulWidget {
  const CompaniesScreen({super.key});

  @override
  State<CompaniesScreen> createState() => _CompaniesScreenState();
}

class _CompaniesScreenState extends State<CompaniesScreen> {
  final ExcelService _excelService = ExcelService();
  List<Map<String, dynamic>> _companies = [];
  bool _isLoading = true;
  
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isAddingCompany = false;
  
  @override
  void initState() {
    super.initState();
    _loadCompanies();
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
  
  Future<void> _loadCompanies() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      _companies = await _excelService.getAllCompanies();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading companies: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  void _showAddCompanyDialog() {
    _nameController.clear();
    _descriptionController.clear();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Company'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Company Name',
                  hintText: 'Enter company name',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Enter company description',
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          _isAddingCompany
              ? const CircularProgressIndicator()
              : TextButton(
                  onPressed: () => _addCompany(),
                  child: const Text('ADD'),
                ),
        ],
      ),
    );
  }
  
  Future<void> _addCompany() async {
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Company name is required')),
      );
      return;
    }
    
    setState(() {
      _isAddingCompany = true;
    });
    
    try {
      Map<String, dynamic> result = await _excelService.createCompany(name, description);
      
      if (result['success']) {
        Navigator.pop(context); // Close dialog
        _loadCompanies(); // Reload companies list
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Company "$name" created successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${result['message']}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error creating company: $e')),
      );
    } finally {
      setState(() {
        _isAddingCompany = false;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Companies'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _companies.isEmpty
              ? _buildEmptyState()
              : _buildCompaniesList(),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCompanyDialog,
        tooltip: 'Add Company',
        child: const Icon(Icons.add),
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.business,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No Companies Found',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first company to get started',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showAddCompanyDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add Company'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCompaniesList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _companies.length,
      itemBuilder: (context, index) {
        final company = _companies[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          child: Column(
            children: [
              ListTile(
                title: Text(
                  company['name'] ?? 'Unnamed Company',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(company['description'] ?? 'No description'),
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: const Icon(Icons.business, color: Colors.white),
                ),
              ),
              const Divider(height: 1),
              ButtonBar(
                alignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CompanyDetailScreen(
                            companyId: company['id'],
                            companyName: company['name'] ?? 'Unnamed Company',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.visibility),
                    label: const Text('VIEW DATA'),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FileUploadScreen(
                            companyId: company['id'],
                            companyName: company['name'] ?? 'Unnamed Company',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.upload_file),
                    label: const Text('UPLOAD'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
