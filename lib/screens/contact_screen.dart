import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../theme_4tek.dart';
import '../auth/auth_manager.dart';
import '../widgets/home/home_header.dart';
import '../widgets/home/home_header.dart' show openLoginDialogFromContext;

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  bool _loading = false;
  String? _error;
  String? _info;

  late VoidCallback _authListener;

  @override
  void initState() {
    super.initState();
    _fillFromUser(authManager.user);

    // si l'user se connecte après → on met à jour les champs
    _authListener = () {
      if (!mounted) return;
      _fillFromUser(authManager.user);
    };
    authManager.addListener(_authListener);
  }

  void _fillFromUser(Map<String, dynamic>? user) {
    if (user == null) return;
    final name = (user['name'] as String?)?.trim() ?? '';
    final email = user['email'] as String? ?? '';
    final phone = user['phone'] as String? ?? '';

    if (name.isNotEmpty) _fullNameCtrl.text = name;
    if (email.isNotEmpty) _emailCtrl.text = email;
    if (phone.isNotEmpty) _phoneCtrl.text = phone;
  }

  @override
  void dispose() {
    authManager.removeListener(_authListener);
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final fullName = _fullNameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final message = _messageCtrl.text.trim();

    setState(() {
      _error = null;
      _info = null;
    });

    if (message.isEmpty) {
      setState(() {
        _error = 'Merci d’écrire un message.';
      });
      return;
    }

    // 🔐 si non connecté → ouvrir le login, puis re-remplir les champs
    if (!authManager.isLoggedIn) {
      await openLoginDialogFromContext(context);
      if (!authManager.isLoggedIn) {
        // l’utilisateur a fermé sans se connecter
        return;
      }
      _fillFromUser(authManager.user);
    }

    // 🔑 récupérer le token pour l'envoyer au backend
    // ⚠️ ADAPTE CETTE LIGNE SELON TON authManager :
    //  - si tu as authManager.accessToken → utilise-le
    //  - si tu as authManager.token ou authManager.jwt → remplace ici
    final token = authManager.accessToken; // <--- À adapter si besoin

    if (token == null || token.isEmpty) {
      setState(() {
        _error = 'Session invalide, veuillez vous reconnecter.';
      });
      return;
    }

    setState(() => _loading = true);

    try {
      final uri = Uri.parse('http://4tek.tn/v1/contact');

      // headers avec Auth
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final body = jsonEncode({
        'fullName': fullName.isEmpty ? _fullNameCtrl.text.trim() : fullName,
        'email': email.isEmpty ? _emailCtrl.text.trim() : email,
        'phone': phone,
        'message': message,
        'website': '', // honeypot vide
      });

      final resp = await http.post(uri, headers: headers, body: body);

      if (!mounted) return;

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        // succès → toast + retour à l’accueil
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Message envoyé avec succès. Merci !'),
          ),
        );

        _messageCtrl.clear();

        // retour à la home
        Future.microtask(() {
          Navigator.of(context).popUntil((route) => route.isFirst);
        });
      } else {
        String msg = 'Erreur serveur';
        try {
          final bodyJson = jsonDecode(resp.body);
          msg = bodyJson['error']?.toString() ?? msg;
        } catch (_) {}
        setState(() {
          _error = msg;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            const HomeHeader(),
            const SizedBox(height: 12),
            // flèche retour + titre
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: const [
                  _BackButton(),
                  SizedBox(width: 8),
                  Text(
                    'Contact',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Dis-nous ce dont tu as besoin…',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_error != null) ...[
                          Text(
                            _error!,
                            style: const TextStyle(
                                color: AppColors.danger, fontSize: 12),
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (_info != null) ...[
                          Text(
                            _info!,
                            style: const TextStyle(
                                color: AppColors.ok, fontSize: 12),
                          ),
                          const SizedBox(height: 8),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: _ContactField(
                                label: 'Nom complet',
                                controller: _fullNameCtrl,
                                hint: 'Nom et prénom',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _ContactField(
                                label: 'Email',
                                controller: _emailCtrl,
                                hint: 'vous@exemple.tn',
                                keyboardType: TextInputType.emailAddress,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _ContactField(
                          label: 'Téléphone',
                          controller: _phoneCtrl,
                          hint: '+216 ...',
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Message',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppColors.muted),
                        ),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _messageCtrl,
                          maxLines: 6,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Dis-nous ce dont tu as besoin…',
                            hintStyle:
                            const TextStyle(color: AppColors.muted),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.04),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                  color: Colors.white.withOpacity(0.1)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                  color: Colors.white.withOpacity(0.1)),
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderRadius:
                              BorderRadius.all(Radius.circular(14)),
                              borderSide: BorderSide(
                                color: AppColors.accent,
                                width: 1.3,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: SizedBox(
                            width: 160,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding:
                                const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              onPressed: _loading ? null : _submit,
                              child: _loading
                                  ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor:
                                  AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              )
                                  : const Text(
                                'Envoyer',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(999),
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 16,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _ContactField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;

  const _ContactField({
    required this.label,
    required this.controller,
    required this.hint,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.muted),
            filled: true,
            fillColor: Colors.white.withOpacity(0.04),
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(14)),
              borderSide: BorderSide(color: AppColors.accent, width: 1.3),
            ),
          ),
        ),
      ],
    );
  }
}
