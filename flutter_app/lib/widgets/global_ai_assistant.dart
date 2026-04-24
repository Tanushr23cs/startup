import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _kPrimary = Color(0xFF6C63FF);
const _kTeal = Color(0xFF00D4FF);
const _kSurface = Color(0xFF0A0E1A);
const _kCard = Color(0xFF131929);
const _kBorder = Color(0x10FFFFFF);

class GlobalAiAssistantOverlay extends StatefulWidget {
  final Widget child;

  const GlobalAiAssistantOverlay({super.key, required this.child});

  @override
  State<GlobalAiAssistantOverlay> createState() => _GlobalAiAssistantOverlayState();
}

class _GlobalAiAssistantOverlayState extends State<GlobalAiAssistantOverlay> with TickerProviderStateMixin {
  bool _showAiChat = false;
  bool _isTyping = false;
  final TextEditingController _aiController = TextEditingController();
  late AnimationController _floatAnimController;
  late AnimationController _typingAnimController;
  final List<Map<String, dynamic>> _messages = [
    {'text': 'Hi! I\'m InnovateMind AI. How can I help you today?', 'isUser': false},
  ];

  @override
  void initState() {
    super.initState();
    _floatAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _typingAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _floatAnimController.dispose();
    _typingAnimController.dispose();
    _aiController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _aiController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _messages.add({'text': text, 'isUser': true});
        _isTyping = true;
      });
      if (!_typingAnimController.isAnimating) {
        _typingAnimController.repeat();
      }
      final query = text;
      _aiController.clear();

      // Dummy AI response
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          setState(() {
            _messages.add({
              'text': 'Here is some information about "$query". (Dummy response)',
              'isUser': false
            });
            _isTyping = false;
          });
          _typingAnimController.stop();
        }
      });
    }
  }

  double _fabBottomOffset(BuildContext context) {
    final media = MediaQuery.of(context);
    final navOffset = media.size.width >= 600 ? 72.0 : 64.0;
    return 16 + media.padding.bottom + navOffset;
  }

  @override
  Widget build(BuildContext context) {
    final fabBottom = _fabBottomOffset(context);
    final panelBottom = fabBottom + 68;
    final isCompact = MediaQuery.of(context).size.width < 400;
    return Scaffold(
      backgroundColor: Colors.transparent, // Ensures the underlying app color shows
      body: Stack(
        children: [
          widget.child,

          // AI Chat Overlay
          Positioned(
            bottom: panelBottom,
            right: 16,
            left: isCompact ? 16 : null,
            child: IgnorePointer(
              ignoring: !_showAiChat,
              child: AnimatedOpacity(
                opacity: _showAiChat ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                child: AnimatedScale(
                  scale: _showAiChat ? 1 : 0.96,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  child: _buildAiChatPanel(),
                ),
              ),
            ),
          ),

          // Floating Button
          Positioned(
            bottom: fabBottom,
            right: 16,
            child: _buildFloatingAiButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingAiButton() {
    return AnimatedBuilder(
      animation: _floatAnimController,
      builder: (context, child) {
        final float = 4 * (_floatAnimController.value * 2 - 1);
        return Transform.translate(
          offset: Offset(0, float),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                setState(() {
                  _showAiChat = !_showAiChat;
                });
              },
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_kPrimary, _kTeal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _kTeal.withValues(alpha: _showAiChat ? 0.6 : 0.4),
                      blurRadius: _showAiChat ? 24 : 16,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  _showAiChat ? Icons.close_rounded : Icons.psychology_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAiChatPanel() {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width < 400
            ? MediaQuery.of(context).size.width - 32
            : 320,
        height: 420,
        decoration: BoxDecoration(
          color: _kCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _kBorder),
          boxShadow: [
            BoxShadow(
              color: _kPrimary.withValues(alpha: 0.2),
              blurRadius: 24,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_kPrimary, _kTeal],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.psychology_rounded,
                        color: Colors.white, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'InnovateMind AI',
                          style: GoogleFonts.syne(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: _kTeal,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Online',
                              style: TextStyle(
                                  color: Colors.white54, fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        setState(() {
                          _showAiChat = false;
                        });
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.close_rounded,
                            color: Colors.white70, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Messages
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _messages.length + (_isTyping ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_isTyping && index == _messages.length) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildTypingIndicator(),
                    );
                  }
                  final msg = _messages[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildAiMessage(msg['text'], isUser: msg['isUser']),
                  );
                },
              ),
            ),
            // Input
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _aiController,
                      onSubmitted: (_) => _sendMessage(),
                      textInputAction: TextInputAction.send,
                      decoration: InputDecoration(
                        hintText: 'Ask anything about projects, ideas, or startups...',
                        hintStyle: const TextStyle(color: Colors.white38),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                              color: Colors.white.withValues(alpha: 0.1)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                              color: Colors.white.withValues(alpha: 0.1)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide:
                              const BorderSide(color: _kPrimary, width: 1.5),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                      ),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: _sendMessage,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_kPrimary, _kTeal],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.send_rounded,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _dotOpacity(double offset) {
    final value = 0.5 + 0.5 * math.sin(2 * math.pi * (_typingAnimController.value + offset));
    return 0.3 + (0.7 * value);
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(right: 32),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(12).copyWith(
            bottomLeft: const Radius.circular(0),
            bottomRight: const Radius.circular(12),
          ),
          border: Border.all(color: _kBorder),
        ),
        child: AnimatedBuilder(
          animation: _typingAnimController,
          builder: (context, child) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Opacity(
                  opacity: _dotOpacity(0),
                  child: const _TypingDot(),
                ),
                const SizedBox(width: 4),
                Opacity(
                  opacity: _dotOpacity(0.2),
                  child: const _TypingDot(),
                ),
                const SizedBox(width: 4),
                Opacity(
                  opacity: _dotOpacity(0.4),
                  child: const _TypingDot(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAiMessage(String text, {bool isUser = false}) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: isUser
            ? const EdgeInsets.only(left: 32)
            : const EdgeInsets.only(right: 32),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isUser ? _kPrimary : _kSurface,
          borderRadius: BorderRadius.circular(12).copyWith(
            bottomLeft: isUser ? const Radius.circular(12) : const Radius.circular(0),
            bottomRight: isUser ? const Radius.circular(0) : const Radius.circular(12),
          ),
          border: isUser ? null : Border.all(color: _kBorder),
        ),
        child: Text(
          text,
          style: GoogleFonts.dmSans(
              color: Colors.white, fontSize: 13, height: 1.4),
        ),
      ),
    );
  }
}

class _TypingDot extends StatelessWidget {
  const _TypingDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: Colors.white70,
        shape: BoxShape.circle,
      ),
    );
  }
}
