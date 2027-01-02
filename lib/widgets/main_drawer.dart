import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';

class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key});

  Future<void> _launchConfiguredUrl(
    BuildContext context,
    String? url,
    String notConfiguredMessage,
  ) async {
    final uri = url == null ? null : Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(notConfiguredMessage)),
        );
      }
      return;
    }

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {
      // Fall through to the error message below.
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final shareUrl = AppConfig.storeUrl.isEmpty
        ? null
        : 'https://wa.me/?text=${Uri.encodeQueryComponent('Check out this app: ${AppConfig.storeUrl}')}';

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.blue),
            child: Text(AppConfig.appName),
          ),
          ListTile(
            leading: const Icon(Icons.rate_review),
            title: const Text('Submit Feedback'),
            onTap: () => _launchConfiguredUrl(
              context,
              AppConfig.feedbackUrl,
              'Feedback link is not configured yet',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.share),
            title: const Text('Share App'),
            onTap: () {
              showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Share App'),
                  content: const Text('Are you sure you want to share this app?'),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        _launchConfiguredUrl(
                          context,
                          shareUrl,
                          'App share link is not configured yet',
                        );
                      },
                      child: const Text('Share'),
                    ),
                  ],
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.new_releases),
            title: const Text('Request New Feature'),
            onTap: () => _launchConfiguredUrl(
              context,
              AppConfig.feedbackUrl,
              'Feature request link is not configured yet',
            ),
          ),
        ],
      ),
    );
  }
}
