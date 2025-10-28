import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../models/order_model.dart';
// import '../../services/order_service.dart';
import '../../config/api_config.dart';

class OrderDetailsScreen extends StatefulWidget {
  final OrderModel order;

  const OrderDetailsScreen({
    super.key,
    required this.order,
  });

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> with SingleTickerProviderStateMixin {
  // OrderService non utilisé ici car nous recevons déjà l'objet OrderModel
  OrderModel? _order;
  bool _isLoading = true;
  String? _error;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  Timer? _refreshTimer;

  String _effectivePaymentStatus(OrderModel o) {
    if (o.paymentStatus == 'paid') return 'paid';
    if ((o.status == 'delivered') && (o.paymentMethod == 'cash_on_delivery')) {
      return 'paid';
    }
    return o.paymentStatus ?? 'pending';
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
    _loadOrderDetails();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadOrderDetails() async {
    setState(() {
      _isLoading = false;
      _order = widget.order;
    });
    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Détails de la commande'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Recharger la page en retournant à la liste des commandes
              Navigator.pop(context, true); // true = besoin de rafraîchir
            },
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorState()
              : RefreshIndicator(
                  onRefresh: () async {
                    // Retourner à la liste des commandes pour recharger
                    Navigator.pop(context, true);
                  },
                  child: _buildOrderDetails(),
                ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingLarge),
              decoration: BoxDecoration(
                color: AppColors.errorLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                color: AppColors.error,
                size: 64,
              ),
            ),
            const SizedBox(height: AppSizes.space4),
            Text(
              'Erreur de chargement',
              style: AppTextStyles.headlineMedium.copyWith(color: AppColors.textDark),
            ),
            const SizedBox(height: AppSizes.space2),
            Text(
              _error!,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.space4),
            ElevatedButton(
              onPressed: _loadOrderDetails,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderDetails() {
    if (_order == null) return const SizedBox.shrink();

    return FadeTransition(
      opacity: _fadeAnimation,
      child: RefreshIndicator(
        onRefresh: _loadOrderDetails,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header avec numéro et statut
              _buildOrderHeader(),
              
              const SizedBox(height: AppSizes.space2),
              
              // Suivi de commande (Timeline)
              _buildOrderTimeline(),
              
              const SizedBox(height: AppSizes.space2),
              
              // Informations de livraison
              _buildDeliveryInfo(),
              
              const SizedBox(height: AppSizes.space2),
              
              // Articles commandés
              _buildOrderItems(),
              
              const SizedBox(height: AppSizes.space2),
              
              // Résumé de paiement
              _buildPaymentSummary(),
              
              const SizedBox(height: AppSizes.space6),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderHeader() {
    return Container(
      margin: const EdgeInsets.all(AppSizes.paddingMedium),
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                ),
                child: const Icon(
                  Icons.shopping_bag,
                  color: AppColors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSizes.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Commande',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: AppColors.white.withOpacity(0.9),
                      ),
                    ),
                    Text(
                      '#${_order!.orderNumber}',
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(),
            ],
          ),
          const SizedBox(height: AppSizes.space3),
          Divider(color: AppColors.white.withOpacity(0.3)),
          const SizedBox(height: AppSizes.space3),
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                color: AppColors.white.withOpacity(0.9),
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                Helpers.formatDateTime(_order!.createdAt ?? DateTime.now()),
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.white.withOpacity(0.9),
                ),
              ),
              const Spacer(),
              Icon(
                Icons.account_balance_wallet,
                color: AppColors.white.withOpacity(0.9),
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                _getPaymentMethodLabel(_order!.paymentMethod),
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.white.withOpacity(0.9),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    final statusColor = _getStatusColor(_order!.status);
    final statusIcon = _getStatusIcon(_order!.status);
    
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon, color: statusColor, size: 16),
          const SizedBox(width: 4),
          Text(
            _order!.statusLabel,
            style: AppTextStyles.labelMedium.copyWith(
              color: statusColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderTimeline() {
    // ✅ Si la commande est annulée, afficher un tracking différent
    if (_order!.status == 'cancelled') {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: AppSizes.paddingMedium),
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
          boxShadow: AppShadows.shadowMD,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Suivi de commande',
              style: AppTextStyles.headlineSmall.copyWith(
                color: AppColors.textDark,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSizes.space4),
            _buildTimelineItem(
              'Commande enregistrée',
              'Votre commande a été enregistrée',
              true,
              isFirst: true,
              date: _order!.createdAt,
            ),
            _buildTimelineItem(
              'Annulée',
              'Cette commande a été annulée par le vendeur',
              true,
              isLast: true,
              isCancelled: true,
              date: _order!.updatedAt,
            ),
          ],
        ),
      );
    }
    
    // ✅ Tracking normal pour les commandes non annulées
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSizes.paddingMedium),
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        boxShadow: AppShadows.shadowMD,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Suivi de commande',
            style: AppTextStyles.headlineSmall.copyWith(
              color: AppColors.textDark,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSizes.space4),
          _buildTimelineItem(
            'En attente',
            'Votre commande a été enregistrée et est en attente de traitement',
            _order!.status == 'pending',
            isFirst: true,
            date: _order!.createdAt,
          ),
          _buildTimelineItem(
            'En préparation',
            'Votre commande est en cours de préparation par le vendeur',
            _order!.status == 'processing' || _order!.status == 'shipped' || _order!.status == 'delivered',
          ),
          _buildTimelineItem(
            'Livrée & Payée',
            'Commande livrée avec succès et paiement effectué',
            _order!.status == 'delivered',
            isLast: true,
            date: _order!.deliveredAt,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    String title,
    String subtitle,
    bool isCompleted, {
    bool isFirst = false,
    bool isLast = false,
    bool isCancelled = false, // ✅ Paramètre pour identifier les commandes annulées
    DateTime? date,
  }) {
    // ✅ Couleur rouge pour les commandes annulées
    final statusColor = isCancelled ? AppColors.error : (isCompleted ? AppColors.success : AppColors.grey300);
    
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          Column(
            children: [
              if (!isFirst)
                Container(
                  width: 2,
                  height: 20,
                  color: statusColor,
                ),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: statusColor,
                    width: 2,
                  ),
                ),
                child: isCompleted
                    ? Icon(
                        isCancelled ? Icons.close : Icons.check, // ✅ Icône X pour annulée
                        color: AppColors.white,
                        size: 16,
                      )
                    : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: statusColor,
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSizes.space3),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: isCompleted ? AppColors.textDark : AppColors.textLight,
                      fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: isCompleted ? AppColors.textMedium : AppColors.textLight,
                    ),
                  ),
                  if (date != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      Helpers.formatDateTime(date),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryInfo() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSizes.paddingMedium),
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        boxShadow: AppShadows.shadowMD,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                ),
                child: const Icon(
                  Icons.location_on,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSizes.space3),
              Text(
                'Adresse de livraison',
                style: AppTextStyles.headlineSmall.copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.space3),
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingMedium),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.person,
                      color: AppColors.textMedium,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _order!.shippingName.isNotEmpty ? _order!.shippingName : 'Non spécifié',
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.phone,
                      color: AppColors.textMedium,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _order!.shippingPhone.isNotEmpty ? _order!.shippingPhone : 'Non spécifié',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.home,
                      color: AppColors.textMedium,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${_order!.shippingAddress.isNotEmpty ? _order!.shippingAddress : 'Non spécifié'}, ${_order!.shippingCity}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textMedium,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItems() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSizes.paddingMedium),
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        boxShadow: AppShadows.shadowMD,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                ),
                child: const Icon(
                  Icons.inventory_2,
                  color: AppColors.secondary,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSizes.space3),
              Text(
                'Articles (${_order!.items?.length ?? 0})',
                style: AppTextStyles.headlineSmall.copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.space4),
          ...(_order!.items ?? []).map((item) => _buildOrderItem(item)).toList(),
        ],
      ),
    );
  }

  Widget _buildOrderItem(OrderItemModel item) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingMedium),
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Row(
        children: [
          // Image du produit
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
            child: CachedNetworkImage(
              imageUrl: item.productImage ?? '', // ✅ product_image contient déjà l'URL complète
              width: 60,
              height: 60,
              fit: BoxFit.contain, // ✅ Contain au lieu de cover
              memCacheWidth: 120,
              memCacheHeight: 120,
              placeholder: (context, url) => Container(
                width: 60,
                height: 60,
                color: AppColors.grey200,
                child: const Icon(Icons.image, color: AppColors.grey400),
              ),
              errorWidget: (context, url, error) => Container(
                width: 60,
                height: 60,
                color: AppColors.grey200,
                child: const Icon(Icons.broken_image, color: AppColors.grey400),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.space3),
          // Informations du produit
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'Qté: ${item.quantity}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textMedium,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '×',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textLight,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      Helpers.formatPrice(item.price),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textMedium,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Prix total
          Text(
            Helpers.formatPrice(item.price * item.quantity),
            style: AppTextStyles.titleMedium.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSummary() {
    final subtotal = _order!.total;
    const shipping = 0.0; // À adapter selon vos besoins
    final total = _order!.total;
    final paymentStatus = _effectivePaymentStatus(_order!);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSizes.paddingMedium),
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        boxShadow: AppShadows.shadowMD,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                ),
                child: const Icon(
                  Icons.receipt_long,
                  color: AppColors.accent,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSizes.space3),
              Text(
                'Résumé du paiement',
                style: AppTextStyles.headlineSmall.copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.space4),
          _buildPriceRow('Sous-total', subtotal),
          const SizedBox(height: AppSizes.space2),
          _buildPriceRow('Frais de livraison', shipping),
          const SizedBox(height: AppSizes.space3),
          Divider(color: AppColors.grey300),
          const SizedBox(height: AppSizes.space3),
          Row(
            children: [
              Text(
                'Total',
                style: AppTextStyles.headlineMedium.copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                Helpers.formatPrice(total),
                style: AppTextStyles.headlineMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.space3),
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingMedium),
            decoration: BoxDecoration(
              color: _getPaymentStatusColor(paymentStatus).withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
              border: Border.all(
                color: _getPaymentStatusColor(paymentStatus).withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _getPaymentStatusIcon(paymentStatus),
                  color: _getPaymentStatusColor(paymentStatus),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Statut: ${_getPaymentStatusLabel(paymentStatus)}',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: _getPaymentStatusColor(paymentStatus),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, double price) {
    return Row(
      children: [
        Text(
          label,
          style: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.textMedium,
          ),
        ),
        const Spacer(),
        Text(
          Helpers.formatPrice(price),
          style: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // Helper methods
  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'processing':
        return AppColors.info;
      case 'shipped':
        return AppColors.secondary;
      case 'delivered':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.textLight;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.schedule;
      case 'processing':
        return Icons.autorenew;
      case 'shipped':
        return Icons.local_shipping;
      case 'delivered':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  Color _getPaymentStatusColor(String? status) {
    switch (status) {
      case 'paid':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'failed':
        return AppColors.error;
      default:
        return AppColors.textLight;
    }
  }

  IconData _getPaymentStatusIcon(String? status) {
    switch (status) {
      case 'paid':
        return Icons.check_circle;
      case 'pending':
        return Icons.schedule;
      case 'failed':
        return Icons.error;
      default:
        return Icons.help_outline;
    }
  }

  String _getPaymentStatusLabel(String? status) {
    switch (status) {
      case 'paid':
        return 'Payé';
      case 'pending':
        return 'En attente';
      case 'failed':
        return 'Échoué';
      default:
        return 'Non payé';
    }
  }

  String _getPaymentMethodLabel(String? method) {
    switch (method) {
      case 'mobile_money':
        return 'Mobile Money';
      case 'cash_on_delivery':
        return 'À la livraison';
      case 'card':
        return 'Carte bancaire';
      default:
        return 'Non spécifié';
    }
  }
}