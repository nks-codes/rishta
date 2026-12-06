import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/theme/app_theme.dart';

/// Structured section inside a native informational document page.
class InfoSection {
  const InfoSection({
    required this.heading,
    required this.body,
  });

  final String heading;
  final String body;
}

/// Optional external action button rendered at the bottom of an InfoDocumentScreen.
class InfoActionLink {
  const InfoActionLink({
    required this.label,
    required this.uri,
    this.icon = Icons.open_in_new_rounded,
  });

  final String label;
  final String uri;
  final IconData icon;
}

/// Native Flutter reader page for About, Privacy, Terms, Safety, and Contact.
class InfoDocumentScreen extends StatelessWidget {
  const InfoDocumentScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.sections,
    this.actions = const [],
  });

  final String title;
  final String subtitle;
  final List<InfoSection> sections;
  final List<InfoActionLink> actions;

  Future<void> _openUri(BuildContext context, String rawUri) async {
    final uri = Uri.parse(rawUri);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!context.mounted) return;
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open $rawUri')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppTheme.darkMutedInk : AppTheme.lightMutedInk;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
          children: [
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: muted,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            ...sections.map(
              (section) => Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      section.heading,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      section.body,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (actions.isNotEmpty) ...[
              const Divider(),
              const SizedBox(height: 16),
              ...actions.map(
                (action) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _openUri(context, action.uri),
                      icon: Icon(action.icon, size: 18),
                      label: Text(action.label),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
