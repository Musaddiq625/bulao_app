import 'dart:io';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// Groq-based transcription service using Whisper-large-v3-turbo.
class GroqRepository {
  static String? _cachedApiKey;

  static const String _baseUrl =
      'https://api.groq.com/openai/v1/audio/transcriptions';

  /// Get the active cached API key.
  String get _apiKey => _cachedApiKey ?? '';

  /// Fetches the Groq API key from Firestore 'api' collection, document 'groq'.
  /// Stores it in a local static variable to keep it secure.
  static Future<void> fetchApiKey() async {
    try {
      debugPrint('Groq: Fetching API key from Firestore...');

      final doc = await FirebaseFirestore.instance
          .collection('api')
          .doc('groq')
          .get();

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        _cachedApiKey = data['apiKey'] as String?;
        if (_cachedApiKey != null && _cachedApiKey!.isNotEmpty) {
          debugPrint('Groq: API Key fetched and cached successfully.');
          return;
        }
      }

      debugPrint('Groq: No API Key found in Firestore doc.');
    } catch (e) {
      debugPrint('Groq: Error fetching API key from Firestore: $e');
    }
  }

  /// Transcribe an audio file and return the text (or null on failure).
  Future<String?> transcribe(File audioFile) async {
    try {
      // Self-healing: if the key isn't cached yet, fetch it now on demand
      if (_cachedApiKey == null || _cachedApiKey!.isEmpty) {
        debugPrint('Groq: API Key is empty at time of usage. Fetching now...');
        await fetchApiKey();
      }

      if (_apiKey.isEmpty) {
        debugPrint(
          'Groq: API Key is still empty after on-demand fetch. Cannot transcribe.',
        );
        return null;
      }

      debugPrint('Groq: Starting transcription for ${audioFile.path}');

      final uri = Uri.parse(_baseUrl);
      final request = http.MultipartRequest('POST', uri);

      // Headers
      request.headers['Authorization'] = 'Bearer $_apiKey';

      // Form fields
      request.fields['model'] = 'whisper-large-v3-turbo';
      request.fields['temperature'] = '0';
      request.fields['response_format'] = 'verbose_json';
      request.fields['prompt'] =
          'This is a multilingual conversation. The user might speak in English, Urdu, or Roman Urdu. '
          'If the user speaks in Urdu or Hindi, please transcribe it using Urdu script or Roman Urdu. '
          'Do not use Devanagari (Hindi) script. English or any other language (except Hindi) should be transcribed in input language.';

      // Attach file
      final multipartFile = await http.MultipartFile.fromPath(
        'file',
        audioFile.path,
      );
      request.files.add(multipartFile);

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final text = json['text'] as String?;
        debugPrint(
          'Groq: Transcription finished, text length: ${text?.length ?? 0}',
        );
        return text;
      } else {
        debugPrint(
          'Groq: Transcription failed with status ${response.statusCode}: ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Groq: Exception during transcription: $e');
      return null;
    }
  }
}
