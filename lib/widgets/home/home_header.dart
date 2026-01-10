import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../theme_4tek.dart';
import 'package:flutter/foundation.dart';

import '../../models/product_summary.dart';
import '../../screens/contact_screen.dart';
import '../../screens/new_arrivals_screen.dart';
import '../../screens/orders_list_screen.dart';
import '../../screens/product_detail_screen.dart';
import '../../screens/promotions_screen.dart';
import '../../screens/sub_category_products_screen.dart';
import '../../services/recaptcha_service.dart';
import '../../services/search_service.dart';
import '../../models/search_result.dart';
import '../../screens/search_results_screen.dart';
import '../../services/auth_service.dart';
import '../../auth/auth_manager.dart';
import '../../cart/cart_manager.dart';
import '../../screens/category_sub_categories_screen.dart';
import '../cart/cart_icon_button.dart';
import '../../services/category_service.dart';
import '../../services/sub_category_service.dart';
import '../../models/category_summary.dart';
import '../../models/sub_category_summary.dart';

import 'search_overlay.dart';
// === AVATAR GLOBAL (image ou initiale colorée) ==========================

Widget buildUserAvatar(Map<String, dynamic>? user, {double size = 30}) {
  // Pas de user → simple icône générique
  if (user == null) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.06),
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.person, color: Colors.white, size: 16),
    );
  }

  final name = (user['name'] as String?)?.trim();
  final email = user['email'] as String?;
  final avatar = user['avatar'] as String?;

  final base = (name != null && name.isNotEmpty)
      ? name
      : (email ?? 'Utilisateur');
  final trimmed = base.trim();
  final initial = trimmed.isNotEmpty ? trimmed[0].toUpperCase() : '?';

  // S'il y a une URL d'avatar => on l'affiche
  if (avatar != null && avatar.trim().isNotEmpty) {
    final url = avatar.startsWith('http')
        ? avatar
        : 'http://192.168.1.10:3000${avatar.startsWith('/') ? avatar : '/$avatar'}';

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.06),
      ),
      child: ClipOval(
        child: Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Center(
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Sinon → cercle coloré avec l'initiale
  final bgColor = _avatarColorFromString(base);

  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: bgColor),
    alignment: Alignment.center,
    child: Text(
      initial,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 14,
      ),
    ),
  );
}

Color _avatarColorFromString(String seed) {
  const palette = <Color>[
    Color(0xFF0EA5E9), // bleu
    Color(0xFF6366F1), // indigo
    Color(0xFFF97316), // orange
    Color(0xFF22C55E), // vert
    Color(0xFFE11D48), // rose
    Color(0xFFFACC15), // jaune
  ];

  final sum = seed.codeUnits.fold<int>(0, (prev, c) => prev + c);
  return palette[sum % palette.length];
}

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [SizedBox(height: 8), _MainTopBar()],
        ),
      ),
    );
  }
}

class _MainTopBar extends StatefulWidget {
  const _MainTopBar();

  @override
  State<_MainTopBar> createState() => _MainTopBarState();
}

class _MainTopBarState extends State<_MainTopBar> {
  final _controller = TextEditingController();
  final _search = SearchService();

