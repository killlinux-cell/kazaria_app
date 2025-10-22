import 'dart:convert';

class BannerModel {
  final int id;
  final String title;
  final String? description;
  final String image;
  final String type; // popup, slider, banner, promo_card
  final String actionType; // none, product, category, url, screen
  final Map<String, dynamic>? actionData;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isActive;
  final String displayFrequency; // once, daily, always
  final String targetAudience; // all, new_users, returning_users, sellers
  final int priority;

  BannerModel({
    required this.id,
    required this.title,
    this.description,
    required this.image,
    required this.type,
    required this.actionType,
    this.actionData,
    this.startDate,
    this.endDate,
    required this.isActive,
    required this.displayFrequency,
    required this.targetAudience,
    required this.priority,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    // Parser action_data qui peut être une string JSON ou déjà un objet
    Map<String, dynamic>? actionData;
    if (json['action_data'] != null) {
      if (json['action_data'] is String) {
        try {
          actionData = jsonDecode(json['action_data']) as Map<String, dynamic>;
        } catch (e) {
          print('⚠️ Erreur parsing action_data: $e');
          actionData = null;
        }
      } else if (json['action_data'] is Map) {
        actionData = json['action_data'] as Map<String, dynamic>;
      }
    }

    return BannerModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'],
      image: json['image'] ?? '',
      type: json['type'] ?? 'popup',
      actionType: json['action_type'] ?? 'none',
      actionData: actionData,
      startDate: json['start_date'] != null ? DateTime.parse(json['start_date']) : null,
      endDate: json['end_date'] != null ? DateTime.parse(json['end_date']) : null,
      isActive: json['is_active'] ?? true,
      displayFrequency: json['display_frequency'] ?? 'once',
      targetAudience: json['target_audience'] ?? 'all',
      priority: json['priority'] ?? 0,
    );
  }
}

