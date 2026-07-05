import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../../providers/measurement_provider.dart';
import '../../core/app_theme.dart';
import '../../models/body_measurement.dart';
import '../../core/body_fat_calculator.dart';

class BodyMetricsScreen extends StatefulWidget {
  const BodyMetricsScreen({super.key});

  @override
  State<BodyMetricsScreen> createState() => _BodyMetricsScreenState();
}

class _BodyMetricsScreenState extends State<BodyMetricsScreen> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _neckController = TextEditingController();
  final TextEditingController _waistController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _bodyFatController = TextEditingController();

  bool _isMale = true;
  bool _isManualBodyFat = false;

  @override
  void initState() {
    super.initState();
    _weightController.addListener(_onInputChanged);
    _neckController.addListener(_onInputChanged);
    _waistController.addListener(_onInputChanged);
    _heightController.addListener(_onInputChanged);
  }

  void _onInputChanged() {
    if (!_isManualBodyFat) {
      final w = double.tryParse(_weightController.text);
      final n = double.tryParse(_neckController.text);
      final waistText = _waistController.text;
      final wVal = double.tryParse(waistText);
      final h = double.tryParse(_heightController.text);

      if (w != null && n != null && wVal != null && h != null) {
        final bf = BodyFatCalculator.calculate(
          isMale: _isMale,
          height: h,
          neck: n,
          waist: wVal,
        );
        _bodyFatController.text = bf.toStringAsFixed(1);
      }
    }
  }

  Future<void> _saveMetrics() async {
    final weight = double.tryParse(_weightController.text);
    final bodyFat = double.tryParse(_bodyFatController.text);

    if (weight == null || bodyFat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter weight and body fat %')),
      );
      return;
    }

    final measurement = BodyMeasurement(
      weight: weight,
      neck: double.tryParse(_neckController.text),
      waist: double.tryParse(_waistController.text),
      height: double.tryParse(_heightController.text),
      bodyFat: bodyFat,
      date: DateTime.now(),
      isManualBodyFat: _isManualBodyFat,
    );

    await context.read<MeasurementProvider>().addMeasurement(measurement);
    HapticFeedback.lightImpact();
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _neckController.dispose();
    _waistController.dispose();
    _heightController.dispose();
    _bodyFatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        title: const Text('BODY METRICS'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGenderSwitch(),
            const SizedBox(height: 24),
            Column(
              children: [
                _buildInputField('WEIGHT (KG)', _weightController, Icons.monitor_weight_outlined),
                _buildInputField('HEIGHT (CM)', _heightController, Icons.height),
                _buildInputField('NECK (CM)', _neckController, Icons.accessibility_new),
                _buildInputField('WAIST (CM)', _waistController, Icons.straighten),
              ],
            ),
            const SizedBox(height: 24),
            _buildBodyFatSection(),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _saveMetrics,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 54),
                backgroundColor: AppTheme.primary,
              ),
              child: const Text(
                'SAVE ENTRY',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderSwitch() {
    return Row(
      children: [
        _genderButton('MALE', _isMale, () => setState(() { _isMale = true; _onInputChanged(); })),
        const SizedBox(width: 12),
        _genderButton('FEMALE', !_isMale, () => setState(() { _isMale = false; _onInputChanged(); })),
      ],
    );
  }

  Widget _genderButton(String label, bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primary : AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? AppTheme.primary : AppTheme.border),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textSecondary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: AppTheme.textPrimary),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppTheme.primary, size: 20),
              filled: true,
              fillColor: AppTheme.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.border)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.primary, width: 1)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyFatSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _isManualBodyFat ? AppTheme.primary : AppTheme.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('BODY FAT %', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              Row(
                children: [
                  const Text('MANUAL OVERRIDE', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10, letterSpacing: 0.5)),
                  Switch(
                    value: _isManualBodyFat,
                    onChanged: (val) => setState(() => _isManualBodyFat = val),
                    activeColor: AppTheme.primary,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bodyFatController,
            enabled: _isManualBodyFat,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.primary),
            decoration: const InputDecoration(
              suffixText: '%',
              suffixStyle: TextStyle(fontSize: 18, color: AppTheme.primary, fontWeight: FontWeight.bold),
              border: InputBorder.none,
              hintText: '00.0',
            ),
          ),
          if (!_isManualBodyFat)
            const Text(
              'ESTIMATED VIA U.S. NAVY METHOD',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 8, letterSpacing: 1),
            ),
        ],
      ),
    );
  }
}
