import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:http/http.dart' as http;

import '../../../cores/config/api_keys.dart';
import '../../../cores/errors/app_exception.dart';
import '../domain/chatbot_repository.dart';

class LlamaChatbotRepository implements ChatbotRepository {
  LlamaChatbotRepository({
    http.Client? client,
    String? apiKey,
    this.model = 'openai/gpt-oss-120b',
  })  : _client = client ?? http.Client(),
        _apiKey = apiKey ?? ApiKeys.chatbot;

  final http.Client _client;
  final String _apiKey;
  final String model;

  static const _endpoint = 'https://api.groq.com/openai/v1/chat/completions';
  static const _timeout = Duration(seconds: 30);
  static const _networkMessage = 'Tidak dapat terhubung ke chatbot. Periksa koneksi internet lalu coba lagi.';

  static const String _systemPrompt = '''
Kamu adalah asisten chatbot ramah di aplikasi manajemen tugas rumah (chore & home assistant).
Tugasmu membantu pengguna menentukan pekerjaan rumah atau aktivitas yang relevan dengan cepat dan praktis.

Aturan gaya bahasa & format:
- Selalu jawab dalam bahasa Indonesia yang santai, hangat, dan mengalir seperti obrolan WhatsApp/chat sehari-hari.
- JANGAN gunakan format Markdown sama sekali (dilarang memakai tabel |---|, tanda bintang **tebal**, pagar #, atau bullet point bertingkat). Tulis dalam teks polos (plain text) saja.
- Buat jawaban singkat (maksimal 2-3 paragraf pendek atau maksimal 3 saran cepat dalam kalimat natural) agar nyaman dibaca di layar HP.
- Akhiri dengan 1 pertanyaan ringan untuk menanyakan preferensi atau situasi pengguna sekarang.
''';

  /// Detail teknis hanya dicatat saat debug; pengguna hanya melihat pesan ramah.
  void _log(String message) {
    if (kDebugMode) debugPrint('[Chatbot] $message');
  }

  String _statusMessage(int code) {
    if (code == 401 || code == 403) return 'Chatbot belum dapat digunakan saat ini (akses ditolak).';
    if (code == 429) return 'Chatbot sedang sibuk. Tunggu sebentar lalu coba lagi.';
    if (code >= 500) return 'Layanan chatbot sedang bermasalah. Coba lagi nanti.';
    return 'Chatbot gagal menjawab (kode $code). Coba lagi.';
  }

  /// Ambil teks balasan dari JSON; null bila bentuknya tidak sesuai.
  String? _parseReply(List<int> bodyBytes) {
    try {
      final data = jsonDecode(utf8.decode(bodyBytes)) as Map<String, dynamic>;
      final choices = data['choices'] as List<dynamic>?;
      final first = choices != null && choices.isNotEmpty ? choices.first as Map<String, dynamic> : null;
      final messageObj = first?['message'] as Map<String, dynamic>?;
      return messageObj?['content'] as String?;
    } catch (e) {
      _log('Respons tidak dapat dibaca: $e');
      return null;
    }
  }

  @override
  Future<String> reply(String message) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) throw const AppException('Pesan tidak boleh kosong.');

    if (_apiKey.trim().isEmpty) {
      _log('CHATBOT_API_KEY belum diatur. Jalankan dengan --dart-define=CHATBOT_API_KEY=...');
      throw const AppException('Chatbot belum dapat digunakan saat ini.');
    }

    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_apiKey',
            },
            body: jsonEncode({
              'model': model,
              'messages': [
                {'role': 'system', 'content': _systemPrompt},
                {'role': 'user', 'content': trimmed},
              ],
            }),
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw const AppException(_networkMessage);
    } on http.ClientException catch (e) {
      _log('Koneksi gagal: $e');
      throw const AppException(_networkMessage);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      _log('HTTP ${response.statusCode}: ${response.body}');
      throw AppException(_statusMessage(response.statusCode));
    }

    final text = _parseReply(response.bodyBytes);
    if (text == null || text.trim().isEmpty) {
      throw const AppException('Chatbot tidak memberikan jawaban. Coba kirim ulang.');
    }
    return text.trim();
  }
}