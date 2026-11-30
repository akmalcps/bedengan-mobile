import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UrlLauncherHelper {
  static String normalizeIndonesianPhone(String rawPhone) {
    String digits = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0')) {
      digits = '62${digits.substring(1)}';
    } else if (digits.isNotEmpty && !digits.startsWith('62')) {
      digits = '62$digits';
    }
    return digits;
  }

  static String buildWhatsAppUrl(String rawPhone, {String message = ''}) {
    final digits = normalizeIndonesianPhone(rawPhone);
    final safeDigits = digits.isNotEmpty ? digits : '6285161191942';
    if (message.trim().isEmpty) {
      return 'https://wa.me/$safeDigits';
    }
    final encoded = Uri.encodeComponent(message.trim());
    return 'https://wa.me/$safeDigits?text=$encoded';
  }

  static Future<bool> openUrl(
    BuildContext context,
    String rawUrl, {
    String errorMessage = 'Tidak dapat membuka tautan eksternal.',
  }) async {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) {
      _showError(context, errorMessage);
      return false;
    }

    try {
      final uri = Uri.parse(trimmed);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        _showError(context, errorMessage);
      }
      return launched;
    } catch (e) {
      if (context.mounted) {
        _showError(context, '$errorMessage ($e)');
      }
      return false;
    }
  }

  static Future<bool> openWhatsApp(
    BuildContext context, {
    required String phone,
    String message = '',
  }) {
    final url = buildWhatsAppUrl(phone, message: message);
    return openUrl(
      context,
      url,
      errorMessage: 'Tidak dapat membuka aplikasi WhatsApp.',
    );
  }

  static Future<bool> openMaps(
    BuildContext context, {
    required double latitude,
    required double longitude,
  }) {
    final url =
        'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
    return openUrl(
      context,
      url,
      errorMessage: 'Tidak dapat membuka aplikasi Google Maps.',
    );
  }

  static Future<bool> makePhoneCall(
    BuildContext context, {
    required String phone,
  }) {
    final digits = normalizeIndonesianPhone(phone);
    if (digits.isEmpty) {
      _showError(context, 'Nomor telepon tidak valid.');
      return Future.value(false);
    }
    return openUrl(
      context,
      'tel:+$digits',
      errorMessage: 'Tidak dapat membuka aplikasi telepon.',
    );
  }

  static void _showError(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(message),
      ),
    );
  }
}
