import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/payment_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../payment/payment_history_screen.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  @override
  void initState() {
    super.initState();
    // Charger l'historique des paiements au démarrage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PaymentProvider>().loadPaymentHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paiements'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section des méthodes de paiement disponibles
            _buildPaymentMethodsSection(),
            
            const SizedBox(height: AppSizes.paddingLarge),
            
            // Section de l'historique des paiements
            _buildPaymentHistorySection(),
            
            const SizedBox(height: AppSizes.paddingLarge),
            
            // Section d'aide
            _buildHelpSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodsSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Méthodes de paiement disponibles',
            style: AppTextStyles.h3.copyWith(
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSizes.paddingMedium),
          
          // Orange Money
          _buildPaymentMethodCard(
            icon: Icons.phone_android,
            title: 'Orange Money',
            description: 'Paiement sécurisé avec Orange Money',
            color: Colors.orange,
            isAvailable: true,
          ),
          
          const SizedBox(height: AppSizes.paddingMedium),
          
          // MTN Money
          _buildPaymentMethodCard(
            icon: Icons.phone_android,
            title: 'MTN Money',
            description: 'Paiement sécurisé avec MTN Money',
            color: Colors.yellow.shade700,
            isAvailable: true,
          ),
          
          const SizedBox(height: AppSizes.paddingMedium),
          
          // Moov Money
          _buildPaymentMethodCard(
            icon: Icons.phone_android,
            title: 'Moov Money',
            description: 'Paiement sécurisé avec Moov Money',
            color: Colors.blue,
            isAvailable: true,
          ),
          
          const SizedBox(height: AppSizes.paddingMedium),
          
          // Paiement à la livraison
          _buildPaymentMethodCard(
            icon: Icons.money,
            title: 'Paiement à la livraison',
            description: 'Payez en espèces lors de la livraison',
            color: AppColors.success,
            isAvailable: true,
          ),
          
          const SizedBox(height: AppSizes.paddingMedium),
          
          // Carte bancaire
          _buildPaymentMethodCard(
            icon: Icons.credit_card,
            title: 'Carte bancaire',
            description: 'Paiement sécurisé par carte bancaire',
            color: AppColors.primary,
            isAvailable: false,
            comingSoon: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required bool isAvailable,
    bool comingSoon = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      decoration: BoxDecoration(
        color: isAvailable ? color.withOpacity(0.1) : AppColors.textLight.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
        border: Border.all(
          color: isAvailable ? color.withOpacity(0.3) : AppColors.textLight.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isAvailable ? color.withOpacity(0.2) : AppColors.textLight.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
            ),
            child: Icon(
              icon,
              color: isAvailable ? color : AppColors.textLight,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSizes.paddingMedium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isAvailable ? AppColors.textDark : AppColors.textLight,
                      ),
                    ),
                    if (comingSoon) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warning,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Bientôt',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isAvailable ? AppColors.textMedium : AppColors.textLight.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            isAvailable ? Icons.check_circle : Icons.lock,
            color: isAvailable ? AppColors.success : AppColors.textLight,
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentHistorySection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Historique des paiements',
                style: AppTextStyles.h3.copyWith(
                  color: AppColors.primary,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PaymentHistoryScreen(),
                    ),
                  );
                },
                child: const Text('Voir tout'),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingMedium),
          
          Consumer<PaymentProvider>(
            builder: (context, paymentProvider, _) {
              if (paymentProvider.isLoading) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSizes.paddingLarge),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (paymentProvider.paymentHistory.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(AppSizes.paddingLarge),
                  child: Column(
                    children: [
                      Icon(
                        Icons.payment_outlined,
                        size: 48,
                        color: AppColors.textLight,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Aucun paiement récent',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.textLight,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Vos paiements apparaîtront ici',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                );
              }

              // Afficher les 3 derniers paiements
              final recentPayments = paymentProvider.paymentHistory.take(3).toList();
              
              return Column(
                children: recentPayments.map((transaction) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: AppSizes.paddingMedium),
                    padding: const EdgeInsets.all(AppSizes.paddingMedium),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _getStatusColor(transaction.status).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                          ),
                          child: Icon(
                            _getPaymentMethodIcon(transaction.paymentMethodId),
                            color: _getStatusColor(transaction.status),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: AppSizes.paddingMedium),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getPaymentMethodName(transaction.paymentMethodId),
                                style: AppTextStyles.bodyLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                Helpers.formatDateTime(transaction.createdAt),
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              Helpers.formatPrice(transaction.amount),
                              style: AppTextStyles.bodyLarge.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(transaction.status).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                transaction.statusText,
                                style: AppTextStyles.caption.copyWith(
                                  color: _getStatusColor(transaction.status),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHelpSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.info.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        border: Border.all(
          color: AppColors.info.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.help_outline,
                color: AppColors.info,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'Besoin d\'aide ?',
                style: AppTextStyles.h4.copyWith(
                  color: AppColors.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingMedium),
          Text(
            'Si vous rencontrez des problèmes avec vos paiements, contactez notre support client.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.info,
            ),
          ),
          const SizedBox(height: AppSizes.paddingMedium),
          ElevatedButton.icon(
            onPressed: () {
              // TODO: Implémenter le support client
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Support client bientôt disponible'),
                  backgroundColor: AppColors.info,
                ),
              );
            },
            icon: const Icon(Icons.support_agent),
            label: const Text('Contacter le support'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.info,
              foregroundColor: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'processing':
        return AppColors.info;
      case 'completed':
        return AppColors.success;
      case 'failed':
        return AppColors.error;
      case 'cancelled':
        return AppColors.textLight;
      default:
        return AppColors.textLight;
    }
  }

  IconData _getPaymentMethodIcon(String methodId) {
    switch (methodId) {
      case 'orange_money':
      case 'mtn_money':
      case 'moov_money':
        return Icons.phone_android;
      case 'card':
        return Icons.credit_card;
      case 'cash_on_delivery':
        return Icons.money;
      default:
        return Icons.payment;
    }
  }

  String _getPaymentMethodName(String methodId) {
    switch (methodId) {
      case 'orange_money':
        return 'Orange Money';
      case 'mtn_money':
        return 'MTN Money';
      case 'moov_money':
        return 'Moov Money';
      case 'card':
        return 'Carte bancaire';
      case 'cash_on_delivery':
        return 'Paiement à la livraison';
      default:
        return 'Méthode inconnue';
    }
  }
}