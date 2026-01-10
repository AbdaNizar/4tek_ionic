import 'package:flutter/material.dart';

import '../theme_4tek.dart';
import '../models/sub_category_summary.dart';
import '../models/product_summary.dart';
import '../services/product_service.dart';
import '../widgets/home/home_header.dart';
import 'product_detail_screen.dart';

// enum vue
enum _ViewMode { grid, list }

class SubCategoryProductsScreen extends StatefulWidget {
  final SubCategorySummary subCategory;

  const SubCategoryProductsScreen({super.key, required this.subCategory});

  @override
  State<SubCategoryProductsScreen> createState() =>
      _SubCategoryProductsScreenState();
}

class _SubCategoryProductsScreenState
    extends State<SubCategoryProductsScreen> {
  final _service = const ProductService();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  _ViewMode _view = _ViewMode.grid;

  bool _loading = false;
  String? _error;

  int _page = 1;
  final int _limit = 12;
  int _totalPages = 1;

  List<ProductSummary> _products = [];
  List<BrandFilterItem> _brands = [];
  String? _selectedBrandId;

  double? _minPrice;
  double? _maxPrice;

  String _sort = '-createdAt'; // plus récent par défaut

  @override
  void initState() {
    super.initState();
    _loadPage();
  }

  Future<void> _loadPage({int? page}) async {
    setState(() {
      _loading = true;
      _error = null;
      if (page != null) _page = page;
    });

    try {
      final resp = await _service.fetchBySubCategoryPaged(
        widget.subCategory.id,
        page: _page,
        limit: _limit,
        sort: _sort,
        brandId: _selectedBrandId,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
      );

      setState(() {
        _products = resp.items;
        _brands = resp.brands;
        _totalPages = resp.totalPages;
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

  void _changeView(_ViewMode view) {
    setState(() {
      _view = view;
    });
  }

  void _changeSort(String? value) {
    if (value == null) return;
    setState(() {
      _sort = value;
    });
    _loadPage(page: 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.bg,
      drawer: _FiltersDrawer(
        brands: _brands,
        selectedBrandId: _selectedBrandId,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        onApply: (brandId, min, max) {
          setState(() {
            _selectedBrandId = brandId;
            _minPrice = min;
            _maxPrice = max;
          });
          Navigator.of(context).pop();
          _loadPage(page: 1);
        },
        onReset: () {
          setState(() {
            _selectedBrandId = null;
            _minPrice = null;
            _maxPrice = null;
          });
          Navigator.of(context).pop();
          _loadPage(page: 1);
        },
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeHeader(),

          // HEADER sous-catégorie + bouton retour
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                // bouton retour
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.16),
                      ),
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.subCategory.name,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // contenu
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildControlsRow(context),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _buildProductsArea(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // barre de contrôle (filtres / vue / tri)
  Widget _buildControlsRow(BuildContext context) {
    return Row(
      children: [
        // bouton filtres dans un joli container
        InkWell(
          onTap: () => _scaffoldKey.currentState!.openDrawer(),
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white.withOpacity(0.18)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.tune_rounded, color: Colors.white, size: 18),
                SizedBox(width: 6),
                Text(
                  'Filtres',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),

        // vue (grid / list)
        Row(
          children: [
            _ViewToggleButton(
              icon: Icons.grid_view_rounded,
              active: _view == _ViewMode.grid,
              onTap: () => _changeView(_ViewMode.grid),
            ),
            const SizedBox(width: 8),
            _ViewToggleButton(
              icon: Icons.view_list_rounded,
              active: _view == _ViewMode.list,
              onTap: () => _changeView(_ViewMode.list),
            ),
          ],
        ),
        const SizedBox(width: 18),

        // tri
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _sort,
              dropdownColor: const Color(0xFF020617),
              icon: const Icon(Icons.expand_more, color: Colors.white70),
              style: const TextStyle(color: Colors.white, fontSize: 13),
              onChanged: _changeSort,
              items: const [
                DropdownMenuItem(
                  value: '-createdAt',
                  child: Text('Les plus récents'),
                ),
                DropdownMenuItem(
                  value: 'price',
                  child: Text('Prix le plus bas'),
                ),
                DropdownMenuItem(
                  value: '-price',
                  child: Text('Prix le plus élevé'),
                ),
                DropdownMenuItem(
                  value: '-ratingAvg',
                  child: Text('Meilleures notes'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductsArea() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Text(
          _error!,
          style: const TextStyle(color: AppColors.danger),
        ),
      );
    }

    if (_products.isEmpty) {
      return Center(
        child: Text(
          'Aucun produit pour cette sous-catégorie.',
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: AppColors.muted),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (_view == _ViewMode.list) {
                // LISTE
                return ListView.separated(
                  itemCount: _products.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final p = _products[index];
                    return _ProductListCard(
                      product: p,
                      onTap: () => _openDetail(p),
                    );
                  },
                );
              } else {
                // GRILLE
                final width = constraints.maxWidth;
                int crossAxisCount = 2;
                if (width > 1300) {
                  crossAxisCount = 4;
                } else if (width > 1000) {
                  crossAxisCount = 3;
                }

                return GridView.builder(
                  itemCount: _products.length,
                  gridDelegate:
                  SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (context, index) {
                    final p = _products[index];
                    return _ProductGridCard(
                      product: p,
                      onTap: () => _openDetail(p),
                    );
                  },
                );
              }
            },
          ),
        ),
        const SizedBox(height: 10),
        _buildPagination(),
      ],
    );
  }

  Widget _buildPagination() {
    Widget _buildPageButton(
        IconData icon, String text, bool isNext, VoidCallback? onPressed) {
      final enabled = onPressed != null;

      return TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: Colors.white,
          disabledForegroundColor:
          AppColors.muted.withOpacity(0.5),
          backgroundColor: Colors.white.withOpacity(0.04),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(
              color: enabled
                  ? Colors.white.withOpacity(0.2)
                  : Colors.white.withOpacity(0.05),
            ),
          ),
          padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        onPressed: onPressed,
        icon: isNext ? const SizedBox.shrink() : Icon(icon, size: 18),
        label: Text(text),
        iconAlignment: isNext ? IconAlignment.end : IconAlignment.start,
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Page $_page / $_totalPages',
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        const SizedBox(width: 16),
        _buildPageButton(
          Icons.chevron_left,
          'Précédent',
          false,
          _page > 1 && !_loading ? () => _loadPage(page: _page - 1) : null,
        ),
        const SizedBox(width: 6),
        _buildPageButton(
          Icons.chevron_right,
          'Suivant',
          true,
          _page < _totalPages && !_loading ? () => _loadPage(page: _page + 1) : null,
        ),
      ],
    );
  }

  void _openDetail(ProductSummary p) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(summary: p),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
//  BOUTON VUE (grille / liste)
// ---------------------------------------------------------------------------

class _ViewToggleButton extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _ViewToggleButton({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = active
        ? Colors.white.withOpacity(0.18)
        : Colors.white.withOpacity(0.04);
    final border = active
        ? Colors.cyanAccent.withOpacity(0.9)
        : Colors.white.withOpacity(0.12);
    final color = active ? Colors.white : Colors.white70;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: border),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
//  CARTES PRODUITS - GRILLE
// ---------------------------------------------------------------------------

class _ProductGridCard extends StatelessWidget {
  final ProductSummary product;
  final VoidCallback onTap;

  const _ProductGridCard({
    required this.product,
    required this.onTap,
  });

  int? _discountPercent() {
    if (product.oldPrice == null || product.oldPrice! <= product.price) {
      return null;
    }
    final diff = product.oldPrice! - product.price;
    final pct = (diff / product.oldPrice! * 100);
    return pct.round();
  }

  @override
  Widget build(BuildContext context) {
    final img = product.imageUrl;
    final discount = _discountPercent();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0B1730),
              Color(0xFF020617),
            ],
          ),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
          boxShadow: const [
            BoxShadow(
              blurRadius: 20,
              offset: Offset(0, 12),
              color: Colors.black54,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGE + BADGES
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: img == null || img.trim().isEmpty
                          ? Container(color: Colors.black26)
                          : Image.network(
                        img,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(color: Colors.black26),
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.05),
                              Colors.black.withOpacity(0.55),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Remise %
                    if (discount != null)
                      Positioned(
                        left: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.orangeAccent.withOpacity(0.95),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(18),
                              bottomRight: Radius.circular(16),
                            ),
                          ),
                          child: Text(
                            '-$discount%',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    // NOUVEAU
                    if (product.isNew)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: const BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(16),
                              bottomLeft: Radius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'NOUVEAU',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    // EN STOCK
                    Positioned(
                      left: 12,
                      bottom: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.greenAccent.withOpacity(0.8),
                          ),
                        ),
                        child: const Text(
                          'EN STOCK',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.greenAccent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // INFOS
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _RatingRow(
                    rating: product.ratingAvg,
                    count: product.ratingCount,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '${product.price.toStringAsFixed(0)} ${product.currency}',
                        style: const TextStyle(
                          color: Colors.cyanAccent,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (product.oldPrice != null)
                        Text(
                          '${product.oldPrice!.toStringAsFixed(0)} ${product.currency}',
                          style: TextStyle(
                            color: Colors.redAccent.withOpacity(0.9),
                            fontSize: 12,
                            decoration: TextDecoration.lineThrough,
                            decorationThickness: 1.4,
                            decorationColor:
                            Colors.redAccent.withOpacity(0.9),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
//  CARTES PRODUITS - LISTE
// ---------------------------------------------------------------------------

class _ProductListCard extends StatelessWidget {
  final ProductSummary product;
  final VoidCallback onTap;

  const _ProductListCard({
    required this.product,
    required this.onTap,
  });

  int? _discountPercent() {
    if (product.oldPrice == null || product.oldPrice! <= product.price) {
      return null;
    }
    final diff = product.oldPrice! - product.price;
    final pct = (diff / product.oldPrice! * 100);
    return pct.round();
  }

  @override
  Widget build(BuildContext context) {
    final img = product.imageUrl;
    final discount = _discountPercent();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: AppColors.card.withOpacity(0.98),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            // IMAGE + BADGES
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(18),
              ),
              child: Stack(
                children: [
                  Container(
                    width: 160,
                    height: double.infinity,
                    color: Colors.black26,
                    child: img == null || img.trim().isEmpty
                        ? const Icon(Icons.image, color: Colors.white38)
                        : Image.network(
                      img,
                      width: 160,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                      const Icon(Icons.image,
                          color: Colors.white38),
                    ),
                  ),
                  if (discount != null)
                    Positioned(
                      left: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.orangeAccent.withOpacity(0.95),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(18),
                            bottomRight: Radius.circular(16),
                          ),
                        ),
                        child: Text(
                          '-$discount%',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  if (product.isNew)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: const BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(16),
                            bottomLeft: Radius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'NOUVEAU',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // INFOS
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(
                    right: 12, top: 10, bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _RatingRow(
                      rating: product.ratingAvg,
                      count: product.ratingCount,
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${product.price.toStringAsFixed(0)} ${product.currency}',
                                  style: const TextStyle(
                                    color: Colors.cyanAccent,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (product.oldPrice != null)
                                  Text(
                                    '${product.oldPrice!.toStringAsFixed(0)} ${product.currency}',
                                    style: TextStyle(
                                      color: Colors.redAccent
                                          .withOpacity(0.9),
                                      fontSize: 13,
                                      decoration:
                                      TextDecoration.lineThrough,
                                      decorationThickness: 1.6,
                                      decorationColor: Colors
                                          .redAccent
                                          .withOpacity(0.9),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding:
                              const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.greenAccent
                                    .withOpacity(0.18),
                                borderRadius:
                                BorderRadius.circular(999),
                                border: Border.all(
                                  color: Colors.greenAccent
                                      .withOpacity(0.8),
                                ),
                              ),
                              child: const Text(
                                'EN STOCK',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.greenAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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

// ---------------------------------------------------------------------------
//  RATING 5 ÉTOILES
// ---------------------------------------------------------------------------

class _RatingRow extends StatelessWidget {
  final double rating;
  final int count;

  const _RatingRow({
    required this.rating,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ...List.generate(5, (i) {
          final starIndex = i + 1;
          final value = (rating - i).clamp(0.0, 1.0);
          final isHalf = value >= 0.25 && value < 0.75;

          return Icon(
            isHalf
                ? Icons.star_half_rounded
                : (rating >= starIndex - 0.25
                ? Icons.star_rounded
                : Icons.star_border_rounded),
            size: 14,
            color: Colors.amber,
          );
        }),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '($count)',
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
//  FILTERS DRAWER
// ---------------------------------------------------------------------------

class _FiltersDrawer extends StatefulWidget {
  final List<BrandFilterItem> brands;
  final String? selectedBrandId;
  final double? minPrice;
  final double? maxPrice;
  final Function(String? brandId, double? min, double? max) onApply;
  final VoidCallback onReset;

  const _FiltersDrawer({
    required this.brands,
    required this.selectedBrandId,
    required this.minPrice,
    required this.maxPrice,
    required this.onApply,
    required this.onReset,
  });

  @override
  State<_FiltersDrawer> createState() => _FiltersDrawerState();
}

class _FiltersDrawerState extends State<_FiltersDrawer> {
  String? _brand;
  double _min = 0;
  double _max = 1000;
  final double _sliderMax = 1000;

  @override
  void initState() {
    super.initState();
    _brand = widget.selectedBrandId;
    _min = widget.minPrice ?? 0;
    _max = widget.maxPrice ?? _sliderMax;
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 280,
      backgroundColor: const Color(0xFF020617),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              // header
              Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Filtres",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  InkWell(
                    borderRadius:
                    BorderRadius.circular(999),
                    onTap: () =>
                        Navigator.of(context).pop(),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.white
                            .withOpacity(0.06),
                        borderRadius:
                        BorderRadius.circular(999),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // section prix (en haut, moins de vide)
              const Text(
                "Prix",
                style: TextStyle(
                    color: AppColors.muted, fontSize: 13),
              ),
              const SizedBox(height: 10),
              Text(
                "${_min.toStringAsFixed(0)} DT  —  ${_max.toStringAsFixed(0)} DT",
                style: const TextStyle(
                    color: Colors.white, fontSize: 14),
              ),
              RangeSlider(
                values: RangeValues(_min, _max),
                min: 0,
                max: _sliderMax,
                activeColor: Colors.cyanAccent,
                inactiveColor: Colors.white12,
                onChanged: (v) {
                  setState(() {
                    _min = v.start;
                    _max = v.end;
                  });
                },
              ),
              const SizedBox(height: 16),

              // section marques
              const Text(
                "Marque",
                style: TextStyle(
                    color: AppColors.muted, fontSize: 13),
              ),
              const SizedBox(height: 10),

              // scroll si beaucoup de marques, sinon compact
              Flexible(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _brandIconChip(
                        label: "Toutes",
                        id: null,
                        iconUrl: null,
                        isAll: true,
                      ),
                      ...widget.brands.map(
                            (b) => _brandIconChip(
                          label: b.name,
                          id: b.id,
                          iconUrl: b.iconUrl,
                          isAll: false,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // boutons en bas
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyanAccent,
                  minimumSize:
                  const Size(double.infinity, 44),
                ),
                onPressed: () =>
                    widget.onApply(_brand, _min, _max),
                child: const Text(
                  "Appliquer",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: widget.onReset,
                style: TextButton.styleFrom(
                  minimumSize:
                  const Size(double.infinity, 40),
                ),
                child: const Text(
                  "Réinitialiser",
                  style:
                  TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Chip marque avec icône seulement
  Widget _brandIconChip({
    required String label,
    required String? id,
    required String? iconUrl,
    required bool isAll,
  }) {
    final active = _brand == id ||
        (isAll && _brand == null);

    Widget avatar;
    if (isAll) {
      avatar = const Icon(
        Icons.apps_rounded,
        size: 18,
        color: Colors.white,
      );
    } else if (iconUrl != null &&
        iconUrl.trim().isNotEmpty) {
      avatar = ClipOval(
        child: Image.network(
          iconUrl,
          width: 26,
          height: 26,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.image_not_supported_outlined,
            size: 18,
            color: Colors.white,
          ),
        ),
      );
    } else {
      avatar = const Icon(
        Icons.circle,
        size: 18,
        color: Colors.white54,
      );
    }

    return InkWell(
      onTap: () => setState(() => _brand = id),
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: active
              ? Colors.cyanAccent.withOpacity(0.2)
              : Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active
                ? Colors.cyanAccent
                : Colors.white.withOpacity(0.18),
          ),
        ),
        alignment: Alignment.center,
        child: avatar,
      ),
    );
  }
}
