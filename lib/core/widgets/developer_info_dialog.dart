import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class DeveloperInfoDialog extends StatelessWidget {
  const DeveloperInfoDialog({super.key});

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $urlString');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('معلومات المطور', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: () => _launchURL('https://t.me/techtouch7'),
                icon: const FaIcon(FontAwesomeIcons.telegram, color: Colors.blue),
                label: const Text('قناة تحديث التطبيق'),
              ),
              TextButton.icon(
                onPressed: () => _launchURL('https://t.me/techtouch0'),
                icon: const FaIcon(FontAwesomeIcons.telegram, color: Colors.blue),
                label: const Text('قناة الألعاب'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  constraints: const BoxConstraints(),
                  icon: const FaIcon(FontAwesomeIcons.facebook, color: Colors.blue, size: 28),
                  onPressed: () => _launchURL('https://www.facebook.com/share/1EsapVHA6W/'),
                  tooltip: 'Facebook',
                ),
                IconButton(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  constraints: const BoxConstraints(),
                  icon: const FaIcon(FontAwesomeIcons.instagram, color: Colors.purple, size: 28),
                  onPressed: () => _launchURL('https://www.instagram.com/techtouch0'),
                  tooltip: 'Instagram',
                ),
                IconButton(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  constraints: const BoxConstraints(),
                  icon: FaIcon(FontAwesomeIcons.tiktok, color: Theme.of(context).colorScheme.onSurface, size: 28),
                  onPressed: () => _launchURL('https://www.tiktok.com/@techtouch6'),
                  tooltip: 'TikTok',
                ),
                IconButton(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  constraints: const BoxConstraints(),
                  icon: const FaIcon(FontAwesomeIcons.youtube, color: Colors.red, size: 28),
                  onPressed: () => _launchURL('https://youtube.com/@kinanmajeed?si=I2yuzJT2rRnEHLVg'),
                  tooltip: 'YouTube',
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إغلاق'),
        ),
      ],
    );
  }
}
