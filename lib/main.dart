import 'package:flutter/material.dart';

import 'auth/auth_manager.dart';
import 'theme_4tek.dart';
import 'screens/splash_screen.dart';
import 'utils/oauth_callback_handler.dart';

// IA
import 'ai/ai_chat_controller.dart';
import 'ai/ai_chat_fab_overlay.dart';
import 'services/ai_chat_service.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await authManager.init();
  await handleOAuthWebIfNeeded();
  runApp(const FourTekApp());
}

class FourTekApp extends StatefulWidget {
  const FourTekApp({super.key});

  @override
  State<FourTekApp> createState() => _FourTekAppState();
}

class _FourTekAppState extends State<FourTekApp> {
  late final AiChatController _ai;

  @override
  void initState() {
    super.initState();
    _ai = AiChatController(service: const AiChatService());
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '4TEK',
      debugShowCheckedModeBanner: false,
      theme: build4tekTheme(),
      navigatorKey: rootNavigatorKey, // ✅ IMPORTANT

      builder: (context, child) {
        return AiChatFabOverlay(
          controller: _ai,
          navigatorKey: rootNavigatorKey, // ✅ on passe la clé
          child: child ?? const SizedBox.shrink(),
        );
      },

      home: const SplashScreen(),
    );
  }
}
