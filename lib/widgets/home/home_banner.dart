import 'package:flutter/material.dart';

import '../../../theme_4tek.dart';
import '../../models/category_summary.dart';
import '../../models/sub_category_summary.dart';
import '../../screens/sub_category_products_screen.dart';
import '../../services/category_service.dart';
import '../../services/sub_category_service.dart';

class HomeBannerStub extends StatefulWidget {
  const HomeBannerStub({super.key});

  @override
  State<HomeBannerStub> createState() => _HomeBannerStubState();
}

class _HomeBannerStubState extends State<HomeBannerStub> {
  final _catService = const CategoryService();
  final _subService = const SubCategoryService();
  final PageController _pageController = PageController();

  bool _loading = true;
  String? _error;
  List<SubCategorySummary> _slides = [];
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadSlides();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadSlides() async {
    try {
      // 1) on récupère des catégories "populaires"
      final List<CategorySummary> cats =
      await _catService.fetchPopularCategories(limit: 8);

      // 2) pour chaque catégorie, on récupère ses sous-catégories
      final futures = cats.map((c) async {
        try {
          return await _subService.fetchByCategory(c.id);
        } catch (_) {
          return <SubCategorySummary>[];
        }
      }).toList();

      final subsArrays = await Future.wait(futures);

      // 3) on aplatit + filtre : active + au moins 1 banner non vide
      final allSubs = subsArrays
          .expand((e) => e)
          .where((s) =>
      s.isActive &&
          s.banners.isNotEmpty &&
          s.banners.any((b) => b.trim().isNotEmpty))
          .toList();

      // 4) random + max 5
      allSubs.shuffle();
      final selected = allSubs.take(5).toList();

      if (!mounted) return;
      setState(() {
        _slides = selected;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _goPrev() {
    if (_slides.isEmpty) return;
    final target = (_currentIndex - 1 + _slides.length) % _slides.length;
    _animateTo(target);
  }

  void _goNext() {
    if (_slides.isEmpty) return;
    final target = (_currentIndex + 1) % _slides.length;
    _animateTo(target);
  }

  void _animateTo(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Cas loading
    if (_loading) {
      return Container(
        height: 160,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.25),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.cyanAccent),
          ),
        ),
      );
    }

    // Cas erreur ou aucun slide
    if (_slides.isEmpty) {
      return Container(
        height: 160,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.35),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Center(
          child: Text(
            _error != null
                ? 'Impossible de charger les promotions.'
                : 'Aucune bannière disponible pour le moment.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.muted,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Container(
      height: 190, // ✅ hauteur FIXE, ne change jamais
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.black.withOpacity(0.6),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // --- SLIDER ---
          PageView.builder(
            controller: _pageController,
            itemCount: _slides.length,
            onPageChanged: (i) {
              setState(() => _currentIndex = i);
            },
            itemBuilder: (context, index) {
              final sub = _slides[index];
              final bannerUrl = sub.banners.firstWhere(
                    (b) => b.trim().isNotEmpty,
                orElse: () => '',
              );

              return GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          SubCategoryProductsScreen(subCategory: sub),
                    ),
                  );
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // ✅ L'image remplit TOUJOURS le banner,
                    // sans changer sa hauteur (Positioned.fill + BoxFit.cover)
                    Positioned.fill(
                      child: bannerUrl.isNotEmpty
                          ? Image.network(
                        bannerUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(color: Colors.black26),
                      )
                          : Container(color: Colors.black26),
                    ),

                    // gradient pour lisibilité du texte
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color(0xCC020617),
                            Color(0x00020617),
                          ],
                        ),
                      ),
                    ),

                    // contenu
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  sub.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 80),

                              ],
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

          // --- Bouton gauche ---
          Align(
            alignment: Alignment.centerLeft,
            child: _arrowButton(Icons.chevron_left, _goPrev),
          ),

          // --- Bouton droit ---
          Align(
            alignment: Alignment.centerRight,
            child: _arrowButton(Icons.chevron_right, _goNext),
          ),

          // --- Petits indicateurs ---
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (i) {
                final active = i == _currentIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 18 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: active
                        ? Colors.cyanAccent
                        : Colors.white.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(999),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _arrowButton(IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.35),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withOpacity(0.4),
              width: 0.7,
            ),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}
