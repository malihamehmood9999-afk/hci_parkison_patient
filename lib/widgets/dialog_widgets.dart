import 'package:flutter/material.dart';
import '../utils/theme.dart';

// Simple Custom Alert Dialog
class CustomAlertDialog extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onConfirm;
  final String? confirmText;
  final String? cancelText;

  const CustomAlertDialog({
    super.key,
    required this.title,
    required this.message,
    required this.onConfirm,
    this.confirmText,
    this.cancelText,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(message),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(cancelText ?? 'Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            onConfirm();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),
          child: Text(confirmText ?? 'Confirm'),
        ),
      ],
    );
  }
}

// Helper function to show dialog
void showCustomDialog({
  required BuildContext context,
  required String title,
  required String message,
  VoidCallback? onConfirm,
  String? confirmText,
  String? cancelText,
}) {
  showDialog(
    context: context,
    builder: (context) => CustomAlertDialog(
      title: title,
      message: message,
      onConfirm: onConfirm ?? () {},
      confirmText: confirmText,
      cancelText: cancelText,
    ),
  );
}

// Success Dialog
class SuccessDialog extends StatelessWidget {
  final String message;
  final VoidCallback? onOkPressed;

  const SuccessDialog({
    super.key,
    required this.message,
    this.onOkPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 60,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (onOkPressed != null) onOkPressed!();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              minimumSize: const Size(double.infinity, 45),
            ),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

// Medication Log Dialog
class MedicationLogDialog extends StatefulWidget {
  final String medicationName;
  final String dosage;

  const MedicationLogDialog({
    super.key,
    required this.medicationName,
    required this.dosage,
  });

  @override
  State<MedicationLogDialog> createState() => _MedicationLogDialogState();
}

class _MedicationLogDialogState extends State<MedicationLogDialog> {
  String? selectedOnOffStatus;
  final TextEditingController sideEffectsController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Log ${widget.medicationName}'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${widget.medicationName} ${widget.dosage}'),
            const SizedBox(height: 16),
            const Text(
              'Current ON/OFF Status',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatusOption('ON', Colors.green),
                _buildStatusOption('PARTIAL', Colors.orange),
                _buildStatusOption('OFF', Colors.red),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: sideEffectsController,
              decoration: const InputDecoration(
                labelText: 'Any side effects? (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Medication logged successfully! 💊'),
                backgroundColor: Colors.green,
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
          ),
          child: const Text('Log Medication'),
        ),
      ],
    );
  }

  Widget _buildStatusOption(String status, Color color) {
    final isSelected = selectedOnOffStatus == status;
    return ChoiceChip(
      label: Text(status),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          selectedOnOffStatus = selected ? status : null;
        });
      },
      backgroundColor: color.withValues(alpha: 0.2),
      selectedColor: color,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : color,
      ),
    );
  }
}

// Loading Dialog
class LoadingDialog extends StatelessWidget {
  final String message;

  const LoadingDialog({super.key, this.message = 'Loading...'});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
          ),
          const SizedBox(height: 16),
          Text(message),
        ],
      ),
    );
  }
}