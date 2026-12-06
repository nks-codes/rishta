import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../models/rishta_ad.dart';

/// Newspaper-classified style advertisement card.
///
/// Phone numbers are never rendered before the user explicitly taps
/// "Reveal Phone" and receives a successful response from reveal-phone.php.
class ClassifiedAdCard extends StatelessWidget {
  const ClassifiedAdCard({
    super.key,
    required this.ad,
    required this.isRevealingPhone,
    this.revealedPhone,
    this.revealError,
    required this.onRevealPhone,
    required this.onDialPhone,
    required this.onHideAd,
    required this.onReportAd,
  });

  final RishtaAd ad;
  final bool isRevealingPhone;
  final String? revealedPhone;
  final String? revealError;
  final VoidCallback onRevealPhone;
  final ValueChanged<String> onDialPhone;
  final VoidCallback onHideAd;
  final VoidCallback onReportAd;

  String _buildHeadlineMeta() {
    final parts = <String>[];
    if (ad.gender.isNotEmpty) parts.add(ad.gender);
    if (ad.age != null) parts.add('${ad.age} yrs');
    if (ad.maritalStatus.isNotEmpty) parts.add(ad.maritalStatus);
    if (ad.city.isNotEmpty) parts.add(ad.city);
    return parts.join(' · ');
  }

  String _buildDateLine() {
    final parts = <String>[];
    final posted = DateFormatter.formatShortDate(ad.createdAt);
    if (posted.isNotEmpty) parts.add('Posted $posted');
    final expires = DateFormatter.formatShortDate(ad.expiresAt);
    if (expires.isNotEmpty) parts.add('Expires $expires');
    if (ad.daysRemaining != null) {
      final days = ad.daysRemaining!;
      parts.add(days == 1 ? '1 day left' : '$days days left');
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final mutedColor = isDark ? AppTheme.darkMutedInk : AppTheme.lightMutedInk;
    final headlineMeta = _buildHeadlineMeta();
    final dateLine = _buildDateLine();
    final hasRevealedPhone = revealedPhone != null && revealedPhone!.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top classified reference bar + local hide/report overflow
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  ad.id.isNotEmpty ? 'Ad #${ad.id}' : 'Classified Ad',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppTheme.deepRose,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
                const Spacer(),
                PopupMenuButton<String>(
                  tooltip: 'Ad actions',
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.more_horiz_rounded,
                    color: mutedColor,
                    size: 20,
                  ),
                  onSelected: (value) {
                    if (value == 'hide') {
                      onHideAd();
                    } else if (value == 'report') {
                      onReportAd();
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem<String>(
                      value: 'hide',
                      child: Row(
                        children: [
                          Icon(Icons.visibility_off_outlined, size: 18),
                          SizedBox(width: 10),
                          Text('Hide ad from this device'),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'report',
                      child: Row(
                        children: [
                          Icon(Icons.flag_outlined, size: 18),
                          SizedBox(width: 10),
                          Text('Report ad'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (headlineMeta.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                headlineMeta,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 10),
            // Advertisement classified text
            Text(
              ad.adText,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 15.5,
                height: 1.5,
              ),
            ),
            if (dateLine.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                dateLine,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: mutedColor,
                  fontSize: 12.5,
                ),
              ),
            ],
            const SizedBox(height: 14),
            // Reveal phone or show revealed number with user-initiated actions
            if (hasRevealedPhone)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isDark ? AppTheme.darkBorder : AppTheme.roseBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Advertiser Contact Number',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: mutedColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      revealedPhone!,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => onDialPhone(revealedPhone!),
                            icon: const Icon(Icons.phone_outlined, size: 17),
                            label: const Text('Open Dialer'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: revealedPhone!),
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Phone number copied.'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.copy_rounded, size: 17),
                            label: const Text('Copy'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: isRevealingPhone ? null : onRevealPhone,
                  icon: isRevealingPhone
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppTheme.primaryRose,
                          ),
                        )
                      : const Icon(Icons.phone_in_talk_outlined, size: 18),
                  label: Text(
                    isRevealingPhone ? 'Revealing Phone...' : 'Reveal Phone',
                  ),
                ),
              ),
              if (revealError != null && revealError!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  revealError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.errorCrimson,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
