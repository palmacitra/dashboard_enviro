import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'database_helper.dart';

class ChartPage extends StatefulWidget {
  const ChartPage({super.key});

  @override
  State<ChartPage> createState() => _ChartPageState();
}

class _ChartPageState extends State<ChartPage> {
  final db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _data = [];
  String _selectedParam = 'pm25';
  String _selectedLokasi = 'Semua';

  final Map<String, String> _paramLabels = {
    'pm25': 'PM2.5 (µg/m³)',
    'pm10': 'PM10 (µg/m³)',
    'co': 'CO (µg/m³)',
    'co2': 'CO₂ (ppm)',
    'suhu': 'Suhu (°C)',
    'kelembaban': 'Kelembaban (%)',
  };

  final Map<String, double> _nab = {
    'pm25': 65,
    'pm10': 150,
    'co': 10000,
    'co2': 1000,
    'suhu': 40,
    'kelembaban': 100,
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = _selectedLokasi == 'Semua'
        ? await db.getAllData()
        : await db.getDataByLokasi(_selectedLokasi);
    setState(() {
      _data = data.reversed.toList(); // urutkan dari lama ke baru
    });
  }

  List<FlSpot> _getSpots() {
    List<FlSpot> spots = [];
    for (int i = 0; i < _data.length; i++) {
      final val = (_data[i][_selectedParam] as num).toDouble();
      spots.add(FlSpot(i.toDouble(), val));
    }
    return spots;
  }

  double _getMaxY() {
    if (_data.isEmpty) return 100;
    final values = _data.map((e) => (e[_selectedParam] as num).toDouble());
    final max = values.reduce((a, b) => a > b ? a : b);
    return max * 1.3;
  }

  @override
  Widget build(BuildContext context) {
    final spots = _getSpots();
    final nabValue = _nab[_selectedParam] ?? 0;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green[700],
        title: const Text(
          '📈 Grafik Tren',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filter parameter dan lokasi
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedParam,
                    decoration: const InputDecoration(
                      labelText: 'Parameter',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    items: _paramLabels.entries
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      setState(() => _selectedParam = val!);
                      _loadData();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedLokasi,
                    decoration: const InputDecoration(
                      labelText: 'Lokasi',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    items: ['Semua', 'Stasiun A', 'Stasiun B', 'Stasiun C']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      setState(() => _selectedLokasi = val!);
                      _loadData();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Keterangan
            Row(
              children: [
                Container(width: 16, height: 4, color: Colors.green[700]),
                const SizedBox(width: 6),
                Text(_paramLabels[_selectedParam] ?? ''),
                const SizedBox(width: 20),
                Container(width: 16, height: 4, color: Colors.red),
                const SizedBox(width: 6),
                Text('NAB: $nabValue'),
              ],
            ),
            const SizedBox(height: 16),

            // Grafik
            Expanded(
              child: _data.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada data.\nSilakan input data terlebih dahulu.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : LineChart(
                      LineChartData(
                        minY: 0,
                        maxY: _getMaxY(),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: true,
                          getDrawingHorizontalLine: (value) =>
                              FlLine(color: Colors.grey[300]!, strokeWidth: 1),
                          getDrawingVerticalLine: (value) =>
                              FlLine(color: Colors.grey[200]!, strokeWidth: 1),
                        ),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 50,
                              getTitlesWidget: (value, meta) => Text(
                                value.toStringAsFixed(0),
                                style: const TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index < 0 || index >= _data.length) {
                                  return const Text('');
                                }
                                final timestamp =
                                    _data[index]['timestamp'] as String;
                                final time = timestamp.length >= 16
                                    ? timestamp.substring(11, 16)
                                    : '';
                                return Text(
                                  time,
                                  style: const TextStyle(fontSize: 9),
                                );
                              },
                            ),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        // Garis NAB
                        extraLinesData: ExtraLinesData(
                          horizontalLines: [
                            HorizontalLine(
                              y: nabValue,
                              color: Colors.red,
                              strokeWidth: 2,
                              dashArray: [8, 4],
                              label: HorizontalLineLabel(
                                show: true,
                                labelResolver: (line) => 'NAB',
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: Colors.green[700],
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, bar, index) =>
                                  FlDotCirclePainter(
                                    radius: 4,
                                    color: spot.y > nabValue
                                        ? Colors.red
                                        : Colors.green[700]!,
                                    strokeWidth: 2,
                                    strokeColor: Colors.white,
                                  ),
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.green[700]!.withOpacity(0.1),
                            ),
                          ),
                        ],
                        lineTouchData: LineTouchData(
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipItems: (touchedSpots) {
                              return touchedSpots.map((spot) {
                                final index = spot.x.toInt();
                                final item = _data[index];
                                return LineTooltipItem(
                                  '${item['lokasi']}\n${_paramLabels[_selectedParam]}: ${spot.y.toStringAsFixed(1)}',
                                  const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                );
                              }).toList();
                            },
                          ),
                        ),
                      ),
                    ),
            ),

            // Statistik ringkas
            if (_data.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const Text(
                'Statistik',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statBox(
                    'Min',
                    _data
                        .map((e) => (e[_selectedParam] as num).toDouble())
                        .reduce((a, b) => a < b ? a : b)
                        .toStringAsFixed(1),
                  ),
                  _statBox(
                    'Max',
                    _data
                        .map((e) => (e[_selectedParam] as num).toDouble())
                        .reduce((a, b) => a > b ? a : b)
                        .toStringAsFixed(1),
                  ),
                  _statBox(
                    'Rata-rata',
                    (_data
                                .map(
                                  (e) => (e[_selectedParam] as num).toDouble(),
                                )
                                .reduce((a, b) => a + b) /
                            _data.length)
                        .toStringAsFixed(1),
                  ),
                  _statBox('Data', '${_data.length} titik'),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statBox(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}
