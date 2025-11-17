
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const BMICalculatorApp());
}

class BMICalculatorApp extends StatelessWidget {
  const BMICalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BMI Calculator',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
      ),
      home: const BMIScreen(),
    );
  }
}

enum WeightUnit { kg, lb }

enum HeightUnit { m, cm, ft_in }

class BMIScreen extends StatefulWidget {
  const BMIScreen({super.key});

  @override
  State<BMIScreen> createState() => _BMIScreenState();
}

class _BMIScreenState extends State<BMIScreen> {
  final _weightController = TextEditingController();
  final _meterController = TextEditingController();
  final _cmController = TextEditingController();
  final _feetController = TextEditingController();
  final _inchController = TextEditingController();

  WeightUnit _weightUnit = WeightUnit.kg;
  HeightUnit _heightUnit = HeightUnit.cm;

  double? _bmi;
  String? _category;
  Color? _categoryColor;

  final _numberFormatter = FilteringTextInputFormatter.allow(RegExp(r'[0-9\.]'));

  @override
  void initState() {
    super.initState();
    _inchController.addListener(_handleInchCarry);
  }

  @override
  void dispose() {
    _weightController.dispose();
    _meterController.dispose();
    _cmController.dispose();
    _feetController.dispose();
    _inchController.dispose();
    super.dispose();
  }

  double poundsToKg(double lb) => lb * 0.45359237;
  double cmToMeters(double cm) => cm / 100.0;
  double feetInchToMeters(double feet, double inch) => (feet * 12.0 + inch) * 0.0254;

  void _handleInchCarry() {
    final text = _inchController.text;
    if (text.isEmpty) return;
    double? inches = double.tryParse(text);
    if (inches == null) return;

    if (inches >= 12) {
      final feetExtra = inches ~/ 12;
      final remain = inches - feetExtra * 12;
      final currentFeet = double.tryParse(_feetController.text) ?? 0.0;
      final newFeet = currentFeet + feetExtra;
      _feetController.text = newFeet.toStringAsFixed(0);
      String remainText = (remain % 1 == 0) ? remain.toStringAsFixed(0) : remain.toString();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _inchController.text = remainText;
      });
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  void _calculateBMI() {
    final weightText = _weightController.text.trim();
    if (weightText.isEmpty) {
      setState(() {
        _bmi = null;
        _category = null;
        _categoryColor = null;
      });
      _showError('Please enter weight.');
      return;
    }
    final weightVal = double.tryParse(weightText);
    if (weightVal == null) {
      _showError('Invalid weight.');
      return;
    }

    double weightKg;
    if (_weightUnit == WeightUnit.kg) {
      weightKg = weightVal;
    } else {
      weightKg = poundsToKg(weightVal);
    }

    double? heightM;
    switch (_heightUnit) {
      case HeightUnit.m:
        final t = _meterController.text.trim();
        if (t.isEmpty) {
          _showError('Please enter height in meters.');
          return;
        }
        final v = double.tryParse(t);
        if (v == null) {
          _showError('Invalid height (meters).');
          return;
        }
        heightM = v;
        break;
      case HeightUnit.cm:
        final t = _cmController.text.trim();
        if (t.isEmpty) {
          _showError('Please enter height in centimeters.');
          return;
        }
        final v = double.tryParse(t);
        if (v == null) {
          _showError('Invalid height (cm).');
          return;
        }
        heightM = cmToMeters(v);
        break;
      case HeightUnit.ft_in:
        final ftText = _feetController.text.trim();
        final inText = _inchController.text.trim();
        if (ftText.isEmpty && inText.isEmpty) {
          _showError('Please enter feet and/or inches.');
          return;
        }
        final ftVal = double.tryParse(ftText) ?? 0.0;
        final inVal = double.tryParse(inText) ?? 0.0;
        heightM = feetInchToMeters(ftVal, inVal);
        break;
    }

    if (heightM == null || heightM <= 0) {
      _showError('Height must be greater than 0.');
      return;
    }

    final bmi = weightKg / (heightM * heightM);

    String category;
    Color color;
    if (bmi < 18.5) {
      category = 'Underweight';
      color = Colors.blue;
    } else if (bmi < 25.0) {
      category = 'Normal';
      color = Colors.green;
    } else if (bmi < 30.0) {
      category = 'Overweight';
      color = Colors.orange;
    } else {
      category = 'Obese';
      color = Colors.red;
    }

    setState(() {
      _bmi = bmi;
      _category = category;
      _categoryColor = color;
    });
  }

  Widget _buildWeightInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Weight'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _weightController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [_numberFormatter],
                decoration: const InputDecoration(
                  hintText: 'Enter weight',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ToggleButtons(
              isSelected: [_weightUnit == WeightUnit.kg, _weightUnit == WeightUnit.lb],
              onPressed: (i) {
                setState(() {
                  _weightUnit = i == 0 ? WeightUnit.kg : WeightUnit.lb;
                });
              },
              children: const [Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('kg')), Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('lb'))],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeightInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Height'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: ToggleButtons(
                isSelected: [
                  _heightUnit == HeightUnit.m,
                  _heightUnit == HeightUnit.cm,
                  _heightUnit == HeightUnit.ft_in
                ],
                onPressed: (i) {
                  setState(() {
                    _heightUnit = HeightUnit.values[i];
                  });
                },
                children: const [
                  Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('m')),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('cm')),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('ft / in')),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_heightUnit == HeightUnit.m) ...[
          TextField(
            controller: _meterController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [_numberFormatter],
            decoration: const InputDecoration(
              hintText: 'Meters (e.g., 1.72)',
              border: OutlineInputBorder(),
            ),
          ),
        ] else if (_heightUnit == HeightUnit.cm) ...[
          TextField(
            controller: _cmController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [_numberFormatter],
            decoration: const InputDecoration(
              hintText: 'Centimeters (e.g., 170)',
              border: OutlineInputBorder(),
            ),
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _feetController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: false),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    hintText: 'Feet (e.g., 5)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _inchController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [_numberFormatter],
                  decoration: const InputDecoration(
                    hintText: 'Inches (e.g., 7.5)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildResultCard() {
    if (_bmi == null || _category == null || _categoryColor == null) {
      return const SizedBox.shrink();
    }

    final bmiText = _bmi!.toStringAsFixed(1);

    return Card(
      color: _categoryColor!.withOpacity(0.12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('BMI', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Text(
                    bmiText,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Chip(
                    label: Text(_category!),
                    backgroundColor: _categoryColor!.withOpacity(0.9),
                    labelStyle: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {
                // copy to clipboard or show details
                final text = 'BMI: $bmiText, Category: $_category';
                Clipboard.setData(ClipboardData(text: text));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied result to clipboard')));
              },
              icon: const Icon(Icons.copy_all),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BMI Calculator'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildWeightInput(),
            const SizedBox(height: 16),
            _buildHeightInput(),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _calculateBMI,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12.0),
                child: Text('Calculate BMI'),
              ),
            ),
            const SizedBox(height: 16),
            _buildResultCard(),
            const SizedBox(height: 24),
            const Text('Notes:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('- Accepts decimal inputs (e.g., 70.5 kg, 1.72 m, 5 ft 7.5 in).'),
            const Text('- Inches >= 12 automatically carry to feet.'),
            const Text('- No crashes on empty/invalid input; shows friendly error messages.'),
          ],
        ),
      ),
    );
  }
}
