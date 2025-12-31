import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

final aiProvider =
    StateNotifierProvider<AiNotifier, ChatState>((ref) {
  return AiNotifier();
});

class AiNotifier extends StateNotifier<ChatState> {
  AiNotifier() : super(ChatState(messages: [])) {
    _initGemini();
  }

  late GenerativeModel _model;

  void _initGemini() {
    final apiKey = dotenv.env['GEMINI_API_KEY'];

    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: apiKey!,
    );
  }

  Future<void> sendMessage(String text) async {
    if (text.isEmpty) return;

    state = state.copyWith(
      messages: [...state.messages, ChatMessage(text, true)],
      isLoading: true,
    );

    try {
      final response = await _model.generateContent([
        Content.text(text),
      ]);

      state = state.copyWith(
        messages: [
          ...state.messages,
          ChatMessage(response.text ?? "Tidak ada jawaban.", false),
        ],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        messages: [
          ...state.messages,
          ChatMessage("Kuota AI habis atau terjadi error.", false),
        ],
        isLoading: false,
      );
    }
  }
}

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage(this.text, this.isUser);
}

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;

  ChatState({required this.messages, this.isLoading = false});

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
