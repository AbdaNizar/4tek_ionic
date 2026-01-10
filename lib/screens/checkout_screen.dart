import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../services/orders_service.dart';
import '../theme_4tek.dart';
import '../widgets/home/home_header.dart';
import '../auth/auth_manager.dart';
import '../services/auth_service.dart';
import '../cart/cart_manager.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _auth = const AuthService();

  @override
  void initState() {
    super.initState();

    // On attend que le widget soit monté pour ouvrir des dialogs
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // 1️⃣ Si pas connecté → obligé de se connecter / créer un compte
      if (!authManager.isLoggedIn) {
        await openLoginDialogFromContext(context);

        // Si l’utilisateur ferme sans se connecter → on quitte la page
        if (!authManager.isLoggedIn && mounted) {
          Navigator.of(context).pop();
          return;
        }
      }

      // 2️⃣ Vérifier que phone + address sont renseignés
      _checkProfileCompleteness();
    });
  }

  void _checkProfileCompleteness() {
    final user = authManager.user;
    if (user == null) return;

    final phone = (user['phone'] as String?)?.trim() ?? '';
    final address = (user['address'] as String?)?.trim() ?? '';

    if (phone.isEmpty || address.isEmpty) {
      _showCompleteProfileDialog(
        initialName: (user['name'] as String?) ?? '',
        initialPhone: phone,
        initialAddress: address,
      );
    }
  }

  Future<void> _showCompleteProfileDialog({
    required String initialName,
    required String initialPhone,
    required String initialAddress,
  }) async {
    final nameCtrl = TextEditingController(text: initialName);
    final phoneCtrl = TextEditingController(text: initialPhone);
    final addressCtrl = TextEditingController(text: initialAddress);

    String? error;
    bool saving = false;

    await showDialog(
      context: context,
      barrierDismissible: false, // 🔒 on ne peut pas fermer en cliquant dehors
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: StatefulBuilder(
            builder: (context, setSt) {
              return Container(
                constraints: const BoxConstraints(maxWidth: 520),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 30,
                      offset: Offset(0, 16),
                      color: Colors.black54,
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Titre (sans bouton X pour forcer la sauvegarde)
                      Text(
                        'Compléter vos informations',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pour livrer ta commande, nous avons besoin de ton téléphone et de ton adresse complète.',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.muted),
                      ),
                      const SizedBox(height: 16),
                      if (error != null) ...[
                        Text(
                          error!,
                          style: const TextStyle(
                            color: AppColors.danger,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],

                      // Nom (optionnel mais affiché)
                      _profileInput(
                        label: 'Nom et prénom',
                        controller: nameCtrl,
                        hint: 'Nom et Prénom',
                      ),
                      const SizedBox(height: 10),

                      _profileInput(
                        label: 'Téléphone',
                        controller: phoneCtrl,
                        hint: '+216 ...',
                      ),
                      const SizedBox(height: 10),
                      _profileInput(
                        label: 'Adresse',
                        controller: addressCtrl,
                        hint: 'Rue, ville...',
                        maxLines: 2,
                      ),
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
                          onPressed: saving
                              ? null
                              : () async {
                            final name = nameCtrl.text.trim();
                            final phone = phoneCtrl.text.trim();
                            final address = addressCtrl.text.trim();

                            if (phone.isEmpty || address.isEmpty) {
                              setSt(() {
                                error =
                                'Téléphone et adresse sont obligatoires';
                              });
                              return;
                            }

                            setSt(() {
                              saving = true;
                              error = null;
                            });

                            try {
                              final updatedUser =
                              await _auth.updateMe(
                                name: name.isEmpty ? null : name,
                                phone: phone,
                                address: address,
                              );

                              // mettre à jour authManager

                              if (dialogCtx.mounted) {
                                Navigator.of(dialogCtx).pop();
                              }
                            } catch (e) {
                              setSt(() {
                                error = e
                                    .toString()
                                    .replaceFirst('Exception: ', '');
                              });
                            } finally {
                              setSt(() {
                                saving = false;
                              });
                            }
                          },
                          child: saving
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
                            'Enregistrer',
                            style: TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const livraison = 8.0;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          const HomeHeader(),
          Expanded(
            child: AnimatedBuilder(
              animation: cartManager,
              builder: (context, _) {
                final items = cartManager.items;
                final subtotal = cartManager.subtotal;
                final total = subtotal + livraison;

                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: items.isEmpty
                      ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.shopping_cart_outlined,
                          size: 48,
                          color: AppColors.muted,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Votre panier est vide.',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppColors.muted),
                        ),
                      ],
                    ),
                  )
                      : LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 780;

                      final content = isWide
                          ? Row(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          // Colonne gauche : liste des articles
                          Expanded(
                            flex: 3,
                            child: _CheckoutItemsColumn(items: items),
                          ),
                          const SizedBox(width: 16),
                          // Colonne droite : résumé
                          Expanded(
                            flex: 2,
                            child: _CheckoutSummary(
                              subtotal: subtotal,
                              livraison: livraison,
                              total: total,
                              onConfirm: _onConfirmOrder,
                            ),
                          ),
                        ],
                      )
                          : Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.stretch,
                        children: [
                          _CheckoutItemsColumn(items: items),
                          const SizedBox(height: 16),
                          _CheckoutSummary(
                            subtotal: subtotal,
                            livraison: livraison,
                            total: total,
                            onConfirm: _onConfirmOrder,
                          ),
                        ],
                      );

                      return content;
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onConfirmOrder() async {
    // 1️⃣ Re-vérifier login
    if (!authManager.isLoggedIn) {
      await openLoginDialogFromContext(context);
      if (!authManager.isLoggedIn) {
        // toujours pas connecté → on stoppe
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Tu dois être connecté pour passer une commande.'),
            ),
          );
        return;
      }
    }

    // 2️⃣ Vérifier téléphone + adresse AVANT de valider
    var user = authManager.user;
    if (user == null) return;

    String phone = (user['phone'] as String?)?.trim() ?? '';
    String address = (user['address'] as String?)?.trim() ?? '';

    if (phone.isEmpty || address.isEmpty) {
      await _showCompleteProfileDialog(
        initialName: (user['name'] as String?) ?? '',
        initialPhone: phone,
        initialAddress: address,
      );

      // On relit l'user après fermeture de la modale
      user = authManager.user;
      if (user == null) return;

      phone = (user['phone'] as String?)?.trim() ?? '';
      address = (user['address'] as String?)?.trim() ?? '';

      if (phone.isEmpty || address.isEmpty) {
        // Toujours pas complet → on bloque
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                  'Merci de compléter ton téléphone et ton adresse pour continuer.'),
            ),
          );
        return;
      }
    }

    if (cartManager.items.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Ton panier est vide.'),
          ),
        );
      return;
    }

    // 3️⃣ Ici tu pourras appeler /v1/orders plus tard
    final orderSvc = const OrdersService();

