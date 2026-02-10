import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class LinkHandler {
  static Future<void> handle(
      String? url, {
        required BuildContext context,
        String? baseUrl,
      }) async {
    if (url == null || url.isEmpty) return;

    // 🔒 Block unsafe JS
    if (url.startsWith('javascript:')) return;

    // 📌 Anchor links (#id)
    if (url.startsWith('#')) {
      // TODO: implement anchor scrolling if needed
      return;
    }

    Uri uri;

    try {
      // Resolve relative URLs
      uri = (baseUrl != null && !url.startsWith('http'))
          ? Uri.parse(baseUrl).resolve(url)
          : Uri.parse(url);
    } catch (_) {
      return;
    }

    // 📞 Phone / 📧 Email
    if (uri.scheme == 'tel' || uri.scheme == 'mailto') {
      await launchUrl(uri);
      return;
    }

    // 🌐 External web
    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open link')),
      );
    }
  }
}
