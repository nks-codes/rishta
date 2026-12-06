import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/config/api_config.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../models/rishta_ad.dart';

/// Honest Report Ad bottom sheet.
///
/// The Biah.pk REST API v1 does not currently expose a report-ad endpoint.
/// Rather than fabricating a successful submission, this sheet lets the user
/// compose a prefilled support email to Biah.pk or open the official contact
/// page.
class ReportAdSheet extends StatefulWidget {
  const ReportAdSheet({super.key, required this.ad});

  final RishtaAd ad;

  @override
  State<ReportAdSheet> createState() => _ReportAdSheetState();
}

class _ReportAdSheetState extends State<ReportAdSheet> {
  String _selectedReason = AppConstants.reportReasons.first;
  final TextEditingController _detailsController = TextEditingController();
  String? _launchError;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _sendEmailReport() async {
    setState(() => _launchError = null);
    final adIdLabel = widget.ad.id.isNotEmpty ? widget.ad.id : 'Unknown ID';
    final extra = _detailsController.text.trim();
    final bodyLines = <String>[
      'Reported Advertisement ID: $adIdLabel',
      if (widget.ad.city.isNotEmpty) 'City: ${widget.ad.city}',
      'Reason: $_selectedReason',
      if (extra.isNotEmpty) 'Additional details: $extra',
      '',
      'Submitted from Pk Rishta Android app.',
    ];

    final uri = Uri(
      scheme: 'mailto',
      path: ApiConfig.supportEmail,
      queryParameters: {
        'subject': 'Report Rishta Ad #$adIdLabel - $_selectedReason',
        'body': bodyLines.join('\n'),
      },
    );

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    if (!launched) {
      setState(() {
        _launchError =
            'No email app could be opened. Please use the Biah.pk Contact page instead.';
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _openContactPage() async {
    setState(() => _launchError = null);
    final uri = Uri.parse(ApiConfig.webContactUrl);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    if (!launched) {
      setState(() {
        _launchError = 'Could not open ${ApiConfig.webContactUrl}.';
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppTheme.darkMutedInk : AppTheme.lightMutedInk;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Report Advertisement #${widget.ad.id}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close report dialog',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkSurface : AppTheme.roseTint,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isDark ? AppTheme.darkBorder : AppTheme.roseBorder,
                  ),
                ),
                child: Text(
                  'Direct in-app automated reporting is pending server API support. You can send this report directly to Biah.pk moderation via email or the official contact page.',
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Select a reason',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              RadioGroup<String>(
                groupValue: _selectedReason,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedReason = value);
                  }
                },
                child: Column(
                  children: AppConstants.reportReasons
                      .map(
                        (reason) => RadioListTile<String>(
                          value: reason,
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          activeColor: AppTheme.primaryRose,
                          title: Text(reason),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _detailsController,
                maxLines: 3,
                maxLength: 250,
                decoration: InputDecoration(
                  labelText: 'Additional notes (optional)',
                  hintText: 'Describe the issue briefly...',
                  helperStyle: TextStyle(color: muted),
                ),
              ),
              if (_launchError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _launchError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.errorCrimson,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _sendEmailReport,
                  icon: const Icon(Icons.email_outlined, size: 18),
                  label: const Text('Send Report via Email'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _openContactPage,
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: const Text('Open Biah.pk Contact Page'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
