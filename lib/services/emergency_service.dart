import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class EmergencyService {
  static Future<void> triggerRescue(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final contact = prefs.getString('p_caregiver') ?? '';
    final patientName = prefs.getString('p_name') ?? 'A LevoMove Patient';
    
    if (contact.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No emergency contact found. Please add one in Profile.')),
        );
      }
      return;
    }

    // Prepare SOS message
    final String message = "EMERGENCY! I need rescue. I am feeling very unwell. - Sent from $patientName's LevoMove App.";
    
    // Check if contact is a number
    bool isNumeric = double.tryParse(contact.replaceAll(RegExp(r'[^0-9]'), '')) != null;

    if (isNumeric) {
      final Uri smsUri = Uri.parse('sms:$contact?body=${Uri.encodeComponent(message)}');
      final Uri telUri = Uri.parse('tel:$contact');

      // Show dialog to choose between Call or SMS
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('RESCUE ALERT', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            content: Text('Do you want to Call or SMS your caregiver ($contact)?'),
            actions: [
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  if (await canLaunchUrl(smsUri)) await launchUrl(smsUri);
                },
                child: const Text('SEND SMS'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () async {
                  Navigator.pop(context);
                  if (await canLaunchUrl(telUri)) await launchUrl(telUri);
                },
                child: const Text('CALL NOW'),
              ),
            ],
          ),
        );
      }
    } else {
      // If contact is just a name, send via share sheet or show error
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a valid phone number in Profile Settings.')),
        );
      }
    }
  }
}
