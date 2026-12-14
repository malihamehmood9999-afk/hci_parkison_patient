import 'package:flutter/material.dart';
import '../utils/theme.dart';

class SymptomSlider extends StatefulWidget {
  final String symptomName;
  final int initialValue;
  final ValueChanged<int> onChanged;
  final String? description;

  const SymptomSlider({
    super.key,
    required this.symptomName,
    required this.initialValue,
    required this.onChanged,
    this.description,
  });

  @override
  State<SymptomSlider> createState() => _SymptomSliderState();
}

class _SymptomSliderState extends State<SymptomSlider> {
  late double _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.symptomName,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _getColorForValue(_value.toInt()),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _value.toInt().toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        if (widget.description != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Text(
              widget.description!,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        Slider(
          value: _value,
          onChanged: (value) {
            setState(() {
              _value = value;
            });
            widget.onChanged(value.toInt());
          },
          min: 0,
          max: 10,
          divisions: 10,
          activeColor: _getColorForValue(_value.toInt()),
          label: _value.toInt().toString(),
        ),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Best', style: TextStyle(fontSize: 10, color: Colors.green)),
            Text('Mild', style: TextStyle(fontSize: 10, color: Colors.lightGreen)),
            Text('Moderate', style: TextStyle(fontSize: 10, color: Colors.orange)),
            Text('Severe', style: TextStyle(fontSize: 10, color: Colors.red)),
          ],
        ),
      ],
    );
  }

  Color _getColorForValue(int value) {
    if (value <= 2) return Colors.green;
    if (value <= 4) return Colors.lightGreen;
    if (value <= 6) return Colors.orange;
    if (value <= 8) return Colors.deepOrange;
    return Colors.red;
  }
}

class SymptomRatingCard extends StatefulWidget {
  final Function(Map<String, int>) onSave;

  const SymptomRatingCard({super.key, required this.onSave});

  @override
  State<SymptomRatingCard> createState() => _SymptomRatingCardState();
}

class _SymptomRatingCardState extends State<SymptomRatingCard> {
  final Map<String, int> _ratings = {
    'Tremor': 0,
    'Stiffness': 0,
    'Slow Movement': 0,
    'Balance': 0,
  };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.healing, color: AppTheme.primaryColor),
                SizedBox(width: 8),
                Text(
                  'Symptom Check',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ..._ratings.keys.map((symptom) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SymptomSlider(
                symptomName: symptom,
                initialValue: _ratings[symptom]!,
                onChanged: (value) {
                  setState(() {
                    _ratings[symptom] = value;
                  });
                },
              ),
            )),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => widget.onSave(_ratings),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                minimumSize: const Size(double.infinity, 45),
              ),
              child: const Text('Save Symptoms'),
            ),
          ],
        ),
      ),
    );
  }
}