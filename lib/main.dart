import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'database_helper.dart';
import 'chart_page.dart';
import 'form_input.dart';
import 'pdf_helper.dart';
import 'login_page.dart';

void main() {
  if (!kIsWeb) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AQMS Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF56AEE2),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF0F8FF),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF56AEE2),
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF56AEE2),
            foregroundColor: Colors.white,
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF56AEE2),
          foregroundColor: Colors.white,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginPage(),
        '/dashboard': (context) => const DashboardPage(),
      },
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<Map<String, dynamic>> _dataList = [];
  final db = DatabaseHelper.instance;
  String _username = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && _username.isEmpty) {
      _username = args as String;
    }
  }

  @override
  void initState() {
    super.initState();
    _insertContohData();
  }

  Future<void> _insertContohData() async {
    final existing = await db.getAllData();
    if (existing.isEmpty) {
      final contohData = [
        {
          'timestamp': '2024-02-21 08:00:00',
          'lokasi': 'Stasiun A',
          'pm25': 35.0,
          'pm10': 70.0,
          'co': 500.0,
          'co2': 400.0,
          'suhu': 29.0,
          'kelembaban': 65.0,
        },
        {
          'timestamp': '2024-02-21 09:00:00',
          'lokasi': 'Stasiun A',
          'pm25': 45.0,
          'pm10': 90.0,
          'co': 600.0,
          'co2': 450.0,
          'suhu': 30.0,
          'kelembaban': 63.0,
        },
        {
          'timestamp': '2024-02-21 10:00:00',
          'lokasi': 'Stasiun B',
          'pm25': 70.0,
          'pm10': 120.0,
          'co': 800.0,
          'co2': 500.0,
          'suhu': 31.0,
          'kelembaban': 60.0,
        },
      ];
      for (var data in contohData) {
        await db.insertData(data);
      }
    }
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await db.getAllData();
    setState(() {
      _dataList = data;
    });
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final latest = _dataList.isNotEmpty ? _dataList.first : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Air Quality Monitoring System',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF56AEE2), Color(0xFFB3DFF5)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        actions: [
          if (_username.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  _username,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Export PDF',
            onPressed: () {
              if (_dataList.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Belum ada data untuk diekspor'),
                  ),
                );
              } else {
                PdfHelper.generateAndPrint(_dataList);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Lihat Grafik',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ChartPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loadData,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F4FC), Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (latest != null) ...[
                      const Text(
                        'Data Terbaru',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Lokasi: ${latest['lokasi']} — ${latest['timestamp']}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 5.5,
                        children: [
                          SensorCard(
                            label: 'PM2.5',
                            value: '${latest['pm25']}',
                            unit: 'ug/m3',
                            nab: 65,
                          ),
                          SensorCard(
                            label: 'PM10',
                            value: '${latest['pm10']}',
                            unit: 'ug/m3',
                            nab: 150,
                          ),
                          SensorCard(
                            label: 'CO',
                            value: '${latest['co']}',
                            unit: 'ug/m3',
                            nab: 10000,
                          ),
                          SensorCard(
                            label: 'CO2',
                            value: '${latest['co2']}',
                            unit: 'ppm',
                            nab: 1000,
                          ),
                        ],
                      ),
                    ] else
                      const Center(child: CircularProgressIndicator()),

                    const SizedBox(height: 20),

                    const Text(
                      'Riwayat Data',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Expanded(
                      child: _dataList.isEmpty
                          ? const Center(child: Text('Belum ada data'))
                          : ListView.builder(
                              itemCount: _dataList.length,
                              itemBuilder: (context, index) {
                                final item = _dataList[index];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.air,
                                      color: Color(0xFF56AEE2),
                                    ),
                                    title: Text(
                                      '${item['lokasi']} — PM2.5: ${item['pm25']} ug/m3',
                                    ),
                                    subtitle: Text(
                                      'PM10: ${item['pm10']} | CO: ${item['co']} | CO2: ${item['co2']} | ${item['timestamp']}',
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              color: const Color(0xFFE8F4FC),
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
              child: const Text(
                'Developed by github.com/palmacitra',
                style: TextStyle(fontSize: 11, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FormInputPage()),
          );
          if (result == true) _loadData();
        },
        icon: const Icon(Icons.add),
        label: const Text('Input Data'),
      ),
    );
  }
}

class SensorCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final double nab;

  const SensorCard({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.nab,
  });

  @override
  Widget build(BuildContext context) {
    final val = double.tryParse(value) ?? 0;
    final isWarning = val > nab * 0.8 && val <= nab;
    final isDanger = val > nab;

    Color cardColor = const Color(0xFFE8F4FC);
    Color statusColor = const Color(0xFF56AEE2);
    String status = 'Normal';

    if (isWarning) {
      cardColor = Colors.orange[50]!;
      statusColor = Colors.orange;
      status = 'Waspada';
    }
    if (isDanger) {
      cardColor = Colors.red[50]!;
      statusColor = Colors.red;
      status = 'Bahaya';
    }

    return Card(
      color: cardColor,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  unit,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
            Row(
              children: [
                Icon(Icons.circle, size: 10, color: statusColor),
                const SizedBox(width: 4),
                Text(
                  status,
                  style: TextStyle(
                    fontSize: 12,
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  'NAB: $nab',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
