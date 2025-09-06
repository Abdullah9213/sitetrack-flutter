import 'package:flutter/material.dart';
import '../services/excel_service.dart';

class CompanyDetailScreen extends StatefulWidget {
  final String companyId;
  final String companyName;

  const CompanyDetailScreen({
    super.key, 
    required this.companyId,
    required this.companyName,
  });

  @override
  State<CompanyDetailScreen> createState() => _CompanyDetailScreenState();
}

class _CompanyDetailScreenState extends State<CompanyDetailScreen> {
  final ExcelService _excelService = ExcelService();
  List<Map<String, dynamic>> _companyData = [];
  bool _isLoading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCompanyData();
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCompanyData() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      _companyData = await _excelService.getCompanyData(widget.companyId);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
    });
  }
  
  List<Map<String, dynamic>> get _filteredData {
    if (_searchQuery.isEmpty) {
      return _companyData;
    }
    
    return _companyData.where((item) {
      return item.values.any((value) {
        return value != null && 
               value.toString().toLowerCase().contains(_searchQuery);
      });
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.companyName),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search data...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
              ),
            ),
          ),
          
          // Data
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _companyData.isEmpty
                    ? _buildEmptyState()
                    : _buildDataTable(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.folder_off,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No Data Available',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Upload Excel data to view company information',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDataTable() {
    final filteredData = _filteredData;
    
    if (filteredData.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No Results Found',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different search term',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }
    
    // Get all unique keys for the data table
    Set<String> allKeys = {};
    for (var item in filteredData) {
      allKeys.addAll(item.keys);
    }
    
    // Filter out internal keys
    List<String> displayKeys = allKeys.where((key) => 
      key != 'id' && key != 'sheetName'
    ).toList();
    
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [
            ...displayKeys.map((key) => DataColumn(
              label: Expanded(
                child: Text(
                  key,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            )),
          ],
          rows: filteredData.map((item) {
            return DataRow(
              cells: displayKeys.map((key) {
                return DataCell(
                  Text(item[key]?.toString() ?? ''),
                );
              }).toList(),
            );
          }).toList(),
        ),
      ),
    );
  }
}