  bool isTyping = false;
  List<SearchResult> results = [];
  OverlayEntry? _searchOverlayEntry;
  final GlobalKey _searchFieldKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // au cas où l'user est déjà loggé, on tente de charger le panier
    cartManager.loadIfNeeded();
  }

  @override
  void dispose() {
    _removeOverlay();
    _controller.dispose();
    super.dispose();
  }

  // ================== SEARCH ==================
  void _showOrUpdateOverlay() {
    if (!isTyping || results.isEmpty) {
      _removeOverlay();
      return;
    }

    if (_searchOverlayEntry == null) {
      _searchOverlayEntry = _buildSearchOverlay();
      Overlay.of(context).insert(_searchOverlayEntry!);
    } else {
      _searchOverlayEntry!.markNeedsBuild();
    }
  }

  void _removeOverlay() {
    _searchOverlayEntry?.remove();
    _searchOverlayEntry = null;
  }

  void _onSearchChanged(String text) async {
    if (text.isEmpty) {
      setState(() {
        isTyping = false;
        results = [];
      });
      _removeOverlay();
      return;
    }

    setState(() => isTyping = true);

    try {
      final data = await _search.suggest(text);
      if (!mounted) return;

      setState(() {
        results = data
            .map((e) => SearchResult.fromJson(e as Map<String, dynamic>))
            .toList();
      });

      _showOrUpdateOverlay();
    } catch (e) {
      debugPrint('Erreur search: $e');
    }
  }

  OverlayEntry _buildSearchOverlay() {
    final fieldContext = _searchFieldKey.currentContext;
    if (fieldContext == null) {
      return OverlayEntry(builder: (_) => const SizedBox.shrink());
    }

    final renderObject = fieldContext.findRenderObject();
    if (renderObject is! RenderBox) {
      return OverlayEntry(builder: (_) => const SizedBox.shrink());
    }

    final box = renderObject;
    final offset = box.localToGlobal(Offset.zero);
    final size = box.size;

    final double left = offset.dx;
    final double top = offset.dy + size.height;
    final double width = size.width;

    return OverlayEntry(
      builder: (overlayContext) {
        return Positioned(
          left: left,
          top: top,
          width: width,
          child: Material(
            color: Colors.transparent,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(overlayContext).size.height * 0.5,
              ),
              child: SearchOverlay(
                key: ValueKey(results.length),
                results: results,
                onSelect: (item) {
                  debugPrint('Tap overlay item: ${item.id} - ${item.name}');

                  final product = ProductSummary(
                    id: item.id,
                    name: item.name,
                    imageUrl: item.imageUrl,
                    price: 0,
                    oldPrice: null,
                    currency: 'TND',
                    isNew: false,
                    ratingAvg: 0,
                    ratingCount: 0,
                  );

                  setState(() {
                    isTyping = false;
                    results = [];
                    _controller.text = item.name;
                  });
                  _removeOverlay();

                  _openProductFromOverlay(product);
                },
              ),
            ),
          ),
        );
      },
    );
  }

  void _openFullResults() {
    final q = _controller.text.trim();
    if (q.isEmpty) return;

    setState(() {
      isTyping = false;
      results = [];
    });
    _removeOverlay();

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SearchResultsScreen(initialQuery: q)),
    );
  }

  void _openProductFromOverlay(ProductSummary product) {
    debugPrint('Ouvre détail produit: ${product.id} - ${product.name}');

    _removeOverlay();
    setState(() {
      isTyping = false;
      results = [];
    });

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductDetailScreen(summary: product)),
    );
  }

  // ================== LOGIN / REGISTER ==================

  void _openLoginDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          child: _LoginDialog(
            onGoToRegister: () {
              Navigator.of(dialogCtx).pop();
              _openRegisterDialog();
            },
          ),
        );
      },
    );
  }

  void _openRegisterDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          child: _RegisterDialog(
            onGoToLogin: () {
              Navigator.of(dialogCtx).pop();
              _openLoginDialog();
            },
          ),
        );
      },
    );
  }

  void _openUserMenu() {
    final user = authManager.user;
    if (user == null) {
      _openLoginDialog();
      return;
    }

    void _openForgotPasswordDialog({String presetEmail = ''}) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (dialogCtx) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 24,
            ),
            child: _ForgotPasswordDialog(initialEmail: presetEmail),
          );
        },
      );
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final name = (user['name'] as String?)?.trim();
        final email = user['email'] as String?;
        final avatarUrl = user['avatar'] as String?;

        String? fullAvatar;
        if (avatarUrl != null && avatarUrl.trim().isNotEmpty) {
          fullAvatar = avatarUrl.startsWith('https')
              ? avatarUrl
              : 'http://4tek.tn${avatarUrl.startsWith('/') ? avatarUrl : '/$avatarUrl'}';
        }

        Widget avatar = CircleAvatar(
          radius: 22,
          backgroundColor: Colors.white.withOpacity(0.06),
          child: buildUserAvatar(user, size: 36),
        );

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: avatar,
                title: Text(
                  name?.isNotEmpty == true ? name! : (email ?? ''),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: email != null && name?.isNotEmpty == true
                    ? Text(
                        email,
                        style: const TextStyle(color: AppColors.muted),
                      )
                    : null,
              ),
              const Divider(),
              ListTile(
                leading: const Icon(
                  Icons.shopping_bag_outlined,
                  color: Colors.white,
                ),
                title: const Text('Mes commandes'),
                onTap: () {
                  Navigator.of(ctx).pop(); // ferme le bottom sheet
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const OrdersListScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.lock_reset, color: Colors.white),
                title: const Text('Changer mon mot de passe'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _openForgotPasswordDialog(presetEmail: email ?? '');
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text(
                  'Se déconnecter',
                  style: TextStyle(color: Colors.redAccent),
                ),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await authManager.logout();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Vous êtes déconnecté')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ================== MENU (drawer moderne) ==================

  void _openMenu() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Menu',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (dialogCtx, anim, secondaryAnim) {
        return Align(
          alignment: Alignment.centerRight,
          child: _SideMenu(
            user: authManager.user,
            onClose: () => Navigator.of(dialogCtx).pop(),
            rootContext: context,
          ),
        );
      },
      transitionBuilder: (ctx, anim, secondaryAnim, child) {
        final curved = CurvedAnimation(
          parent: anim,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.15, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  // ================== BUILD ==================

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: authManager,
          builder: (context, _) {
            final user = authManager.user;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF020617), Color(0xFF020617)],
                ),
                border: Border.all(color: Colors.white.withOpacity(0.15)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Ligne 1 : logo + socials + user + panier + menu
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.of(
                            context,
                          ).popUntil((route) => route.isFirst);
                        },
                        child: Image.asset(
                          'lib/assets/images/4tek_logo.png',
                          height: 32,
                        ),
                      ),
                      const Spacer(),

                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: _openUserMenu,
                        child: _userChip(user),
                      ),
                      const SizedBox(width: 8),
                      const CartIconButton(),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _openMenu,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.menu,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Ligne 2 : barre de recherche pleine largeur
                  Container(
                    key: _searchFieldKey,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        if (isTyping)
                          GestureDetector(
                            onTap: () {
                              _controller.clear();
                              setState(() {
                                isTyping = false;
                                results = [];
                              });
                              _removeOverlay();
                            },
                            child: const Icon(
                              Icons.close,
                              size: 18,
                              color: Colors.white70,
                            ),
                          )
                        else
                          const Icon(
                            Icons.search,
                            size: 18,
                            color: AppColors.muted,
                          ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            onChanged: _onSearchChanged,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              hintText: 'Rechercher...',
                              hintStyle: TextStyle(
                                color: AppColors.muted,
                                fontSize: 14,
                              ),
                              border: InputBorder.none,
                            ),
                            onSubmitted: (_) => _openFullResults(),
                          ),
                        ),
                        GestureDetector(
                          onTap: _openFullResults,
                          child: const Icon(
                            Icons.arrow_forward,
                            size: 18,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  /// Chip utilisateur : avatar si user.avatar, sinon initiale colorée
  Widget _userChip(Map<String, dynamic>? user) {
    // pas connecté
    if (user == null) {
      return _circleIcon(Icons.person);
    }

    final name = (user['name'] as String?)?.trim();
    final email = user['email'] as String?;
    final avatar = user['avatar'] as String?;

    // source pour l'initiale
    final base = (name != null && name.isNotEmpty)
        ? name
        : (email ?? 'Utilisateur');

    final trimmed = base.trim();
    final initial = trimmed.isNotEmpty ? trimmed[0].toUpperCase() : '?';

    // s'il y a un avatar → on l'affiche
    if (avatar != null && avatar.trim().isNotEmpty) {
      final url = avatar.startsWith('http')
          ? avatar
          : 'http://4tek.tn${avatar.startsWith('/') ? avatar : '/$avatar'}';

      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.06),
        ),
        child: ClipOval(
          child: Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Center(
              child: Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      );
    }

    // sinon → rond avec initiale et couleur pseudo-aléatoire

    return buildUserAvatar(user, size: 32);
  }

  static Widget _circleIcon(IconData icon) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 18, color: Colors.white),
    );
  }
}

