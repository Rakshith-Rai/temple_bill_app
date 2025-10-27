import 'dart:io';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:path_provider/path_provider.dart';
import '../models/bill.dart';

class PdfService {
  Future<String> generateBillPdf(Bill bill) async {
    final pdf = pw.Document();

    final dateFormatted = DateFormat('dd-MMM-yyyy').format(bill.date);
    final amountFormatted = '₹${bill.amount.toStringAsFixed(2)}';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Column(
                children: [
                  pw.Text('SRI DURGA PARAMESHWARI TEMPLE',
                      style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 6),
                  pw.Text('(TempleBill – Seva Receipt)', style: pw.TextStyle(fontSize: 12)),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Bill No: ${bill.number}',
                      style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                  pw.Text('Date: $dateFormatted', style: pw.TextStyle(fontSize: 12)),
                ],
              ),
              pw.SizedBox(height: 12),
              pw.Divider(),
              pw.SizedBox(height: 6),
              pw.Text('Devotee Name : ${bill.devoteeName ?? ''}', style: pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 4),
              pw.Text('Phone Number  : ${bill.phoneNumber}', style: pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 8),
              pw.Text('Seva Performed: ${bill.sevaName}', style: pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 4),
              pw.Text('Amount Paid   : $amountFormatted', style: pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 4),
              pw.Text('Payment Mode  : ${bill.paymentMode}', style: pw.TextStyle(fontSize: 12)),
              pw.Spacer(),
              pw.Divider(),
              pw.SizedBox(height: 8),
              pw.Column(
                children: [
                  pw.Text('Thank you for your seva ', style: pw.TextStyle(fontSize: 12)),
                  pw.SizedBox(height: 6),
                  pw.Text('May the divine blessings of Goddess Durga be with you!', style: pw.TextStyle(fontSize: 10)),
                ],
              ),
            ],
          );
        },
      ),
    );

    // Save PDF to file
    final dir = await _getStorageFolder();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final file = File('${dir.path}/${bill.fileName}');
    await file.writeAsBytes(await pdf.save());
    return file.path;
  }

  // Application documents directory + /TempleBills
  Future<Directory> _getStorageFolder() async {
    final baseDir = await getApplicationDocumentsDirectory();
    // Use a "TempleBills" folder inside app docs
    return Directory('${baseDir.path}/TempleBills');
  }
}