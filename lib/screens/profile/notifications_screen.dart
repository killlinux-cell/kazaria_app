import 'package:flutter/material.dart';
import '../../utils/constants.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // Préférences de notifications
  bool _orderUpdates = true;
  bool _promotions = true;
  bool _newsletter = false;
  bool _newArrivals = true;
  bool _priceDrops = true;
  bool _restockAlerts = false;
  bool _emailNotifications = true;
  bool _pushNotifications = true;
  bool _smsNotifications = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section: Types de notifications
            _buildSection(
              'Types de notifications',
              'Choisissez les notifications que vous souhaitez recevoir',
              [
                _buildNotificationTile(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Mises à jour de commandes',
                  subtitle: 'Statut des commandes et livraisons',
                  value: _orderUpdates,
                  color: AppColors.primary,
                  onChanged: (value) => setState(() => _orderUpdates = value),
                ),
                _buildNotificationTile(
                  icon: Icons.local_offer_outlined,
                  title: 'Promotions et offres',
                  subtitle: 'Offres spéciales et codes promo',
                  value: _promotions,
                  color: AppColors.warning,
                  onChanged: (value) => setState(() => _promotions = value),
                ),
                _buildNotificationTile(
                  icon: Icons.mail_outline,
                  title: 'Newsletter',
                  subtitle: 'Actualités et nouveautés',
                  value: _newsletter,
                  color: AppColors.info,
                  onChanged: (value) => setState(() => _newsletter = value),
                ),
                _buildNotificationTile(
                  icon: Icons.new_releases_outlined,
                  title: 'Nouveaux produits',
                  subtitle: 'Alertes sur les nouvelles arrivées',
                  value: _newArrivals,
                  color: AppColors.accent,
                  onChanged: (value) => setState(() => _newArrivals = value),
                ),
                _buildNotificationTile(
                  icon: Icons.trending_down,
                  title: 'Baisse de prix',
                  subtitle: 'Quand le prix baisse sur vos favoris',
                  value: _priceDrops,
                  color: AppColors.error,
                  onChanged: (value) => setState(() => _priceDrops = value),
                ),
                _buildNotificationTile(
                  icon: Icons.inventory_2_outlined,
                  title: 'Réapprovisionnement',
                  subtitle: 'Produits de nouveau en stock',
                  value: _restockAlerts,
                  color: AppColors.secondary,
                  onChanged: (value) => setState(() => _restockAlerts = value),
                ),
              ],
            ),
            
            const SizedBox(height: AppSizes.space6),
            
            // Section: Canaux de notification
            _buildSection(
              'Canaux de notification',
              'Comment souhaitez-vous être notifié',
              [
                _buildNotificationTile(
                  icon: Icons.email_outlined,
                  title: 'Email',
                  subtitle: 'Recevoir les notifications par email',
                  value: _emailNotifications,
                  color: AppColors.info,
                  onChanged: (value) => setState(() => _emailNotifications = value),
                ),
                _buildNotificationTile(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications Push',
                  subtitle: 'Notifications sur votre appareil',
                  value: _pushNotifications,
                  color: AppColors.primary,
                  onChanged: (value) => setState(() => _pushNotifications = value),
                ),
                _buildNotificationTile(
                  icon: Icons.sms_outlined,
                  title: 'SMS',
                  subtitle: 'Recevoir les notifications par SMS',
                  value: _smsNotifications,
                  color: AppColors.accent,
                  onChanged: (value) => setState(() => _smsNotifications = value),
                ),
              ],
            ),
            
            const SizedBox(height: AppSizes.space6),
            
            // Bouton Enregistrer
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String subtitle, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.headlineSmall),
        const SizedBox(height: AppSizes.space2),
        Text(
          subtitle,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: AppSizes.space4),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSizes.radiusXL),
            boxShadow: AppShadows.shadowMD,
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Color color,
    required ValueChanged<bool> onChanged,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(AppSizes.radiusXL),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.space4),
          child: Row(
            children: [
              // Icône
              Container(
                padding: const EdgeInsets.all(AppSizes.space2),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withOpacity(0.1),
                      color.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppSizes.radiusLG),
                ),
                child: Icon(icon, color: color, size: AppSizes.iconMD),
              ),
              
              const SizedBox(width: AppSizes.space3),
              
              // Texte
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSizes.space1),
                    Text(
                      subtitle,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Switch
              Switch(
                value: value,
                onChanged: onChanged,
                activeColor: color,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppSizes.radiusXL),
        boxShadow: AppShadows.shadowLG,
      ),
      child: ElevatedButton(
        onPressed: _savePreferences,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: AppSizes.space4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusXL),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.save, size: AppSizes.iconMD),
            const SizedBox(width: AppSizes.space2),
            Text(
              'Enregistrer les préférences',
              style: AppTextStyles.button.copyWith(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  void _savePreferences() {
    // TODO: Sauvegarder les préférences via l'API
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Text('Préférences enregistrées'),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLG),
        ),
      ),
    );
  }
}

