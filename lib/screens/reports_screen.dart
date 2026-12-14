import 'package:flutter/material.dart';
import '../services/report_service.dart';
import '../utils/theme.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reports & Insights')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Icon(Icons.picture_as_pdf, size: 100, color: Colors.redAccent),
            const SizedBox(height: 24),
            const Text('Generate your monthly progress report to share with your doctor.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () => ReportService.generateWeeklyReport(),
              icon: const Icon(Icons.download),
              label: const Text('Generate Monthly PDF'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 55),
                backgroundColor: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sharing enabled in production version.')));
              },
              icon: const Icon(Icons.share),
              label: const Text('Share with Doctor'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 55)),
            ),
          ],
        ),
      ),
    );
  }
}