// préparer les items
    final itemsPayload = cartManager.items.map((it) {
      return {
        'productId': it.productId,
        'name': it.name,
        'price': it.price,
        'qty': it.qty,
        'imageUrl': it.imageUrl,
      };
    }).toList();

    try {
      final order = await orderSvc.createOrder(items: itemsPayload);

      // vider le panier
      cartManager.clear();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Commande N° ${order["id"] ?? ""} créée !')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    }

  }
}

/// ===============================
///  Colonne des articles du panier
/// ===============================

class _CheckoutItemsColumn extends StatelessWidget {
  final List<CartItem> items;

  const _CheckoutItemsColumn({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF020617), Color(0xFF020617)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        boxShadow: const [
          BoxShadow(
            blurRadius: 24,
            offset: Offset(0, 12),
            color: Colors.black54,
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Panier',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            '${items.length} article(s)',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFF1E293B)),
          const SizedBox(height: 12),
          ...items.map((item) => _CheckoutItemCard(item: item)),
        ],
      ),
    );
  }
}

Widget _profileInput({
  required String label,
  required TextEditingController controller,
  String? hint,
  int maxLines = 1,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          color: AppColors.muted,
          fontSize: 12,
        ),
      ),
      const SizedBox(height: 4),
      TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: AppColors.muted,
            fontSize: 13,
          ),
          filled: true,
          fillColor: Colors.white.withOpacity(0.06),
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

// ===============================
//  Carte d’un article du panier
// ===============================

class _CheckoutItemCard extends StatelessWidget {
  final CartItem item;

  const _CheckoutItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final subtotal = item.price * item.qty;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card.withOpacity(0.95),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: item.imageUrl != null
                    ? Image.network(
                  item.imageUrl!,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                )
                    : Container(
                  width: 56,
                  height: 56,
                  color: Colors.black26,
                  child: const Icon(
                    Icons.image_not_supported,
                    color: Colors.white54,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${item.price.toStringAsFixed(0)} TND',
                style: const TextStyle(
                  color: Colors.cyanAccent,
                  fontWeight: FontWeight.bold,
                ),
              )
            ],
          ),
          const SizedBox(height: 10),
          // QTE + Sous total + supprimer
          Row(
            children: [
              const Text(
                'Qté',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        final newQty = item.qty - 1;
                        if (newQty > 0) {
                          cartManager.updateQty(item.productId, newQty);
                        } else {
                          cartManager.removeItem(item.productId);
                        }
                      },
                      icon: const Icon(Icons.remove,
                          size: 18, color: Colors.white),
                    ),
                    Text(
                      '${item.qty}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        cartManager.updateQty(item.productId, item.qty + 1);
                      },
                      icon: const Icon(Icons.add,
                          size: 18, color: Colors.white),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Sous-total',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    '${subtotal.toStringAsFixed(0)} TND',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: Colors.red.withOpacity(0.5),
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                cartManager.removeItem(item.productId);
              },
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text(
                'SUPPRIMER',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===============================
//  Bloc résumé + bouton commande
// ===============================

class _CheckoutSummary extends StatelessWidget {
  final double subtotal;
  final double livraison;
  final double total;
  final VoidCallback onConfirm;

  const _CheckoutSummary({
    required this.subtotal,
    required this.livraison,
    required this.total,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF020617), Color(0xFF020617)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
        boxShadow: const [
          BoxShadow(
            blurRadius: 24,
            offset: Offset(0, 12),
            color: Colors.black54,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sommaire',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Vérifie bien le contenu de ton panier avant de confirmer.',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          _row('Sous-total', '${subtotal.toStringAsFixed(0)} TND'),
          const SizedBox(height: 4),
          _row('Livraison', '${livraison.toStringAsFixed(0)} TND'),
          const Divider(height: 24, color: Color(0xFF1E293B)),
          _row(
            'Total à payer',
            '${total.toStringAsFixed(0)} TND',
            isTotal: true,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: onConfirm,
              child: const Text(
                'PASSER LA COMMANDE',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? Colors.white : AppColors.muted,
            fontSize: isTotal ? 14 : 12,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isTotal ? Colors.cyanAccent : Colors.white,
            fontSize: isTotal ? 16 : 13,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
