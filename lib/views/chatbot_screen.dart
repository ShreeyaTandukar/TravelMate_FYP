
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/chatbot_service.dart';
import '../models/chat_message_model.dart';
import '../components/common/app_colors.dart';

class ChatbotScreen extends StatefulWidget {
  final String? initialMessage;

  const ChatbotScreen({
    super.key,
    this.initialMessage,
  });

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final ChatbotService chatbotService = ChatbotService();

  final TextEditingController messageController =
      TextEditingController();

  final ScrollController scrollController = ScrollController();

  final List<ChatMessageModel> messages = [];

  int? conversationId;

  bool isLoading = false;
  bool isLoadingHistory = false;

  @override
  void initState() {
    super.initState();

    if (widget.initialMessage != null &&
        widget.initialMessage!.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          sendMessage(widget.initialMessage!);
        }
      });
    }
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  // SEND MESSAGE
  Future<void> sendMessage([String? customMessage]) async {
    final message =
        (customMessage ?? messageController.text).trim();

    if (message.isEmpty || isLoading) return;

    messageController.clear();

    setState(() {
      isLoading = true;
    });

    try {
      final response = await chatbotService.sendMessage(
        message: message,
        conversationId: conversationId,
      );

      final userMessage = ChatMessageModel.fromJson(
        Map<String, dynamic>.from(response['user_message']),
      );

      final assistantMessage = ChatMessageModel.fromJson(
        Map<String, dynamic>.from(response['assistant_message']),
      );

      if (!mounted) return;

      setState(() {
        conversationId =
            (response['conversation_id'] as num).toInt();

        messages.add(userMessage);
        messages.add(assistantMessage);

        isLoading = false;
      });

      scrollToBottom();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  // LOAD PREVIOUS CONVERSATION
  Future<void> loadConversation(int id) async {
    if (isLoadingHistory) return;

    setState(() {
      isLoadingHistory = true;
    });

    try {
      final response =
          await chatbotService.getConversationHistory(id);

      final loadedMessages =
          (response['messages'] as List<dynamic>)
              .map(
                (message) => ChatMessageModel.fromJson(
                  Map<String, dynamic>.from(message),
                ),
              )
              .toList();

      if (!mounted) return;

      setState(() {
        conversationId = id;

        messages
          ..clear()
          ..addAll(loadedMessages);

        isLoadingHistory = false;
      });

      scrollToBottom();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingHistory = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  // SHOW CONVERSATION HISTORY
  Future<void> showConversationHistory() async {
    try {
      final conversations =
          await chatbotService.getConversation();

      if (!mounted) return;

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(22),
          ),
        ),
        builder: (context) {
          return SafeArea(
            child: SizedBox(
              height:
                  MediaQuery.of(context).size.height * 0.65,
              child: Column(
                children: [
                  const SizedBox(height: 15),

                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.history_rounded,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Previous Conversations',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: conversations.isEmpty
                        ? const Center(
                            child: Text(
                              'No previous conversations yet.',
                            ),
                          )
                        : ListView.builder(
                            itemCount: conversations.length,
                            itemBuilder: (context, index) {
                              final item =
                                  conversations[index];

                              final id =
                                  (item['id'] as num).toInt();

                              return ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor:
                                      Color(0xFFEAF0F6),
                                  child: Icon(
                                    Icons.chat_bubble_outline,
                                    color: AppColors.primary,
                                  ),
                                ),

                                title: Text(
                                  item['title'] ??
                                      'New conversation',
                                  maxLines: 1,
                                  overflow:
                                      TextOverflow.ellipsis,
                                ),

                                subtitle: Text(
                                  item['updated_at'] ?? '',
                                  maxLines: 1,
                                ),

                                onTap: () {
                                  Navigator.pop(context);
                                  loadConversation(id);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  // START NEW CONVERSATION
  void startNewConversation() {
    setState(() {
      conversationId = null;
      messages.clear();
      messageController.clear();
    });
  }

  // SCROLL TO BOTTOM
  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // MESSAGE BUBBLE
  Widget buildMessageBubble(ChatMessageModel message) {
    final isUser = message.isUser;

    return Align(
      alignment:
          isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth:
              MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.symmetric(
          vertical: 6,
          horizontal: 14,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: isUser
              ? AppColors.primary
              : const Color(0xFFF0F3F6),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(17),
            topRight: const Radius.circular(17),
            bottomLeft:
                Radius.circular(isUser ? 17 : 4),
            bottomRight:
                Radius.circular(isUser ? 4 : 17),
          ),
        ),
        child: Text(
          message.content,
          style: GoogleFonts.inter(
            fontSize: 13,
            height: 1.5,
            color: isUser
                ? Colors.white
                : const Color(0xFF263238),
          ),
        ),
      ),
    );
  }

  // TYPING INDICATOR
  Widget buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F3F6),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          'TravelMate AI is thinking...',
          style: GoogleFonts.inter(
            fontSize: 11,
            color: Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  // WELCOME SCREEN
  Widget buildWelcomeScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 75,
              width: 75,
              decoration: BoxDecoration(
                color: const Color(0xFFE5ECF3),
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Icon(
                Icons.auto_awesome,
                size: 36,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Hello, Traveller!',
              style: GoogleFonts.poppins(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Ask me anything about travelling in Nepal. '
              'I can help you plan itineraries, packing lists, '
              'destinations and more.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12,
                height: 1.6,
                color: Colors.grey.shade700,
              ),
            ),

            const SizedBox(height: 22),

            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                'Plan a trip to Pokhara',
                'What should I pack?',
                'Best places in Nepal',
              ].map((suggestion) {
                return ActionChip(
                  label: Text(
                    suggestion,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                    ),
                  ),
                  onPressed: isLoading
                      ? null
                      : () => sendMessage(suggestion),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3E9),

      // APP BAR
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,

        title: Row(
          children: [
            const CircleAvatar(
              radius: 17,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.auto_awesome,
                color: AppColors.primary,
                size: 19,
              ),
            ),

            const SizedBox(width: 10),

            Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'TravelMate AI',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),

                Text(
                  'Your Nepal travel companion',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ],
        ),

        actions: [
          IconButton(
            tooltip: 'Previous conversations',
            onPressed: showConversationHistory,
            icon: const Icon(Icons.history_rounded),
          ),

          IconButton(
            tooltip: 'New conversation',
            onPressed: startNewConversation,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),

      // BODY
      body: Column(
        children: [
          Expanded(
            child: isLoadingHistory
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : messages.isEmpty
                    ? buildWelcomeScreen()
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.only(
                          top: 12,
                          bottom: 12,
                        ),
                        itemCount:
                            messages.length +
                                (isLoading ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == messages.length) {
                            return buildTypingIndicator();
                          }

                          return buildMessageBubble(
                            messages[index],
                          );
                        },
                      ),
          ),

          // MESSAGE INPUT
          Container(
            padding: const EdgeInsets.fromLTRB(
              14,
              10,
              14,
              18,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(
                  color: Color(0xFFEAEAEA),
                ),
              ),
            ),

            child: SafeArea(
              top: false,
              child: Row(
                crossAxisAlignment:
                    CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization:
                          TextCapitalization.sentences,
                      enabled: !isLoading,
                      decoration: InputDecoration(
                        hintText:
                            'Ask TravelMate anything...',
                        hintStyle: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                        filled: true,
                        fillColor:
                            const Color(0xFFF5F6F7),
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => sendMessage(),
                    ),
                  ),

                  const SizedBox(width: 9),

                  Container(
                    height: 47,
                    width: 47,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius:
                          BorderRadius.circular(16),
                    ),
                    child: IconButton(
                      onPressed: isLoading
                          ? null
                          : () => sendMessage(),
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
