import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/foundation.dart';
import '../utils/constants.dart';

class AIService {
  static final AIService _instance = AIService._internal();
  factory AIService() => _instance;
  AIService._internal();

  // Note: In a production app, never hardcode API keys. 
  // Use environment variables or a backend proxy.
  static const String _apiKey = AppConstants.geminiApiKey;
  
  GenerativeModel? _model;
  ChatSession? _chat;

  void initialize() {
    if (_apiKey == 'YOUR_GEMINI_API_KEY_HERE') {
      debugPrint('AI Service: Please provide a valid Gemini API Key.');
      return;
    }
    
    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        topK: 40,
        topP: 0.95,
        maxOutputTokens: 1024,
      ),
      systemInstruction: Content.system('''
        You are LevoMove AI, a specialized assistant for Parkinson's disease patients. 
        Your goal is to help them manage their symptoms, understand their medication (like Levodopa), 
        and provide encouragement for their exercises.
        
        Guidelines:
        1. Always be empathetic, patient, and clear. 
        2. Use simple language as many users are elderly.
        3. Never provide medical diagnosis. If asked about severe symptoms, always advise contacting their neurologist.
        4. Focus on "ON/OFF" periods, gait training, and motor exercises.
        5. Keep responses concise.
      '''),
    );
    
    _chat = _model!.startChat();
  }

  Future<String> sendMessage(String message) async {
    if (_model == null || _chat == null) {
      return "I'm currently in 'Offline Mode'. To enable my full brain, please add a valid Gemini API Key in the settings.";
    }

    try {
      final response = await _chat!.sendMessage(Content.text(message));
      return response.text ?? "I'm not sure how to respond to that. Can you try again?";
    } catch (e) {
      debugPrint('AI Error: $e');
      return "I'in having a little trouble connecting right now. Let's try again in a moment.";
    }
  }
}
