import 'dart:io';
import 'dart:async';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';

class ExcelService {
  // Temporary local storage for companies (will be replaced by Firebase)
  final Map<String, Map<String, dynamic>> _companies = {};
  final Map<String, List<Map<String, dynamic>>> _companyData = {};
  
  // Parse Excel file and return data
  Future<Map<String, dynamic>> parseExcelFile(File file, String companyId) async {
    try {
      // Read Excel file
      var bytes = file.readAsBytesSync();
      var excel = Excel.decodeBytes(bytes);

      List<Map<String, dynamic>> allData = [];
      Map<String, List<String>> headers = {};

      // Process each sheet
      for (var sheetName in excel.tables.keys) {
        var sheet = excel.tables[sheetName];
        if (sheet == null || sheet.rows.isEmpty) continue;

        // Extract headers (first row)
        List<String> sheetHeaders = [];
        var headerRow = sheet.rows[0];
        
        for (var cell in headerRow) {
          if (cell?.value != null) {
            sheetHeaders.add(cell!.value.toString());
          }
        }
        
        headers[sheetName] = sheetHeaders;

        // Process data rows
        for (int i = 1; i < sheet.rows.length; i++) {
          var row = sheet.rows[i];
          Map<String, dynamic> rowData = {
            'sheetName': sheetName,
          };

          for (int j = 0; j < sheetHeaders.length && j < row.length; j++) {
            if (row[j]?.value != null) {
              rowData[sheetHeaders[j]] = row[j]!.value.toString();
            }
          }

          if (rowData.length > 1) { // Only add if there's actual data (more than just sheetName)
            allData.add(rowData);
          }
        }
      }

      // Store data in memory (temporary solution until Firebase is set up)
      _companyData[companyId] = allData;
      
      // Save the file locally (for persistence between app sessions)
      try {
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = 'company_${companyId}_${DateTime.now().millisecondsSinceEpoch}.xlsx';
        final savedFile = await file.copy('${appDir.path}/$fileName');
        
        // Update company with file info
        if (_companies.containsKey(companyId)) {
          _companies[companyId]!['lastUploadedFile'] = savedFile.path;
          _companies[companyId]!['lastUploadedAt'] = DateTime.now().toIso8601String();
          _companies[companyId]!['recordCount'] = allData.length;
        }
      } catch (e) {
        print('Error saving file locally: $e');
        // Continue anyway, as the data is already in memory
      }

      return {
        'success': true,
        'headers': headers,
        'data': allData,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error parsing Excel file: $e',
      };
    }
  }

  // Get all company data
  Future<List<Map<String, dynamic>>> getCompanyData(String companyId) async {
    // Return data from memory (temporary solution)
    return _companyData[companyId] ?? [];
  }
  
  // Get all companies
  Future<List<Map<String, dynamic>>> getAllCompanies() async {
    // Return companies from memory (temporary solution)
    return _companies.entries.map((entry) => {
      'id': entry.key,
      ...entry.value,
    }).toList();
  }
  
  // Create new company
  Future<Map<String, dynamic>> createCompany(String name, String description) async {
    try {
      String id = 'company_${DateTime.now().millisecondsSinceEpoch}';
      
      _companies[id] = {
        'name': name,
        'description': description,
        'createdAt': DateTime.now().toIso8601String(),
      };
      
      return {
        'success': true,
        'companyId': id,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error creating company: $e',
      };
    }
  }
  
  // Demo data for testing
  Future<void> addDemoData() async {
    // Add demo companies if none exist
    if (_companies.isEmpty) {
      await createCompany('SSL Corp', 'SSL Corporation data for cell sites');
      await createCompany('Ufone', 'Ufone telecom data for sites');
      
      // Add some demo data
      String companyId1 = _companies.keys.first;
      _companyData[companyId1] = [
        {
          'sheetName': 'Sheet1',
          'SiteID': 'SL001',
          'Location': 'Karachi',
          'Status': 'Active',
          'LastUpdated': '2025-08-15',
        },
        {
          'sheetName': 'Sheet1',
          'SiteID': 'SL002',
          'Location': 'Lahore',
          'Status': 'Maintenance',
          'LastUpdated': '2025-08-10',
        },
      ];
    }
  }
  
