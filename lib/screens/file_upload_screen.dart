import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
import '../services/excel_service.dart';

class FileUploadScreen extends StatefulWidget {
  final String companyId;
  final String companyName;

  const FileUploadScreen({
    super.key, 
    required this.companyId,
    required this.companyName,
  });

  @override
  State<FileUploadScreen> createState() => _FileUploadScreenState();
}

class _FileUploadScreenState extends State<FileUploadScreen> {
  final ExcelService _excelService = ExcelService();
  bool _isLoading = false;
  String _statusMessage = '';
  Map<String, dynamic>? _parsedData;

  Future<void> _processExcelFile() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Processing built-in data...';
      _parsedData = null;
    });

    try {
      // Process built-in files
      await _excelService.processBuiltInExcelFiles();
      
      // Get the data
      List<Map<String, dynamic>> data = await _excelService.getCompanyData(widget.companyId);
      
      setState(() {
        _isLoading = false;
        _parsedData = {
          'success': true,
          'data': data,
        };
        _statusMessage = 'Data processed successfully: ${data.length} records found';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Error: $e';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    // Automatically process the data when screen opens
    _processExcelFile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Data Processing - ${widget.companyName}'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Excel Data Processing',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Processing Excel data for ${widget.companyName}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            
            // Refresh button
            Center(
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _processExcelFile,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh Data'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Status
            if (_statusMessage.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _parsedData != null && _parsedData!['success'] 
                      ? Colors.green.shade50 
                      : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _parsedData != null && _parsedData!['success'] 
                        ? Colors.green.shade200 
                        : Colors.orange.shade200,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _parsedData != null && _parsedData!['success'] 
                              ? Icons.check_circle 
                              : Icons.info,
                          color: _parsedData != null && _parsedData!['success'] 
                              ? Colors.green 
                              : Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _statusMessage,
                            style: TextStyle(
                              color: _parsedData != null && _parsedData!['success'] 
                                  ? Colors.green.shade700 
                                  : Colors.orange.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 8.0),
                        child: LinearProgressIndicator(),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            
            // Data preview
            if (_parsedData != null && _parsedData!['success'] && _parsedData!['data'].isNotEmpty)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Data Preview',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Card(
                        elevation: 2,
                        child: ListView.builder(
                          itemCount: _parsedData!['data'].length > 10 
                              ? 10 
                              : _parsedData!['data'].length,
                          itemBuilder: (context, index) {
                            Map<String, dynamic> item = _parsedData!['data'][index];
                            return ListTile(
                              title: Text(
                                item['SiteID'] ?? item['Site ID'] ?? item.values.elementAt(1).toString(),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                item['Location'] ?? item['Address'] ?? item.values.elementAt(2).toString(),
                              ),
                              trailing: Text(
                                item['Status'] ?? item['Site Status'] ?? '',
                                style: TextStyle(
                                  color: (item['Status'] == 'Active' || item['Site Status'] == 'Active') 
                                      ? Colors.green 
                                      : Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_parsedData!['data'].length > 10)
                      Center(
                        child: Text(
                          'Showing 10 of ${_parsedData!['data'].length} records',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
