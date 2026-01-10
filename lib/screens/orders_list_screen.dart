// lib/screens/orders_list_screen.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io' show File;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

import '../auth/auth_manager.dart';
import '../theme_4tek.dart';
import '../widgets/home/home_header.dart';
import '../services/orders_service.dart';
import '../models/order_summary.dart';

class OrdersListScreen extends StatefulWidget {
  const OrdersListScreen({super.key});

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen> {
  final _ordersService = const OrdersService();
  late VoidCallback _authListener;

  bool _loading = true;
  String? _error;
  List<OrderSummary> _orders = [];
  int _total = 0;
  int _page = 1;
  int _pageSize = 20;

  @override
  void initState() {
    super.initState();

    // 🔁 Auto-refresh quand l'user se connecte / déconnecte
    _authListener = () {
      if (!mounted) return;

      if (authManager.isLoggedIn) {
        // user vient de se connecter => reload commandes
        _loadOrders(page: 1);
      } else {
        // user déconnecté => on vide la liste
        setState(() {
          _orders = [];
          _total = 0;
        });
      }
    };

    authManager.addListener(_authListener);

    // premier chargement : seulement si déjà connecté
    if (authManager.isLoggedIn) {
      _loadOrders();
    } else {
      _loading = false;
    }
  }

  @override
  void dispose() {
    authManager.removeListener(_authListener);
    super.dispose();
  }

  Future<void> _loadOrders({int page = 1}) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result =
      await _ordersService.mine(page: page, pageSize: _pageSize);
      setState(() {
        _orders = result.items;
        _total = result.total;
        _page = result.page;
        _pageSize = result.pageSize;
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

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'nouvelle':
        return Colors.orangeAccent;
      case 'paid':
      case 'paye':
      case 'paid_out':
        return Colors.greenAccent;
      case 'shipped':
      case 'livree':
        return Colors.lightBlueAccent;
      case 'cancelled':
      case 'canceled':
      case 'annulee':
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'En attente';
      case 'paid':
        return 'Payée';
      case 'shipped':
        return 'Expédiée';
      case 'cancelled':
      case 'canceled':
        return 'Annulée';
      default:
        return status;
    }
  }

  void _openOrderDetails(OrderSummary order) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (ctx, scrollController) {
            final dateStr = order.createdAt != null
                ? '${order.createdAt!.day.toString().padLeft(2, '0')}/'
                '${order.createdAt!.month.toString().padLeft(2, '0')}/'
                '${order.createdAt!.year} '
                '${order.createdAt!.hour.toString().padLeft(2, '0')}:'
                '${order.createdAt!.minute.toString().padLeft(2, '0')}'
                : 'Date inconnue';

            final statusColor = _statusColor(order.status);
            final statusLabel = _statusLabel(order.status);

            return Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border.all(color: Colors.white.withOpacity(0.12)),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 30,
                    offset: Offset(0, -16),
                    color: Colors.black54,
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                children: [
                  // petit "handle"
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12, top: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  // header commande
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Commande #${order.number ?? order.id}', // 👈 ici

                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: statusColor.withOpacity(0.7),
                          ),
                        ),
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      dateStr,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '${order.itemsCount} article(s)',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${order.total.toStringAsFixed(0)} TND',
                        style: const TextStyle(
                          color: Colors.cyanAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (order.note != null &&
                      order.note!.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        order.note!,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Divider(
                    height: 1,
                    color: Color(0xFF1E293B),
                  ),
                  const SizedBox(height: 8),

                  // Liste produits + récap frais de livraison
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: order.items.isEmpty
                              ? const Center(
                            child: Text(
                              'Aucun détail de produits pour cette commande.',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 13,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          )
                              : ListView.builder(
                            controller: scrollController,
                            itemCount: order.items.length,
                            itemBuilder: (ctx, index) {
                              final item = order.items[index];
                              return _OrderItemTile(item: item);
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        _OrderTotalsFooter(order: order),
                        const SizedBox(height: 4),
                        _InvoiceDownloadButton(order: order),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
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
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _buildBody(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error!,
              style: const TextStyle(color: AppColors.danger),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => _loadOrders(page: _page),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_orders.isEmpty) {
      return const Center(
        child: Text(
          'Tu n’as encore passé aucune commande.',
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 14,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadOrders(page: 1),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _orders.length,
        itemBuilder: (context, index) {
          final order = _orders[index];
          return _OrderCard(
            order: order,
            statusColor: _statusColor(order.status),
            statusLabel: _statusLabel(order.status),
            onTap: () => _openOrderDetails(order),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderSummary order;
  final Color statusColor;
  final String statusLabel;
  final VoidCallback onTap;

  const _OrderCard({
    required this.order,
    required this.statusColor,
    required this.statusLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = order.createdAt != null
        ? '${order.createdAt!.day.toString().padLeft(2, '0')}/'
        '${order.createdAt!.month.toString().padLeft(2, '0')}/'
        '${order.createdAt!.year} '
        '${order.createdAt!.hour.toString().padLeft(2, '0')}:'
        '${order.createdAt!.minute.toString().padLeft(2, '0')}'
        : 'Date inconnue';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card.withOpacity(0.97),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
          boxShadow: const [
            BoxShadow(
              blurRadius: 16,
              offset: Offset(0, 10),
              color: Colors.black54,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ligne 1 : ID + statut
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Commande #${order.number ?? order.id}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: statusColor.withOpacity(0.7)),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              dateStr,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  '${order.itemsCount} article(s)',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${order.total.toStringAsFixed(0)} TND',
                      style: const TextStyle(
                        color: Colors.cyanAccent,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (order.shippingFee > 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Livraison : ${order.shippingFee.toStringAsFixed(0)} TND',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            if (order.note != null && order.note!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                order.note!,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OrderItemTile extends StatelessWidget {
  final OrderItemSummary item;

  const _OrderItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final subtotal = item.subtotal;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          // image produit
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                ? Image.network(
              item.imageUrl!,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 48,
                height: 48,
                color: Colors.black26,
                child: const Icon(
                  Icons.image_not_supported,
                  color: Colors.white54,
                  size: 20,
                ),
              ),
            )
                : Container(
              width: 48,
              height: 48,
              color: Colors.black26,
              child: const Icon(
                Icons.image_not_supported,
                color: Colors.white54,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 10),
          // nom + qte
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Qté : ${item.qty}',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // prix + sous total
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${item.price.toStringAsFixed(0)} TND',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${subtotal.toStringAsFixed(0)} TND',
                style: const TextStyle(
                  color: Colors.cyanAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderTotalsFooter extends StatelessWidget {
  final OrderSummary order;

  const _OrderTotalsFooter({required this.order});

  @override
  Widget build(BuildContext context) {
    final shippingFee = order.shippingFee;
    final total = order.total;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white.withOpacity(0.02),
      ),
      child: Column(
        children: [
          if (shippingFee > 0) ...[
            Row(
              children: [
                const Text(
                  'Frais de livraison',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Text(
                  '${shippingFee.toStringAsFixed(0)} TND',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
          ],
          Row(
            children: [
              const Text(
                'Total commande',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${total.toStringAsFixed(0)} TND',
                style: const TextStyle(
                  color: Colors.cyanAccent,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
class _InvoiceDownloadButton extends StatelessWidget {
  final OrderSummary order;

  const _InvoiceDownloadButton({required this.order});

  bool get _canDownload {
    final s = order.status.toLowerCase();
    // à adapter à tes statuts backend
    return s == 'confirmed' ||
        s == 'paid' ||
        s == 'shipped' ||
        s == 'delivered';
  }

  Future<void> _openInvoice(BuildContext context) async {
    final id = order.id;
    final ordersService = const OrdersService();

    try {
      // 🌐 Web : on ouvre directement l'URL du PDF
      if (kIsWeb) {
        final uri = Uri.parse(
          'http://4tek.tn/v1/orders/$id/invoice.pdf',
        );

        final ok = await launchUrl(
          uri,
          webOnlyWindowName: '_blank',
        );

        if (!ok && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Impossible de télécharger la facture'),
            ),
          );
        }
        return;
      }

      // 📱 Mobile / Desktop : on télécharge puis on ouvre le fichier localement
      final bytes = await ordersService.downloadInvoicePdf(id);

      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/Facture-${order.number ?? order.id}.pdf',
      );

      await file.writeAsBytes(bytes, flush: true);

      final result = await OpenFilex.open(file.path);

      if (result.type != ResultType.done && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible d’ouvrir la facture'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du téléchargement de la facture: $e'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_canDownload) {
      return const SizedBox.shrink();
    }

    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        onPressed: () => _openInvoice(context),
        icon: const Icon(
          Icons.download,
          size: 18,
          color: Colors.cyanAccent,
        ),
        label: const Text(
          'Télécharger la facture (PDF)',
          style: TextStyle(
            color: Colors.cyanAccent,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
