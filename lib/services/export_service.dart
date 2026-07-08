import 'dart:io';
import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_filex/open_filex.dart';
import '../models/attendance.dart';
import 'dart:convert';
import 'dart:typed_data';

// PDF generation
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';

/// Service for exporting attendance records to various formats
class ExportService {
  /// Export attendance records to CSV format
  static Future<ExportResult> exportToCSV(List<Attendance> records) async {
    try {
      // Generate CSV content
      final csvData = _generateCSVData(records);
      
      // Generate filename with timestamp
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filename = 'attendance_report_$timestamp.csv';
      
      if (kIsWeb) {
        // Web platform - trigger browser download
        return await _downloadForWeb(csvData, filename, 'text/csv');
      } else {
        // Mobile/Desktop platform - save to device storage
        return await _saveToDevice(csvData, filename);
      }
    } catch (e) {
      return ExportResult(
        success: false,
        message: 'Export failed: $e',
      );
    }
  }
  
  /// Export attendance records to JSON format
  static Future<ExportResult> exportToJSON(List<Attendance> records) async {
    try {
      // Generate JSON content
      final jsonData = _generateJSONData(records);
      
      // Generate filename with timestamp
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filename = 'attendance_report_$timestamp.json';
      
      if (kIsWeb) {
        // Web platform - trigger browser download
        return await _downloadForWeb(jsonData, filename, 'application/json');
      } else {
        // Mobile/Desktop platform - save to device storage
        return await _saveToDevice(jsonData, filename);
      }
    } catch (e) {
      return ExportResult(
        success: false,
        message: 'Export failed: $e',
      );
    }
  }

  /// Export attendance records to PDF format
  static Future<ExportResult> exportToPDF(List<Attendance> records) async {
    try {
      final pdf = pw.Document();

      // Prepare table data
      final headers = [
        'Employee Name',
        'Employee ID',
        'Date',
        'Punch In',
        'Punch Out',
        'Hours',
        'Status',
        'Punch In Location',
        'Punch Out Location',
      ];

      final data = records.map((record) => [
            record.employeeName,
            record.employeeId,
            DateFormat('yyyy-MM-dd').format(record.punchInTime),
            DateFormat('HH:mm:ss').format(record.punchInTime),
            record.punchOutTime != null
                ? DateFormat('HH:mm:ss').format(record.punchOutTime!)
                : 'N/A',
            record.hoursWorked?.toStringAsFixed(2) ?? 'N/A',
            record.status,
            record.punchInLocation,
            record.punchOutLocation ?? 'N/A',
          ]).toList();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (context) => [
            pw.Header(
              level: 0,
              child: pw.Text('Attendance Report', style: pw.TextStyle(fontSize: 18)),
            ),
            pw.Text('Generated: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())}'),
            pw.SizedBox(height: 12),
            pw.Table.fromTextArray(
              headers: headers,
              data: data,
              cellAlignment: pw.Alignment.centerLeft,
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
              cellStyle: pw.TextStyle(fontSize: 9),
            ),
          ],
        ),
      );

      final bytes = await pdf.save();

      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filename = 'attendance_report_$timestamp.pdf';

