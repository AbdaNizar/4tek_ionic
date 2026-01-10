import 'package:flutter/material.dart';

import '../theme_4tek.dart';
import '../models/product_summary.dart';
import '../services/search_service.dart';
import '../widgets/home/home_products_carousel.dart';
import '../widgets/home/home_header.dart';

class SearchResultsScreen extends StatefulWidget {
  final String initialQuery;
  const SearchResultsScreen({super.key, required this.initialQuery});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final _searchService = SearchService();
  late Future<List<ProductSummary>> _future;
  late String _currentQuery;

  @override
  void initState() {
    super.initState();
    _currentQuery = widget.initialQuery;
    _future = _fetchProducts(_currentQuery);
  }

  Future<List<ProductSummary>> _fetchProducts(String q) async {
    final raw = await _searchService.suggest(q);
    return raw
        .map((e) => ProductSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      // on laisse resizeToAvoidBottomInset à true (par défaut)
      body: Column(
        children: [
          // 🔹 Même header que la Home, mais dans le body
          const HomeHeader(),

          // 🔹 Contenu principal
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: FutureBuilder<List<ProductSummary>>(
                future: _future,
                builder: (context, snapshot) {
                  // LOADING
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  // ERREUR
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Erreur: ${snapshot.error}',
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    );
                  }

                  final results = snapshot.data ?? [];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🔹 Barre de titre + retour
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Résultats de recherche',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                if (_currentQuery.isNotEmpty)
                                  const SizedBox(height: 2),
                                if (_currentQuery.isNotEmpty)
                                  Text(
                                    '"$_currentQuery"',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                      color: AppColors.muted,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // 0 RESULTAT
                      if (results.isEmpty)
                        Expanded(
                          child: Center(
                            child: Text(
                              'Aucun produit trouvé.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: AppColors.muted),
                            ),
                          ),
                        )
                      else
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 🔹 Résumé du nombre de produits
                              Text(
                                '${results.length} produit${results.length > 1 ? 's' : ''} trouvé${results.length > 1 ? 's' : ''}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                              const SizedBox(height: 8),

                              // 🔹 Grille de produits
                              Expanded(
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final width = constraints.maxWidth;
                                    int crossAxisCount = 2;
                                    if (width > 1300) {
                                      crossAxisCount = 4;
                                    } else if (width > 900) {
                                      crossAxisCount = 3;
                                    }

                                    return GridView.builder(
                                      gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: crossAxisCount,
                                        mainAxisSpacing: 12,
                                        crossAxisSpacing: 12,
                                        childAspectRatio: 0.7,
                                      ),
                                      itemCount: results.length,
                                      itemBuilder: (context, index) {
                                        return ProductCard(
                                          product: results[index],
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