// =======================
//  DIALOGUES + HELPERS
// =======================

class _ForgotPasswordDialog extends StatefulWidget {
  final String initialEmail;

  const _ForgotPasswordDialog({required this.initialEmail});

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  final _auth = AuthService();
  late TextEditingController _emailCtrl;

  bool _loading = false;
  String? _error;
  String? _info;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      setState(() {
        _error = 'Email obligatoire';
        _info = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _info = null;
    });

    try {
      final token = await RecaptchaService.getToken('forgot');

      final json = await _auth.forgotPassword(
        email: email,
        captchaToken: token,
      );

      if (!mounted) return;

      setState(() {
        _info =
            json['message'] ??
            'Si un compte existe, un email de réinitialisation a été envoyé.';
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _info = null;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 500),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: const [
          BoxShadow(
            blurRadius: 30,
            offset: Offset(0, 16),
            color: Colors.black54,
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Mot de passe oublié',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Saisis ton email, tu recevras un lien de réinitialisation.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            if (_error != null) ...[
              Text(
                _error!,
                style: const TextStyle(color: AppColors.danger, fontSize: 12),
              ),
              const SizedBox(height: 8),
            ],
            if (_info != null) ...[
              Text(
                _info!,
                style: const TextStyle(color: AppColors.ok, fontSize: 12),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              'Email',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 4),
            _inputField(controller: _emailCtrl, hint: 'vous@exemple.tn'),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Text(
                        'Envoyer le lien',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginDialog extends StatefulWidget {
  final VoidCallback onGoToRegister;

  const _LoginDialog({required this.onGoToRegister});

  @override
  State<_LoginDialog> createState() => _LoginDialogState();
}

class _LoginDialogState extends State<_LoginDialog> {
  final _auth = AuthService();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _loading = false;
  String? _error;
  late VoidCallback _authListener;

  @override
  void initState() {
    super.initState();

    // 🔒 Quand l'utilisateur devient connecté -> on ferme le dialog
    _authListener = () {
      if (mounted && authManager.isLoggedIn) {
        Navigator.of(context).pop(); // ferme la popup de login
      }
    };

    authManager.addListener(_authListener);
  }

  @override
  void dispose() {
    authManager.removeListener(_authListener);
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;

    if (email.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Email et mot de passe obligatoires');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final captchaToken = await RecaptchaService.getToken('login');

      final user = await _auth.login(
        email: email,
        password: pass,
        captchaToken: captchaToken,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Connecté en tant que ${user['name'] ?? user['email']}',
          ),
        ),
      );
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 500),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: const [
          BoxShadow(
            blurRadius: 30,
            offset: Offset(0, 16),
            color: Colors.black54,
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Connexion',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_error != null) ...[
              Text(
                _error!,
                style: const TextStyle(color: AppColors.danger, fontSize: 12),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              'Email',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 4),
            _inputField(controller: _emailCtrl, hint: 'vous@exemple.tn'),
            const SizedBox(height: 12),
            Text(
              'Mot de passe',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 4),
            _inputField(controller: _passCtrl, hint: '********', obscure: true),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () {
                  // TODO: /auth/forgot/password
                },
                child: const Text(
                  'Mot de passe oublié ?',
                  style: TextStyle(
                    color: Colors.cyanAccent,
                    fontSize: 12,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Text(
                        'Se connecter',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                children: [
                  Text(
                    'Pas de compte ?  ',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
                  ),
                  GestureDetector(
                    onTap: widget.onGoToRegister,
                    child: const Text(
                      'Créer un compte',
                      style: TextStyle(
                        color: Colors.cyanAccent,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _socialAuthButtons(context),
          ],
        ),
      ),
    );
  }
}

class _RegisterDialog extends StatefulWidget {
  final VoidCallback onGoToLogin;

  const _RegisterDialog({required this.onGoToLogin});

  @override
  State<_RegisterDialog> createState() => _RegisterDialogState();
}

class _RegisterDialogState extends State<_RegisterDialog> {
  final _auth = AuthService();

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _pass2Ctrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  bool _loading = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _pass2Ctrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    final pass2 = _pass2Ctrl.text;
    final address = _addressCtrl.text.trim();

    if (name.isEmpty ||
        phone.isEmpty ||
        email.isEmpty ||
        pass.isEmpty ||
        pass2.isEmpty) {
      setState(() {
        _error = 'Tous les champs sont obligatoires';
        _info = null;
      });
      return;
    }
    if (pass != pass2) {
      setState(() {
        _error = 'Les mots de passe ne correspondent pas';
        _info = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _info = null;
    });

    try {
      final token = await RecaptchaService.getToken('register');

      final json = await _auth.register(
        email: email,
        password: pass,
        name: name,
        phone: phone,
        address: address,
        captchaToken: token,
      );

      if (!mounted) return;

      setState(() {
        _info =
            json['message'] ??
            'Compte créé. Vérifie ta boîte mail pour activer ton compte.';
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _info = null;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 650),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: const [
          BoxShadow(
            blurRadius: 30,
            offset: Offset(0, 16),
            color: Colors.black54,
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Créer un compte',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_error != null) ...[
              Text(
                _error!,
                style: const TextStyle(color: AppColors.danger, fontSize: 12),
              ),
              const SizedBox(height: 8),
            ],
            if (_info != null) ...[
              Text(
                _info!,
                style: const TextStyle(color: AppColors.ok, fontSize: 12),
              ),
              const SizedBox(height: 8),
            ],
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 520;
                return isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _registerFormLeft(context)),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 220,
                            child: _socialAuthButtons(context),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          _registerFormLeft(context),
                          const SizedBox(height: 16),
                          _socialAuthButtons(context),
                        ],
                      );
              },
            ),
            const SizedBox(height: 12),
            Center(
              child: Wrap(
                children: [
                  Text(
                    'Déjà inscrit ?  ',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
                  ),
                  GestureDetector(
                    onTap: widget.onGoToLogin,
                    child: const Text(
                      'Se connecter',
                      style: TextStyle(
                        color: Colors.cyanAccent,
                        decoration: TextDecoration.underline,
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

  Widget _registerFormLeft(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nom et Prénom',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 4),
        _inputField(controller: _nameCtrl, hint: 'Nom et Prénom'),
        const SizedBox(height: 10),
        Text(
          'Téléphone',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 4),
        _inputField(controller: _phoneCtrl, hint: '+216 ...'),
        const SizedBox(height: 10),
        Text(
          'Email',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 4),
        _inputField(controller: _emailCtrl, hint: 'admin@4tek.tn'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mot de passe',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
                  ),
                  const SizedBox(height: 4),
                  _inputField(
                    controller: _passCtrl,
                    hint: '********',
                    obscure: true,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Confirmer le mot de passe',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
                  ),
                  const SizedBox(height: 4),
                  _inputField(
                    controller: _pass2Ctrl,
                    hint: '********',
                    obscure: true,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Adresse',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 4),
        _inputField(controller: _addressCtrl, hint: 'Rue, ville...'),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: _loading ? null : _submit,
            child: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Créer le compte',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ],
    );
  }
}

// =======================
//  HELPERS INPUT + SOCIAL
// =======================

Widget _inputField({
  TextEditingController? controller,
  String? hint,
  bool obscure = false,
}) {
  return TextField(
    controller: controller,
    obscureText: obscure,
    style: const TextStyle(color: Colors.white),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.muted),
      filled: true,
      fillColor: Colors.white.withOpacity(0.06),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
  );
}

Widget _socialAuthButtons(BuildContext context) {
  return Column(
    children: [
      const SizedBox(height: 8),
      SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: BorderSide(color: Colors.white.withOpacity(0.2)),
            padding: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: () => _loginWithGoogle(context),
          icon: const Icon(Icons.g_mobiledata, size: 26),
          label: const Text('Continuer avec Google'),
        ),
      ),
    ],
  );
}

Future<void> _loginWithGoogle(BuildContext context) async {
  // --- WEB : on garde l’ancien flow ---
  if (kIsWeb) {
    final uri = Uri.parse(
      'http://4tek.tn/v1/auth/google/start?r=http://localhost:58701',
    );

    final ok = await launchUrl(uri, webOnlyWindowName: '_self');
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’ouvrir la connexion Google'),
        ),
      );
    }
    return;
  }

  // --- MOBILE : GoogleSignIn natif ---
  const serverClientId =
      '651933214965-9g2vc5320jkkid8fa57dlru2vqjsigh4.apps.googleusercontent.com';

  final googleSignIn = GoogleSignIn(
    scopes: const ['email', 'profile', 'openid'],
    serverClientId: serverClientId,
  );

  try {
    final account = await googleSignIn.signIn();
    if (account == null) {
      // L’utilisateur a annulé → on ne montre pas d’erreur
      return;
    }

    final auth = await account.authentication;
    final idToken = auth.idToken;
    if (idToken == null) {
      throw Exception('idToken Google nul (vérifier config OAuth Android/Web)');
    }

    final authService = const AuthService();
    final user = await authService.loginWithGoogleIdToken(idToken);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Connecté en tant que ${user['name'] ?? user['email'] ?? ''}',
        ),
      ),
    );
  } catch (e) {
    // Si malgré l’erreur le user est déjà connecté, on ne spam pas de message
    if (authManager.isLoggedIn) {
      debugPrint('Google login: exception mais user déjà connecté -> $e');
      return;
    }

    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erreur Google: $e')));
    }
  }
}

Future<void> openLoginDialogFromContext(BuildContext context) async {
  await showDialog(
    context: context,
    barrierDismissible: true,
    builder: (dialogCtx) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: _LoginDialog(
          onGoToRegister: () {
            Navigator.of(dialogCtx).pop();
            showDialog(
              context: context,
              barrierDismissible: true,
              builder: (ctx2) => Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                child: _RegisterDialog(
                  onGoToLogin: () {
                    Navigator.of(ctx2).pop();
                    openLoginDialogFromContext(context);
                  },
                ),
              ),
            );
          },
        ),
      );
    },
  );
}

// =======================
//  SIDE MENU MODERNE
// =======================

class _SideMenu extends StatelessWidget {
  final Map<String, dynamic>? user;
  final VoidCallback onClose;
  final BuildContext rootContext;

