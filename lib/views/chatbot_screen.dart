
import 'dart:convert';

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
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final List<ChatMessageModel> messages = [];

  int? conversationId;
  bool isLoading = false;
  bool isLoadingHistory = false;

  static const Color primary = Color(0xFF174A6E);
  static const Color cream = Color(0xFFF7F3E9);
  static const Color gold = Color(0xFFC99543);
  static const Color lightBlue = Color(0xFFEAF1F7);

  @override
  void initState() {
    super.initState();

    if (widget.initialMessage != null &&
        widget.initialMessage!.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) sendMessage(widget.initialMessage!);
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

    setState(() => isLoading = true);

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

      setState(() => isLoading = false);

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

    setState(() => isLoadingHistory = true);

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

      setState(() => isLoadingHistory = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  // CONVERSATION HISTORY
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
              height: MediaQuery.of(context).size.height * 0.65,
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
                          color: primary,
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
                              final item = conversations[index];
                              final id =
                                  (item['id'] as num).toInt();

                              return ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: lightBlue,
                                  child: Icon(
                                    Icons.chat_bubble_outline,
                                    color: primary,
                                  ),
                                ),
                                title: Text(
                                  item['title'] ??
                                      'New conversation',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  // NEW CONVERSATION
  void startNewConversation() {
    setState(() {
      conversationId = null;
      messages.clear();
      messageController.clear();
    });
  }

  // SCROLL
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

  // SAFE JSON HELPERS
  Map<String, dynamic>? getStructuredResponse(String content) {
    try {
      final decoded = jsonDecode(content);

      if (decoded is Map<String, dynamic> &&
          decoded.containsKey('type')) {
        return decoded;
      }
    } catch (_) {
      // Older messages may contain ordinary text.
    }

    return null;
  }

  String valueOf(dynamic value, [String fallback = '']) {
    if (value == null) return fallback;
    return value.toString();
  }

  List<dynamic> listOf(dynamic value) {
    return value is List ? value : [];
  }

  // ASSISTANT RESPONSE ROUTER
  Widget buildAssistantContent(String content) {
    final data = getStructuredResponse(content);

    if (data == null) {
      return buildPlainTextCard(content);
    }

    switch (data['type']) {
      case 'itinerary':
        return buildItineraryCard(data);

      case 'packing':
        return buildPackingCard(data);

      case 'destination':
        return buildDestinationCard(data);

      case 'chat':
      default:
        return buildPlainTextCard(
          valueOf(data['text'], content),
        );
    }
  }

  // PLAIN CHAT RESPONSE
  Widget buildPlainTextCard(String content) {
    return Container(
      margin: const EdgeInsets.only(
        left: 12,
        right: 35,
        top: 6,
        bottom: 10,
      ),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9EDF1)),
      ),
      child: Text(
        content,
        style: GoogleFonts.inter(
          fontSize: 13,
          height: 1.6,
          color: const Color(0xFF263238),
        ),
      ),
    );
  }

  // SECTION HEADER
  Widget sectionHeading(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: primary, size: 19),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // INFORMATION CHIP
  Widget infoChip(IconData icon, String text) {
    if (text.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: lightBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: primary),
          const SizedBox(width: 5),
          Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: primary,
            ),
          ),
        ],
      ),
    );
  }

  // TRAVEL TIP CARD
  Widget buildTip(String tip) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lightbulb_outline,
            color: gold,
            size: 19,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              tip,
              style: GoogleFonts.inter(
                fontSize: 11,
                height: 1.5,
                color: const Color(0xFF604C2B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ITINERARY RESPONSE
  Widget buildItineraryCard(Map<String, dynamic> data) {
    final days = listOf(data['days']);

    return Container(
      margin: const EdgeInsets.only(
        left: 12,
        right: 20,
        top: 6,
        bottom: 12,
      ),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EAF0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: lightBlue,
                child: Icon(
                  Icons.luggage_rounded,
                  color: primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  valueOf(
                    data['title'],
                    'Your Travel Itinerary',
                  ),
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            valueOf(data['summary']),
            style: GoogleFonts.inter(
              fontSize: 12,
              height: 1.5,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 13),

          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              infoChip(
                Icons.location_on_outlined,
                valueOf(data['destination']),
              ),
              infoChip(
                Icons.calendar_today_outlined,
                '${valueOf(data['duration_days'])} Days',
              ),
              infoChip(
                Icons.wallet_outlined,
                valueOf(data['budget']),
              ),
              infoChip(
                Icons.people_outline,
                valueOf(data['travel_with']),
              ),
            ],
          ),

          if (days.isNotEmpty) ...[
            const SizedBox(height: 20),
            sectionHeading(
              'Your Day-by-Day Plan',
              Icons.calendar_month_rounded,
            ),

            ...days.map((day) {
              final dayData =
                  Map<String, dynamic>.from(day);

              final activities =
                  listOf(dayData['activities']);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F9FB),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFE7EDF2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: primary,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                            'DAY ${valueOf(dayData['day'])}',
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            valueOf(dayData['title']),
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: primary,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 9),

                    Text(
                      valueOf(dayData['description']),
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        height: 1.5,
                        color: Colors.black87,
                      ),
                    ),

                    if (activities.isNotEmpty) ...[
                      const SizedBox(height: 12),

                      ...activities.map((activity) {
                        final item =
                            Map<String, dynamic>.from(activity);

                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: 10,
                          ),
                          child: Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.place_outlined,
                                size: 17,
                                color: gold,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      valueOf(item['name']),
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        fontWeight:
                                            FontWeight.w700,
                                        color: primary,
                                      ),
                                    ),
                                    if (valueOf(item['time'])
                                        .isNotEmpty)
                                      Text(
                                        valueOf(item['time']),
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          color: gold,
                                        ),
                                      ),
                                    Text(
                                      valueOf(
                                        item['description'],
                                      ),
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        height: 1.4,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],

                    if (valueOf(dayData['tip']).isNotEmpty)
                      buildTip(valueOf(dayData['tip'])),
                  ],
                ),
              );
            }),
          ],

          if (listOf(data['general_tips']).isNotEmpty) ...[
            const SizedBox(height: 5),
            sectionHeading(
              'Travel Tips',
              Icons.tips_and_updates_outlined,
            ),
            ...listOf(data['general_tips']).map(
              (tip) => buildTip(valueOf(tip)),
            ),
          ],
        ],
      ),
    );
  }

  // PACKING LIST RESPONSE
  Widget buildPackingCard(Map<String, dynamic> data) {
    final categories = listOf(data['categories']);

    return Container(
      margin: const EdgeInsets.only(
        left: 12,
        right: 20,
        top: 6,
        bottom: 12,
      ),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EAF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionHeading(
            valueOf(data['title'], 'Packing Checklist'),
            Icons.backpack_outlined,
          ),

          Text(
            valueOf(data['summary']),
            style: GoogleFonts.inter(
              fontSize: 12,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 15),

          ...categories.map((category) {
            final item =
                Map<String, dynamic>.from(category);

            final items = listOf(item['items']);

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    valueOf(item['name']),
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: primary,
                    ),
                  ),
                  const SizedBox(height: 7),

                  ...items.map((packingItem) {
                    final packing =
                        Map<String, dynamic>.from(packingItem);

                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: 9,
                      ),
                      child: Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            color: Color(0xFF4C9A75),
                            size: 19,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  valueOf(packing['name']),
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  valueOf(packing['reason']),
                                  style: GoogleFonts.inter(
                                    fontSize: 10,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            );
          }),

          ...listOf(data['tips']).map(
            (tip) => buildTip(valueOf(tip)),
          ),
        ],
      ),
    );
  }

  // DESTINATION RESPONSE
  Widget buildDestinationCard(Map<String, dynamic> data) {
    final destinations = listOf(data['destinations']);

    return Container(
      margin: const EdgeInsets.only(
        left: 12,
        right: 20,
        top: 6,
        bottom: 12,
      ),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EAF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionHeading(
            valueOf(data['title'], 'Explore Nepal'),
            Icons.explore_rounded,
          ),

          Text(
            valueOf(data['summary']),
            style: GoogleFonts.inter(
              fontSize: 12,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 15),

          ...destinations.map((destination) {
            final item =
                Map<String, dynamic>.from(destination);

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F9FB),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    valueOf(item['name']),
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: primary,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    valueOf(item['description']),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),

                  if (listOf(item['highlights']).isNotEmpty) ...[
                    const SizedBox(height: 10),
                    const Text(
                      'Highlights',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: primary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: listOf(item['highlights'])
                          .map(
                            (highlight) => infoChip(
                              Icons.place_outlined,
                              valueOf(highlight),
                            ),
                          )
                          .toList(),
                    ),
                  ],

                  if (valueOf(item['best_time']).isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: infoChip(
                        Icons.calendar_month_outlined,
                        'Best time: ${valueOf(item['best_time'])}',
                      ),
                    ),
                ],
              ),
            );
          }),

          ...listOf(data['tips']).map(
            (tip) => buildTip(valueOf(tip)),
          ),
        ],
      ),
    );
  }

  // MESSAGE BUBBLE
  Widget buildMessageBubble(ChatMessageModel message) {
    if (message.isAssistant) {
      return Align(
        alignment: Alignment.centerLeft,
        child: buildAssistantContent(message.content),
      );
    }

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.symmetric(
          vertical: 6,
          horizontal: 14,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 12,
        ),
        decoration: const BoxDecoration(
          color: primary,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(17),
            topRight: Radius.circular(17),
            bottomLeft: Radius.circular(17),
            bottomRight: Radius.circular(4),
          ),
        ),
        child: Text(
          message.content,
          style: GoogleFonts.inter(
            fontSize: 13,
            height: 1.5,
            color: Colors.white,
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
          color: Colors.white,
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
                color: lightBlue,
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Icon(
                Icons.auto_awesome,
                size: 36,
                color: primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Hello, Traveller!',
              style: GoogleFonts.poppins(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: primary,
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
                  backgroundColor: Colors.white,
                  side: const BorderSide(
                    color: Color(0xFFE0E8EF),
                  ),
                  label: Text(
                    suggestion,
                    style: GoogleFonts.inter(fontSize: 10),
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
      backgroundColor: cream,

      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            const CircleAvatar(
              radius: 17,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.auto_awesome,
                color: primary,
                size: 19,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                            messages.length + (isLoading ? 1 : 0),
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

          // INPUT BAR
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
                top: BorderSide(color: Color(0xFFEAEAEA)),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization:
                          TextCapitalization.sentences,
                      enabled: true,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color:Colors.black87,
                      ),
                      cursorColor: primary,
                      decoration: InputDecoration(
                        hintText: 'Ask TravelMate anything...',
                        hintStyle: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F6F7),
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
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
                      color: primary,
                      borderRadius: BorderRadius.circular(16),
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
