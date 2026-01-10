import 'package:flutter/material.dart';
import '../theme_4tek.dart';
import 'ai_chat_sheet.dart';
import 'ai_chat_controller.dart';

class AiChatFabOverlay extends StatefulWidget {
  final Widget child;
  final AiChatController controller;
  final GlobalKey<NavigatorState> navigatorKey;

  const AiChatFabOverlay({
    super.key,
    required this.child,
    required this.controller,
    required this.navigatorKey,
  });

  @override
  State<AiChatFabOverlay> createState() => _AiChatFabOverlayState();
}

class _AiChatFabOverlayState extends State<AiChatFabOverlay> {
  bool _isChatOpen = false;

  void _openChat() {
    final navCtx = widget.navigatorKey.currentContext;
    if (navCtx == null || _isChatOpen) return;

    setState(() => _isChatOpen = true);

    showModalBottomSheet(
      context: navCtx,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AiChatSheet(controller: widget.controller),
    ).then((_) {
      if (mounted) {
        setState(() => _isChatOpen = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (!_isChatOpen)
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton(
              heroTag: 'ai_chat_fab',
              backgroundColor: AppColors.primary,
              onPressed: _openChat,
              child: const Icon(Icons.smart_toy_outlined, color: Colors.white),
            ),
          ),
      ],
    );
  }
}
