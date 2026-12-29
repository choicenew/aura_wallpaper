import 'package:equatable/equatable.dart';

enum HouseAdType { iap, crossPromo }

/// Configuration for a single House Ad
class HouseAdConfig extends Equatable {
  final String id;
  final HouseAdType type;
  final int weight; // 0-100 relative to other ads in the same category
  final String title; // Key if useLocalization is true, else raw text
  final String desc; // Key if useLocalization is true, else raw text
  final bool useLocalization;
  final String? iconAssets; // 'assets/images/vip_icon.png'
  final String actionId; // 'open_store_vip', 'url_launch'
  final String? actionData; // 'https://...' for url_launch

  const HouseAdConfig({
    required this.id,
    required this.type,
    required this.weight,
    required this.title,
    required this.desc,
    this.useLocalization = false,
    this.iconAssets,
    required this.actionId,
    this.actionData,
  });

  @override
  List<Object?> get props => [
        id,
        type,
        weight,
        title,
        desc,
        useLocalization,
        iconAssets,
        actionId,
        actionData
      ];

  // Helper to parse from JSON (Remote Config)
  factory HouseAdConfig.fromJson(Map<String, dynamic> json) {
    return HouseAdConfig(
      id: json['id'] as String,
      type: HouseAdType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => HouseAdType.crossPromo,
      ),
      weight: json['weight'] as int? ?? 0,
      title: json['title'] as String,
      desc: json['desc'] as String,
      useLocalization: json['useLocalization'] as bool? ?? false,
      iconAssets: json['iconAssets'] as String?,
      actionId: json['actionId'] as String,
      actionData: json['actionData'] as String?,
    );
  }
}
