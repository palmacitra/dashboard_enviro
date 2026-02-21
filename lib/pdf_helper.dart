import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfHelper {
  static Future<void> generateAndPrint(List<Map<String, dynamic>> data) async {
    final pdf = pw.Document();

    final now = DateTime.now();
    final tanggal =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'LAPORAN KUALITAS UDARA',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      'Air Quality Monitoring System (AQMS)',
                      style: const pw.TextStyle(fontSize: 11),
                    ),
                  ],
                ),
                pw.Text(
                  'Tanggal: $tanggal',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
            pw.Divider(thickness: 2),
            pw.SizedBox(height: 4),
          ],
        ),
        footer: (context) => pw.Column(
          children: [
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Developed by github.com/palmacitra',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.Text(
                  'Hal ${context.pageNumber} dari ${context.pagesCount}',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ],
            ),
          ],
        ),
        build: (context) => [
          pw.Text(
            'Ringkasan Data',
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          if (data.isNotEmpty) ...[_buildStatTable(data)],
          pw.SizedBox(height: 20),
          pw.Text(
            'Data Lengkap (${data.length} record)',
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          _buildDataTable(data),
          pw.SizedBox(height: 20),
          pw.Text(
            'Keterangan Nilai Ambang Batas (NAB)',
            style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'PM2.5: 65 ug/m3 (PP 22/2021)\n'
            'PM10: 150 ug/m3 (PP 22/2021)\n'
            'CO: 10.000 ug/m3\n'
            'CO2: 1.000 ppm',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  static pw.Widget _buildStatTable(List<Map<String, dynamic>> data) {
    final params = ['pm25', 'pm10', 'co', 'co2', 'suhu', 'kelembaban'];
    final labels = ['PM2.5', 'PM10', 'CO', 'CO2', 'Suhu', 'Kelembaban'];
    final units = ['ug/m3', 'ug/m3', 'ug/m3', 'ppm', 'C', '%'];

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400),
      columnWidths: {
        0: const pw.FlexColumnWidth(2),
        1: const pw.FlexColumnWidth(1.5),
        2: const pw.FlexColumnWidth(1.5),
        3: const pw.FlexColumnWidth(1.5),
        4: const pw.FlexColumnWidth(1),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.green700),
          children: ['Parameter', 'Min', 'Max', 'Rata-rata', 'Satuan']
              .map(
                (h) => pw.Padding(
                  padding: const pw.EdgeInsets.all(6),
                  child: pw.Text(
                    h,
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        for (int i = 0; i < params.length; i++)
          pw.TableRow(
            decoration: pw.BoxDecoration(
              color: i % 2 == 0 ? PdfColors.white : PdfColors.grey100,
            ),
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.all(6),
                child: pw.Text(
                  labels[i],
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(6),
                child: pw.Text(
                  _min(data, params[i]),
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(6),
                child: pw.Text(
                  _max(data, params[i]),
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(6),
                child: pw.Text(
                  _avg(data, params[i]),
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(6),
                child: pw.Text(
                  units[i],
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
            ],
          ),
      ],
    );
  }

  static pw.Widget _buildDataTable(List<Map<String, dynamic>> data) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400),
      columnWidths: {
        0: const pw.FlexColumnWidth(2),
        1: const pw.FlexColumnWidth(1.5),
        2: const pw.FlexColumnWidth(1),
        3: const pw.FlexColumnWidth(1),
        4: const pw.FlexColumnWidth(1),
        5: const pw.FlexColumnWidth(1),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.green700),
          children: ['Timestamp', 'Lokasi', 'PM2.5', 'PM10', 'CO', 'CO2']
              .map(
                (h) => pw.Padding(
                  padding: const pw.EdgeInsets.all(5),
                  child: pw.Text(
                    h,
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 9,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        for (int i = 0; i < data.length; i++)
          pw.TableRow(
            decoration: pw.BoxDecoration(
              color: i % 2 == 0 ? PdfColors.white : PdfColors.grey100,
            ),
            children: [
              _cell(data[i]['timestamp'] ?? '-'),
              _cell(data[i]['lokasi'] ?? '-'),
              _cell('${data[i]['pm25']}'),
              _cell('${data[i]['pm10']}'),
              _cell('${data[i]['co']}'),
              _cell('${data[i]['co2']}'),
            ],
          ),
      ],
    );
  }

  static pw.Widget _cell(String text) => pw.Padding(
    padding: const pw.EdgeInsets.all(5),
    child: pw.Text(text, style: const pw.TextStyle(fontSize: 9)),
  );

  static String _min(List<Map<String, dynamic>> data, String key) {
    final values = data.map((e) => (e[key] as num).toDouble());
    return values.reduce((a, b) => a < b ? a : b).toStringAsFixed(1);
  }

  static String _max(List<Map<String, dynamic>> data, String key) {
    final values = data.map((e) => (e[key] as num).toDouble());
    return values.reduce((a, b) => a > b ? a : b).toStringAsFixed(1);
  }

  static String _avg(List<Map<String, dynamic>> data, String key) {
    final values = data.map((e) => (e[key] as num).toDouble());
    final sum = values.reduce((a, b) => a + b);
    return (sum / data.length).toStringAsFixed(1);
  }
}
