import 'package:flutter/material.dart';
import 'database_helper.dart';

class FormInputPage extends StatefulWidget {
  const FormInputPage({super.key});

  @override
  State<FormInputPage> createState() => _FormInputPageState();
}

class _FormInputPageState extends State<FormInputPage> {
  final _formKey = GlobalKey<FormState>();
  final db = DatabaseHelper.instance;

  String _lokasi = 'Stasiun A';
  final _pm25Controller = TextEditingController();
  final _pm10Controller = TextEditingController();
  final _coController = TextEditingController();
  final _co2Controller = TextEditingController();
  final _suhuController = TextEditingController();
  final _kelembabanController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _pm25Controller.dispose();
    _pm10Controller.dispose();
    _coController.dispose();
    _co2Controller.dispose();
    _suhuController.dispose();
    _kelembabanController.dispose();
    super.dispose();
  }

  Future<void> _simpanData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final now = DateTime.now();
    final timestamp =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

    await db.insertData({
      'timestamp': timestamp,
      'lokasi': _lokasi,
      'pm25': double.parse(_pm25Controller.text),
      'pm10': double.parse(_pm10Controller.text),
      'co': double.parse(_coController.text),
      'co2': double.parse(_co2Controller.text),
      'suhu': double.parse(_suhuController.text),
      'kelembaban': double.parse(_kelembabanController.text),
    });

    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data berhasil disimpan'),
          backgroundColor: Color(0xFF56AEE2),
        ),
      );
      Navigator.pop(context, true);
    }
  }

  Widget _buildField({
    required String label,
    required String hint,
    required String unit,
    required TextEditingController controller,
    required double min,
    required double max,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          suffixText: unit,
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.sensors, color: Color(0xFF56AEE2)),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '$label tidak boleh kosong';
          }
          final val = double.tryParse(value);
          if (val == null) return 'Masukkan angka yang valid';
          if (val < min || val > max) {
            return 'Nilai harus antara $min - $max';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF56AEE2), Color(0xFFB3DFF5)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        title: const Text(
          'Input Data Sensor',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F4FC), Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Lokasi Stasiun',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _lokasi,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(
                      Icons.location_on,
                      color: Color(0xFF56AEE2),
                    ),
                  ),
                  items: ['Stasiun A', 'Stasiun B', 'Stasiun C']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) => setState(() => _lokasi = val!),
                ),
                const SizedBox(height: 20),

                const Text(
                  'Data Kualitas Udara',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                _buildField(
                  label: 'PM2.5',
                  hint: 'contoh: 35.5',
                  unit: 'ug/m3',
                  controller: _pm25Controller,
                  min: 0,
                  max: 500,
                ),
                _buildField(
                  label: 'PM10',
                  hint: 'contoh: 70.0',
                  unit: 'ug/m3',
                  controller: _pm10Controller,
                  min: 0,
                  max: 500,
                ),
                _buildField(
                  label: 'CO',
                  hint: 'contoh: 500.0',
                  unit: 'ug/m3',
                  controller: _coController,
                  min: 0,
                  max: 50000,
                ),
                _buildField(
                  label: 'CO2',
                  hint: 'contoh: 400.0',
                  unit: 'ppm',
                  controller: _co2Controller,
                  min: 0,
                  max: 5000,
                ),

                const Text(
                  'Data Cuaca',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                _buildField(
                  label: 'Suhu',
                  hint: 'contoh: 30.0',
                  unit: 'C',
                  controller: _suhuController,
                  min: -10,
                  max: 60,
                ),
                _buildField(
                  label: 'Kelembaban',
                  hint: 'contoh: 65.0',
                  unit: '%',
                  controller: _kelembabanController,
                  min: 0,
                  max: 100,
                ),

                const SizedBox(height: 8),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF56AEE2),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _isSaving ? null : _simpanData,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.save),
                    label: Text(_isSaving ? 'Menyimpan...' : 'Simpan Data'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
