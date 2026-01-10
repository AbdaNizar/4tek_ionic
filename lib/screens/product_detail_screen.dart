import 'package:flutter/material.dart';

import '../cart/cart_manager.dart';
import '../theme_4tek.dart';
import '../models/product_summary.dart';
import '../models/product_detail.dart';
import '../services/product_service.dart';

// Avis
import '../models/product_rating.dart';
import '../services/rating_service.dart';
import '../auth/auth_manager.dart';
import '../widgets/home/home_header.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductSummary summary;

  const ProductDetailScreen({super.key, required this.summary});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _service = const ProductService();

  late Future<ProductDetail> _future;

  int _qty = 1;

  // index de l’image sélectionnée
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _future = _service.fetchProductById(widget.summary.id);
  }

  void _openZoom(String imageUrl) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.black87,
          insetPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Stack(
            children: [
              InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: Image.network(imageUrl, fit: BoxFit.contain),
                ),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          const HomeHeader(),
          Expanded(
            child: FutureBuilder<ProductDetail>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Erreur: ${snapshot.error}',
                      style: const TextStyle(color: AppColors.danger),
                    ),
                  );
                }

                final product = snapshot.data!;
                final hasDiscount =
                    product.oldPrice != null && product.oldPrice! > product.price;
                final discountPercent = hasDiscount
                    ? ((1 - product.price / product.oldPrice!) * 100).round()
                    : 0;

                final images = [
                  if (product.imageUrl != null) product.imageUrl!,
                  ...product.gallery,
                ];
                final mainImage = images.isNotEmpty
                    ? images[_currentImageIndex.clamp(0, images.length - 1)]
                    : null;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ================== IMAGE + BADGES ==================
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [AppColors.card, Color(0xFF020617)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border:
                          Border.all(color: Colors.white.withOpacity(0.08)),
                          boxShadow: const [
                            BoxShadow(
                              blurRadius: 20,
                              offset: Offset(0, 10),
                              color: Colors.black45,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (mainImage != null) {
                                  _openZoom(mainImage);
                                }
                              },
                              child: Stack(
                                children: [
                                  AspectRatio(
                                    aspectRatio: 16 / 9,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: mainImage != null
                                          ? Image.network(mainImage,
                                          fit: BoxFit.cover)
                                          : Container(color: Colors.black26),
                                    ),
                                  ),
                                  if (hasDiscount)
                                    Positioned(
                                      left: 8,
                                      top: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.redAccent,
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          '-$discountPercent%',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (product.ratingCount > 0)
                                    Positioned(
                                      right: 8,
                                      top: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.5),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.star,
                                                size: 14, color: Colors.amber),
                                            const SizedBox(width: 4),
                                            Text(
                                              product.ratingAvg
                                                  .toStringAsFixed(1),
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Cliquez pour zoomer',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (images.length > 1)
                              SizedBox(
                                height: 60,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: images.length,
                                  separatorBuilder: (_, __) =>
                                  const SizedBox(width: 8),
                                  itemBuilder: (context, index) {
                                    final img = images[index];
                                    final selected =
                                        index == _currentImageIndex;
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _currentImageIndex = index;
                                        });
                                      },
                                      child: Container(
                                        width: 60,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                          BorderRadius.circular(10),
                                          border: Border.all(
                                            color: selected
                                                ? AppColors.accent
                                                : Colors.white
                                                .withOpacity(0.1),
                                          ),
                                        ),
                                        child: ClipRRect(
                                          borderRadius:
                                          BorderRadius.circular(10),
                                          child: Image.network(img,
                                              fit: BoxFit.cover),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ================== INFOS PRODUIT ==================
                      Text(
                        product.name,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF16A34A),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'En stock',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${product.price.toStringAsFixed(0)} ${product.currency}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.cyanAccent,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (product.oldPrice != null &&
                              product.oldPrice! > product.price) ...[
                            Text(
                              '${product.oldPrice!.toStringAsFixed(0)} ${product.currency}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                color: AppColors.muted,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.redAccent,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '-$discountPercent%',
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.white),
                              ),
                            ),
                          ],
                        ],
                      ),

                      const SizedBox(height: 16),

                      // ================== QUANTITÉ ==================
                      Text(
                        'Quantité',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.muted),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _qtyBtn(
                              icon: Icons.remove,
                              onTap: () {
                                setState(() {
                                  if (_qty > 1) _qty--;
                                });
                              },
                            ),
                            Text(
                              '$_qty',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            _qtyBtn(
                              icon: Icons.add,
                              onTap: () {
                                setState(() => _qty++);
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ================== BOUTON PANIER ==================
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding:
                            const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () async {
                            // 1️⃣ si pas connecté → on ouvre la popup de login
                            if (!authManager.isLoggedIn) {
                              await openLoginDialogFromContext(context);

                              // si après la popup on n’est toujours pas connecté
                              // on arrête là
                              if (!authManager.isLoggedIn) return;
                            }

                            try {
                              // 2️⃣ on ajoute le produit au panier (avec _qty)
                              await cartManager.addItem(
                                productId: product.id,
                                name: product.name,
                                price: product.price,
                                imageUrl: product.imageUrl,
                                qty: _qty,
                              );

                              if (!context.mounted) return;

                              // 3️⃣ feedback utilisateur
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  const SnackBar(
                                    content: Text('Produit ajouté au panier'),
                                  ),
                                );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content:
                                    Text('Erreur ajout au panier: $e'),
                                  ),
                                );
                            }
                          },
                          child: const Text(
                            'AJOUTER AU PANIER',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ================== LIVRAISON ==================
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.card.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(16),
                          border:
                          Border.all(color: Colors.white.withOpacity(0.08)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: Colors.orangeAccent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.local_shipping,
                                  color: Colors.white, size: 18),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Livraison',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  '8 TND · Expédition en 24h',
                                  style: TextStyle(
                                      fontSize: 12, color: AppColors.muted),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ================== DESCRIPTION ==================
                      if (product.description != null &&
                          product.description!.trim().isNotEmpty) ...[
                        Text(
                          'Description',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          product.description!,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppColors.muted),
                        ),
                      ],

                      const SizedBox(height: 24),

                      // ================== AVIS DES UTILISATEURS ==================
                      _ProductRatingsSection(productId: product.id),
                      const SizedBox(height: 32),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyBtn({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}

/// =======================
///  SECTION AVIS
/// =======================

class _ProductRatingsSection extends StatefulWidget {
  final String productId;
  const _ProductRatingsSection({required this.productId});

  @override
  State<_ProductRatingsSection> createState() =>
      _ProductRatingsSectionState();
}

class _ProductRatingsSectionState extends State<_ProductRatingsSection> {
  final _service = const RatingService();
  final _commentCtrl = TextEditingController();
  int _selectedStars = 0;
  bool _sending = false;
  String? _info;
  String? _error;

  late Future<List<ProductRating>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.listByProduct(widget.productId);
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _service.listByProduct(widget.productId);
    });
  }

  Future<void> _submit() async {
    // pas connecté → on ouvre la popin de connexion
    if (!authManager.isLoggedIn) {
      await openLoginDialogFromContext(context);
      // s’il annule → on ne continue pas
      if (!authManager.isLoggedIn) return;
    }

    if (_selectedStars == 0) {
      setState(() {
        _error = 'Choisis une note (au moins 1 étoile)';
        _info = null;
      });
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
      _info = null;
    });

    try {
      await _service.createOrUpdate(
        productId: widget.productId,
        stars: _selectedStars,
        comment: _commentCtrl.text.trim(),
      );

      _commentCtrl.clear();
      setState(() {
        _selectedStars = 0;
        _info =
        'Merci ! Ton avis a été envoyé et sera affiché après validation par un administrateur.';
      });

      await _refresh();
    } catch (e) {
      setState(() {
        _error = e
            .toString()
            .replaceFirst('Exception: ', 'Erreur envoi avis : ');
        _info = null;
      });
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🔄 AnimatedBuilder sur authManager pour que le bloc
    // "SE CONNECTER / CRÉER UN COMPTE" → formulaire se mette
    // à jour instantanément après login, sans changer de page.
    return AnimatedBuilder(
      animation: authManager,
      builder: (context, _) {
        return FutureBuilder<List<ProductRating>>(
          future: _future,
          builder: (context, snapshot) {
            final isLoading = snapshot.connectionState ==
                ConnectionState.waiting;

            final ratings = snapshot.data ?? [];
            final count = ratings.length;
            final avg = count == 0
                ? 0.0
                : ratings
                .map((r) => r.stars)
                .reduce((a, b) => a + b) /
                count;

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card.withOpacity(0.95),
                borderRadius: BorderRadius.circular(20),
                border:
                Border.all(color: Colors.white.withOpacity(0.07)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ===== Titre + moyenne globale =====
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Avis des utilisateurs',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Row(
                        children: [
                          ...List.generate(5, (i) {
                            final filled = i + 1 <= avg.round();
                            return Icon(
                              filled ? Icons.star : Icons.star_border,
                              size: 14,
                              color: Colors.amber,
                            );
                          }),
                          const SizedBox(width: 6),
                          Text(
                            count > 0
                                ? '${avg.toStringAsFixed(1)}/5'
                                : 'Pas d’avis',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(
                      height: 1, color: Color(0xFF1E293B)),
                  const SizedBox(height: 12),

                  // ===== Bloc "Ajouter un avis" / connexion =====
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.05)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ajouter un avis',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 10),

                        // si pas connecté → gros bouton login
                        if (!authManager.isLoggedIn)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: () =>
                                  openLoginDialogFromContext(context),
                              child: const Text(
                                'SE CONNECTER / CRÉER UN COMPTE',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Note',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: List.generate(5, (index) {
                                  final starIndex = index + 1;
                                  return IconButton(
                                    padding: EdgeInsets.zero,
                                    onPressed: () {
                                      setState(() {
                                        _selectedStars = starIndex;
                                      });
                                    },
                                    icon: Icon(
                                      starIndex <= _selectedStars
                                          ? Icons.star
                                          : Icons.star_border,
                                      color: Colors.amber,
                                    ),
                                  );
                                }),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Commentaire',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _commentCtrl,
                                maxLines: 3,
                                style: const TextStyle(
                                    color: Colors.white),
                                decoration: InputDecoration(
                                  hintText:
                                  'Donne ton avis sur ce produit...',
                                  hintStyle: const TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 13),
                                  filled: true,
                                  fillColor:
                                  Colors.white.withOpacity(0.05),
                                  border: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                        color: Colors.white
                                            .withOpacity(0.08)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                        color: Colors.white
                                            .withOpacity(0.08)),
                                  ),
                                  focusedBorder:
                                  const OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(12)),
                                    borderSide: BorderSide(
                                        color: AppColors.accent,
                                        width: 1.3),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    padding:
                                    const EdgeInsets.symmetric(
                                        vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(16),
                                    ),
                                  ),
                                  onPressed:
                                  _sending ? null : _submit,
                                  child: _sending
                                      ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child:
                                    CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                      AlwaysStoppedAnimation<
                                          Color>(
                                          Colors.white),
                                    ),
                                  )
                                      : const Text(
                                    'Donner votre avis',
                                    style: TextStyle(
                                        fontWeight:
                                        FontWeight.bold,
                                        fontSize: 13),
                                  ),
                                ),
                              ),
                            ],
                          ),

                        if (_error != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            _error!,
                            style: const TextStyle(
                              color: AppColors.danger,
                              fontSize: 11,
                            ),
                          ),
                        ],
                        if (_info != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            _info!,
                            style: const TextStyle(
                              color: AppColors.ok,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ===== Liste des avis =====
                  if (isLoading)
                    const Center(
                      child: Padding(
                        padding:
                        EdgeInsets.symmetric(vertical: 12),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (ratings.isEmpty)
                    Text(
                      'Aucun avis pour le moment.',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.muted),
                    )
                  else
                    Column(
                      children: ratings
                          .map((r) => _RatingCard(rating: r))
                          .toList(),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _RatingCard extends StatelessWidget {
  final ProductRating rating;
  const _RatingCard({required this.rating});

  @override
  Widget build(BuildContext context) {
    final initial = rating.userName.isNotEmpty
        ? rating.userName[0].toUpperCase()
        : '?';

    final dateStr =
        '${rating.createdAt.day.toString().padLeft(2, '0')}/'
        '${rating.createdAt.month.toString().padLeft(2, '0')}/'
        '${rating.createdAt.year}';

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding:
      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.25),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // avatar rond avec initiale
          CircleAvatar(
            radius: 16,
            backgroundColor: const Color(0xFF22C55E),
            child: Text(
              initial,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      rating.userName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600),
                    ),
                    Row(
                      children: List.generate(5, (i) {
                        final filled =
                            i + 1 <= rating.stars.round();
                        return Icon(
                          filled
                              ? Icons.star
                              : Icons.star_border,
                          size: 13,
                          color: Colors.amber,
                        );
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  dateStr,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.muted,
                  ),
                ),
                if (rating.comment.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    rating.comment,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
