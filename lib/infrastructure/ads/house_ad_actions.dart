import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Handles actions triggered by House Ads
class HouseAdActionHandler {
  static Future<void> handleAction(
      BuildContext context, String actionId, String? actionData) async {
    debugPrint("[HouseAdAction] Triggered: $actionId, Data: $actionData");

    switch (actionId) {
      case 'open_store_vip':
        _openVipStore(context);
        break;
      case 'url_launch':
        if (actionData != null) {
          _launchUrl(actionData);
        }
        break;
      default:
        debugPrint("Unknown House Ad Action: $actionId");
    }
  }

  static void _openVipStore(BuildContext context) {
    // Placeholder for IAP / VIP Screen navigation
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('VIP Store Placeholder: Navigate to Purchase Screen')),
    );
    // Navigator.pushNamed(context, '/vip_store');
  }

  static Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint("Could not launch $url");
    }
  }
}
