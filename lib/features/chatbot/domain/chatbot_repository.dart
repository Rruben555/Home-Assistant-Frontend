abstract interface class ChatbotRepository {
  Future<String> reply(String message);
}
