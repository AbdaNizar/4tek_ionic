import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../auth/auth_manager.dart';
import '../services/notifications_service.dart';
import 'local_notifications.dart';

class NotificationsPoller {
  NotificationsPoller._internal();

  static final NotificationsPoller _instance = NotificationsPoller._internal();
  factory NotificationsPoller() => _instance;

  final NotificationsService _service = const NotificationsService();
  Timer? _timer;

  bool _running = false;

  void start(BuildContext context) {
    if (_running) return;
    _running = true;

    // on écoute les changements de session
    authManager.addListener(() {
      _restartTimer(context);
    });

    _restartTimer(context);
  }

  void _restartTimer(BuildContext context) {
    _timer?.cancel();

    if (authManager.user == null) {
      // user pas connecté → on coupe tout
      return;
    }

    // toutes les 30s, tu peux mettre 60s si tu veux
    _timer = Timer.periodic(const Duration(seconds: 30), (_) async {
      await _checkOnce(context);
    });
  }

  Future<void> _checkOnce(BuildContext context) async {
    if (authManager.user == null) return;

    try {
      final notifs = await _service.fetchMyReady();
      if (notifs.isEmpty) return;

      for (final n in notifs) {
        final title = (n['title'] as String?) ?? 'Notification';
        final body = (n['body'] as String?) ?? '';
        final data = n['data'];

        String? payload;
        try {
          if (data != null) {
            payload = jsonEncode(data);
          }
        } catch (_) {}

        if (kIsWeb) {
          // sur web : on fait simple → SnackBar
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$title\n$body'),
                duration: const Duration(seconds: 5),
              ),
            );
          }
        } else {
          await LocalNotifications().showSimpleNotification(
            title: title,
            body: body,
            payload: payload,
          );
        }
      }
    } catch (e) {
      debugPrint('Erreur NotificationsPoller: $e');
    }
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _running = false;
  }
}