  const _SideMenu({
    required this.user,
    required this.onClose,
    required this.rootContext,
  });

  @override
  Widget build(BuildContext context) {
    final name = (user?['name'] as String?)?.trim();
    final email = user?['email'] as String?;
    final displayName = name?.isNotEmpty == true ? name! : (email ?? 'Invité');

    return Material(
      color: Colors.transparent,
      child: Container(
        width: 320,
        constraints: const BoxConstraints(maxWidth: 380),
        margin: const EdgeInsets.only(right: 8, top: 12, bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surface.withOpacity(0.98),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
          boxShadow: const [
            BoxShadow(
              blurRadius: 30,
              offset: Offset(0, 16),
              color: Colors.black54,
            ),
          ],
        ),
        child: Column(
          children: [
            // header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.menu, color: Colors.white70, size: 18),
                  const SizedBox(width: 8),
                  const Text(
                    'Navigation',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: onClose,
                    icon: const Icon(Icons.close, color: Colors.white70),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFF1E293B)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // bloc user
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.08),
                        ),
                      ),
                      child: Row(
                        children: [
                          buildUserAvatar(user, size: 36),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  email ?? 'Non connecté',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    const Text(
                      'Général',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 6),

                    _MenuItem(
                      icon: Icons.home_outlined,
                      label: 'Accueil',
                      onTap: () {
                        onClose(); // ferme le dialog

                        Future.microtask(() {
                          Navigator.of(
                            rootContext,
                          ).popUntil((route) => route.isFirst);
                        });
                      },
                    ),

                    _MenuItem(
                      icon: Icons.shopping_bag_outlined,
                      label: 'Mes commandes',
                      onTap: () {
                        onClose();

                        Future.microtask(() {
                          Navigator.of(rootContext).push(
                            MaterialPageRoute(
                              builder: (_) => const OrdersListScreen(),
                            ),
                          );
                        });
                      },
                    ),

                    _MenuItem(
                      icon: Icons.local_fire_department_outlined,
                      label: 'Promotions',
                      onTap: () {
                        onClose();

                        Future.microtask(() {
                          Navigator.of(rootContext).push(
                            MaterialPageRoute(
                              builder: (_) => const PromotionsScreen(),
                            ),
                          );
                        });
                      },
                    ),

                    _MenuItem(
                      icon: Icons.new_releases_outlined,
                      label: 'Nouveautés',
                      onTap: () {
                        onClose();

                        Future.microtask(() {
                          Navigator.of(rootContext).push(
                            MaterialPageRoute(
                              builder: (_) => const NewArrivalsScreen(),
                            ),
                          );
                        });
                      },
                    ),

                    _MenuItem(
                      icon: Icons.headset_mic_outlined,
                      label: 'Contact',
                      onTap: () {
                        onClose();

                        Future.microtask(() {
                          Navigator.of(rootContext).push(
                            MaterialPageRoute(
                              builder: (_) => const ContactScreen(),
                            ),
                          );
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    _MenuCategoriesSection(rootContext: rootContext),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===============================
//  SECTION CATEGORIES + SOUS-CATEGORIES
// ===============================

class _MenuCategoriesSection extends StatefulWidget {
  final BuildContext rootContext;

  const _MenuCategoriesSection({required this.rootContext});

  @override
  State<_MenuCategoriesSection> createState() => _MenuCategoriesSectionState();
}

class _MenuCategoriesSectionState extends State<_MenuCategoriesSection> {
  final CategoryService _catService = const CategoryService();
  final SubCategoryService _subService = const SubCategoryService();

  bool _loading = false;
  String? _error;
  List<CategorySummary> _categories = [];

  /// id catégorie ouverte
  String? _openCatId;

  /// cache des sous-catégories par catégorie
  final Map<String, List<SubCategorySummary>> _subCache = {};

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final cats = await _catService.fetchPopularCategories(limit: 8);
      setState(() {
        _categories = cats;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  bool _hasSubs(String? catId) {
    if (catId == null) return false;
    if (!_subCache.containsKey(catId)) return true; // on suppose possible
    return (_subCache[catId] ?? []).isNotEmpty;
  }

  List<SubCategorySummary> _subsOf(String catId) =>
      _subCache[catId] ?? const [];

  String _catIcon(CategorySummary c) {
    final dynamic d = c;
    String? src;

    try {
      src = d.iconUrl as String?;
    } catch (_) {}
    src ??= (() {
      try {
        return d.imageUrl as String?;
      } catch (_) {
        return null;
      }
    })();

    if (src == null) {
      try {
        if (d.banners is List && (d.banners as List).isNotEmpty) {
          src = (d.banners as List).first.toString();
        }
      } catch (_) {}
    }
    return src ?? '';
  }

  String _subIcon(SubCategorySummary s) {
    return s.iconUrl ??
        s.imageUrl ??
        (s.banners.isNotEmpty ? s.banners.first : '');
  }

  Future<void> _toggleCategory(String catId) async {
    final opening = _openCatId != catId;
    setState(() {
      _openCatId = opening ? catId : null;
    });

    if (!opening) return;

    if (!_subCache.containsKey(catId)) {
      try {
        final subs = await _subService.fetchByCategory(catId);
        final active = subs.where((s) => s.isActive).toList();
        setState(() {
          _subCache[catId] = active;
        });
        if (active.isEmpty && _openCatId == catId) {
          setState(() => _openCatId = null);
        }
      } catch (_) {
        setState(() => _subCache[catId] = []);
        if (_openCatId == catId) {
          setState(() => _openCatId = null);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Catégories',
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 11,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 8),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        else if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              _error!,
              style: const TextStyle(color: AppColors.danger, fontSize: 11),
            ),
          )
        else if (_categories.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              'Aucune catégorie.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.muted,
                fontSize: 11,
              ),
            ),
          )
        else
          Column(
            children: _categories.map((cat) {
              final isOpen = _openCatId == cat.id;
              final hasSubs = _hasSubs(cat.id);
              final subs = _subsOf(cat.id);

              return Padding(
                padding: const EdgeInsets.only(bottom: 6.0),
                child: _CategoryAccordionCard(
                  title: cat.name,
                  iconUrl: _catIcon(cat),
                  isOpen: isOpen,
                  hasSubs: hasSubs,
                  subs: subs,
                  subIconBuilder: _subIcon,
                  onTapCategory: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            CategorySubCategoriesScreen(category: cat),
                      ),
                    );
                  },

                  onToggleSubs: hasSubs ? () => _toggleCategory(cat.id) : null,
                  onTapSub: (s) {
                    // 1) fermer le side menu
                    Navigator.of(context).pop();

                    // 2) ouvrir la page produits de la sous-catégorie sur le rootContext
                    Future.microtask(() {
                      Navigator.of(widget.rootContext).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              SubCategoryProductsScreen(subCategory: s),
                        ),
                      );
                    });
                  },
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}

class _CategoryAccordionCard extends StatelessWidget {
  final String title;
  final String iconUrl;
  final bool isOpen;
  final bool hasSubs;
  final List<SubCategorySummary> subs;
  final String Function(SubCategorySummary) subIconBuilder;
  final VoidCallback onTapCategory;
  final VoidCallback? onToggleSubs;
  final void Function(SubCategorySummary) onTapSub;

  const _CategoryAccordionCard({
    required this.title,
    required this.iconUrl,
    required this.isOpen,
    required this.hasSubs,
    required this.subs,
    required this.subIconBuilder,
    required this.onTapCategory,
    required this.onToggleSubs,
    required this.onTapSub,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withOpacity(0.03),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onTapCategory,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  // icon
                  Container(
                    width: 35,
                    height: 35,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: Colors.white.withOpacity(0.05),
                    ),
                    child: ClipOval(
                      child: (iconUrl.trim().isEmpty)
                          ? const Icon(Icons.category, color: Colors.white70)
                          : Image.network(
                              iconUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.category,
                                color: Colors.white70,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  // chevron
                  if (hasSubs)
                    InkWell(
                      onTap: onToggleSubs,
                      borderRadius: BorderRadius.circular(999),
                      child: AnimatedRotation(
                        turns: isOpen ? 0.5 : 0,
                        duration: const Duration(milliseconds: 180),
                        child: const Icon(
                          Icons.chevron_right,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // sous catégories
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: _SubCategoryList(
              subs: subs,
              subIconBuilder: subIconBuilder,
              onTapSub: onTapSub,
            ),
            crossFadeState: isOpen
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 180),
          ),
        ],
      ),
    );
  }
}

class _SubCategoryList extends StatelessWidget {
  final List<SubCategorySummary> subs;
  final String Function(SubCategorySummary) subIconBuilder;
  final void Function(SubCategorySummary) onTapSub;

  const _SubCategoryList({
    required this.subs,
    required this.subIconBuilder,
    required this.onTapSub,
  });

  @override
  Widget build(BuildContext context) {
    if (subs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: Text(
          'Aucune sous-catégorie.',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.muted, fontSize: 11),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      child: Column(
        children: subs.map((s) {
          final iconUrl = subIconBuilder(s);
          return Padding(
            padding: const EdgeInsets.only(top: 6),
            child: InkWell(
              onTap: () => onTapSub(s),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                ),
                child: Row(
                  children: [
                    _CategoryCircleIcon(imageUrl: iconUrl, size: 24),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: Colors.white54,
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CategoryCircleIcon extends StatelessWidget {
  final String? imageUrl;
  final double size;

  const _CategoryCircleIcon({required this.imageUrl, required this.size});

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.trim().isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(999),
        ),
        child: const Icon(Icons.apps_rounded, size: 16, color: Colors.white70),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.white.withOpacity(0.06),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: Image.network(
          imageUrl!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.image_not_supported_outlined,
            size: 16,
            color: Colors.white70,
          ),
        ),
      ),
    );
  }
}

// ===============================
//  Lignes simples du menu compte
// ===============================

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 16, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white24, size: 18),
          ],
        ),
      ),
    );
  }
}