  // Process data from built-in Excel files
  Future<void> processBuiltInExcelFiles() async {
    try {
      // First ensure we have companies
      if (_companies.isEmpty) {
        await addDemoData();
      }
      
      // Get the application directory to save files
      // Note: We would need to copy files from assets to this directory
      await getApplicationDocumentsDirectory();
      
      // Process SSL Excel file
      String sslCompanyId = '';
      for (var entry in _companies.entries) {
        if (entry.value['name'] == 'SSL Corp') {
          sslCompanyId = entry.key;
          break;
        }
      }
      
      // Process Ufone Excel file
      String ufoneCompanyId = '';
      for (var entry in _companies.entries) {
        if (entry.value['name'] == 'Ufone') {
          ufoneCompanyId = entry.key;
          break;
        }
      }
      
      // Note: At this point we would need to copy the Excel files from assets to 
      // a temporary location to read them. Since we don't have direct access to the 
      // Excel files, we'll just add more sample data.
      
      if (sslCompanyId.isNotEmpty) {
        _companyData[sslCompanyId] = [
          {
            'sheetName': 'Sheet1',
            'Site ID': 'SSL001',
            'Location': 'Karachi Central',
            'Address': 'Block 7, Gulshan-e-Iqbal',
            'Status': 'Active',
            'Last Maintenance': '2025-07-10',
            'Signal Strength': 'Excellent',
          },
          {
            'sheetName': 'Sheet1',
            'Site ID': 'SSL002',
            'Location': 'Lahore Downtown',
            'Address': 'Johar Town, Phase 2',
            'Status': 'Active',
            'Last Maintenance': '2025-07-15',
            'Signal Strength': 'Good',
          },
          {
            'sheetName': 'Sheet1',
            'Site ID': 'SSL003',
            'Location': 'Islamabad North',
            'Address': 'F-10 Markaz',
            'Status': 'Maintenance',
            'Last Maintenance': '2025-08-01',
            'Signal Strength': 'Fair',
          },
          {
            'sheetName': 'Sheet1',
            'Site ID': 'SSL004',
            'Location': 'Multan',
            'Address': 'Gulgasht Colony',
            'Status': 'Active',
            'Last Maintenance': '2025-06-28',
            'Signal Strength': 'Excellent',
          },
          {
            'sheetName': 'Sheet1',
            'Site ID': 'SSL005',
            'Location': 'Peshawar',
            'Address': 'University Road',
            'Status': 'Inactive',
            'Last Maintenance': '2025-05-20',
            'Signal Strength': 'Poor',
          },
        ];
      }
      
      if (ufoneCompanyId.isNotEmpty) {
        _companyData[ufoneCompanyId] = [
          {
            'sheetName': 'Sites',
            'SiteID': 'UF101',
            'Location': 'Karachi South',
            'Site Type': '4G Tower',
            'Status': 'Active',
            'Installation Date': '2024-01-15',
            'Coverage Radius': '5 km',
          },
          {
            'sheetName': 'Sites',
            'SiteID': 'UF102',
            'Location': 'Lahore East',
            'Site Type': '5G Tower',
            'Status': 'Testing',
            'Installation Date': '2025-06-01',
            'Coverage Radius': '3 km',
          },
          {
            'sheetName': 'Sites',
            'SiteID': 'UF103',
            'Location': 'Faisalabad',
            'Site Type': '4G Tower',
            'Status': 'Active',
            'Installation Date': '2024-03-22',
            'Coverage Radius': '4 km',
          },
          {
            'sheetName': 'Sites',
            'SiteID': 'UF104',
            'Location': 'Rawalpindi',
            'Site Type': '3G/4G Tower',
            'Status': 'Active',
            'Installation Date': '2023-11-10',
            'Coverage Radius': '6 km',
          },
          {
            'sheetName': 'Sites',
            'SiteID': 'UF105',
            'Location': 'Quetta',
            'Site Type': '4G Tower',
            'Status': 'Maintenance',
            'Installation Date': '2024-02-18',
            'Coverage Radius': '5 km',
          },
          {
            'sheetName': 'Sites',
            'SiteID': 'UF106',
            'Location': 'Sialkot',
            'Site Type': '4G Tower',
            'Status': 'Active',
            'Installation Date': '2024-05-07',
            'Coverage Radius': '4 km',
          },
        ];
      }
    } catch (e) {
      print('Error processing built-in Excel files: $e');
    }
  }
}