      if (kIsWeb) {
        return await _downloadForWebBytes(bytes, filename, 'application/pdf');
      } else {
        return await _saveBytesToDevice(bytes, filename);
      }
    } catch (e) {
      return ExportResult(success: false, message: 'PDF export failed: $e');
    }
  }
  
  /// Generate CSV data from attendance records
  static String _generateCSVData(List<Attendance> records) {
    List<List<dynamic>> rows = [];
    
    // Add header row
    rows.add([
      'Employee Name',
      'Employee ID',
      'Date',
      'Punch In Time',
      'Punch Out Time',
      'Hours Worked',
      'Status',
      'Punch In Location',
      'Punch Out Location',
    ]);
    
    // Add data rows
    for (var record in records) {
      rows.add([
        record.employeeName,
        record.employeeId,
        DateFormat('yyyy-MM-dd').format(record.punchInTime),
        DateFormat('HH:mm:ss').format(record.punchInTime),
        record.punchOutTime != null 
            ? DateFormat('HH:mm:ss').format(record.punchOutTime!)
            : 'N/A',
        record.hoursWorked?.toStringAsFixed(2) ?? 'N/A',
        record.status,
        record.punchInLocation,
        record.punchOutLocation ?? 'N/A',
      ]);
    }
    
    // Convert to CSV string
    return const ListToCsvConverter().convert(rows);
  }
  
  /// Generate JSON data from attendance records
  static String _generateJSONData(List<Attendance> records) {
    final data = {
      'exportDate': DateTime.now().toIso8601String(),
      'totalRecords': records.length,
      'records': records.map((record) => {
        'employeeName': record.employeeName,
        'employeeId': record.employeeId,
        'date': DateFormat('yyyy-MM-dd').format(record.punchInTime),
        'punchInTime': DateFormat('HH:mm:ss').format(record.punchInTime),
        'punchOutTime': record.punchOutTime != null 
            ? DateFormat('HH:mm:ss').format(record.punchOutTime!)
            : null,
        'hoursWorked': record.hoursWorked,
        'status': record.status,
        'punchInLocation': record.punchInLocation,
        'punchOutLocation': record.punchOutLocation,
      }).toList(),
    };
    
    // Convert to formatted JSON string
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(data);
  }
  
  /// Save file to device storage (Mobile/Desktop)
  static Future<ExportResult> _saveToDevice(String content, String filename) async {
    try {
      // Request storage permission for Android
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          // Try with manageExternalStorage for Android 11+
          final manageStatus = await Permission.manageExternalStorage.request();
          if (!manageStatus.isGranted) {
            return ExportResult(
              success: false,
              message: 'Storage permission denied',
            );
          }
        }
      }
      
      // Get appropriate directory
      Directory? directory;
      if (Platform.isAndroid) {
        // Save to Downloads folder on Android
        directory = Directory('/storage/emulated/0/Download');
        if (!await directory.exists()) {
          directory = await getExternalStorageDirectory();
        }
      } else if (Platform.isIOS) {
        // Save to app documents directory on iOS
        directory = await getApplicationDocumentsDirectory();
      } else {
        // For desktop platforms
        directory = await getDownloadsDirectory();
        directory ??= await getApplicationDocumentsDirectory();
      }
      
      if (directory == null) {
        return ExportResult(
          success: false,
          message: 'Could not access storage directory',
        );
      }
      
      // Create file and write content
      final filePath = '${directory.path}/$filename';
      final file = File(filePath);
      await file.writeAsString(content);
      
      return ExportResult(
        success: true,
        message: 'File saved successfully',
        filePath: filePath,
      );
    } catch (e) {
      return ExportResult(
        success: false,
        message: 'Failed to save file: $e',
      );
    }
  }
  
  /// Trigger file download for web platform
  static Future<ExportResult> _downloadForWeb(
    String content, 
    String filename, 
    String mimeType,
  ) async {
    try {
      // For web, we need to use dart:html which is only available on web
      // This will be handled by conditional imports in production
      // For now, return a placeholder response
      return ExportResult(
        success: false,
        message: 'Web download requires additional setup. Use dart:html for web platform.',
      );
    } catch (e) {
      return ExportResult(
        success: false,
        message: 'Web download failed: $e',
      );
    }
  }

  /// Web download placeholder for binary data (PDF)
  static Future<ExportResult> _downloadForWebBytes(
    Uint8List bytes,
    String filename,
    String mimeType,
  ) async {
    try {
      return ExportResult(
        success: false,
        message: 'Web download requires additional setup. Use dart:html for web platform to download binary files.',
      );
    } catch (e) {
      return ExportResult(
        success: false,
        message: 'Web download failed: $e',
      );
    }
  }

  /// Save binary file (bytes) to device storage
  static Future<ExportResult> _saveBytesToDevice(Uint8List bytes, String filename) async {
    try {
      // Request storage permission for Android
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          final manageStatus = await Permission.manageExternalStorage.request();
          if (!manageStatus.isGranted) {
            return ExportResult(
              success: false,
              message: 'Storage permission denied',
            );
          }
        }
      }

      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
        if (!await directory.exists()) {
          directory = await getExternalStorageDirectory();
        }
      } else if (Platform.isIOS) {
        directory = await getApplicationDocumentsDirectory();
      } else {
        directory = await getDownloadsDirectory();
        directory ??= await getApplicationDocumentsDirectory();
      }

      if (directory == null) {
        return ExportResult(
          success: false,
          message: 'Could not access storage directory',
        );
      }

      final filePath = '${directory.path}/$filename';
      final file = File(filePath);
      await file.writeAsBytes(bytes);

      return ExportResult(success: true, message: 'File saved successfully', filePath: filePath);
    } catch (e) {
      return ExportResult(success: false, message: 'Failed to save file: $e');
    }
  }
  
  /// Open the exported file with default app
  static Future<void> openFile(String filePath) async {
    try {
      await OpenFilex.open(filePath);
    } catch (e) {
      throw Exception('Could not open file: $e');
    }
  }
}

/// Result of an export operation
class ExportResult {
  final bool success;
  final String message;
  final String? filePath;
  
  ExportResult({
    required this.success,
    required this.message,
    this.filePath,
  });
}
