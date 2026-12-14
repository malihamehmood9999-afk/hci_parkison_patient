import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class FallDetectionService {
  static final FallDetectionService _instance = FallDetectionService._internal();
  factory FallDetectionService() => _instance;
  FallDetectionService._internal();

  StreamSubscription<AccelerometerEvent>? _subscription;
  bool _isListening = false;
  
  // Threshold for fall detection (G-force calculation)
  static const double fallThreshold = 25.0; 

  void startDetection(BuildContext context, String emergencyNumber) {
    if (_isListening) return;
    
    _isListening = true;
    _subscription = accelerometerEventStream().listen((AccelerometerEvent event) {
      // Calculate total acceleration magnitude
      double acceleration = event.x * event.x + event.y * event.y + event.z * event.z;
      
      if (acceleration > fallThreshold * fallThreshold) {
        if (context.mounted) {
          _handleFall(context, emergencyNumber);
        }
      }
    });
  }

  void _handleFall(BuildContext context, String phoneNumber) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Fall Detected!', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        content: const Text('Are you okay? An emergency alert will be sent in 30 seconds if you don\'t respond.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('I AM OKAY'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => _callEmergency(phoneNumber),
            child: const Text('CALL HELP NOW'),
          ),
        ],
      ),
    );
  }

  Future<void> _callEmergency(String phoneNumber) async {
    final Uri url = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  void stopDetection() {
    _subscription?.cancel();
    _isListening = false;
  }
}
