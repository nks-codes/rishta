import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/config/api_config.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../services/hidden_ads_storage.dart';
import 'info_document_screen.dart';

/// More tab providing native legal/safety pages, Biah.pk contact, and app info.
class MoreScreen extends StatefulWidget {
  const MoreScreen({
    super.key,
    required this.hiddenAdsStorage,
  });

  final HiddenAdsStorage hiddenAdsStorage;

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  int _hiddenCount = 0;

  @override
  void initState() {
    super.initState();
    _loadHiddenCount();
  }

  Future<void> _loadHiddenCount() async {
    final ids = await widget.hiddenAdsStorage.loadHiddenAdIds();
    if (!mounted) return;
    setState(() => _hiddenCount = ids.length);
  }

  Future<void> _clearHiddenAds() async {
    await widget.hiddenAdsStorage.clearAllHiddenAds();
    if (!mounted) return;
    setState(() => _hiddenCount = 0);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cleared locally hidden advertisements.')),
    );
  }

  Future<void> _openExternalUrl(String rawUrl) async {
    final uri = Uri.parse(rawUrl);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open $rawUrl')),
      );
    }
  }

  Future<void> _shareApp() async {
    await SharePlus.instance.share(
      ShareParams(
        text:
            'Browse and submit free Pakistani matrimonial classified ads on Pk Rishta by Biah.pk: ${ApiConfig.webAdsUrl}',
        subject: 'Pk Rishta — Biah.pk Matrimonial Classifieds',
      ),
    );
  }

  void _openAbout() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const InfoDocumentScreen(
          title: 'About Pk Rishta',
          subtitle:
              'Pk Rishta is the official lightweight Android classifieds companion for Biah.pk Rishta Ads.',
          sections: [
            InfoSection(
              heading: 'Digital Newspaper Classifieds',
              body:
                  'Pk Rishta lets adults aged 18 and above browse short Pakistani matrimonial classified advertisements without creating an account, filter listings by city, gender, age, and marital status, and submit new advertisements for moderation.',
            ),
            InfoSection(
              heading: 'Moderation & Listing Lifespan',
              body:
                  'Every submitted advertisement is reviewed by Biah.pk before publication. Approved ads remain active for up to 7 days so listings stay current and relevant.',
            ),
            InfoSection(
              heading: 'Phone Privacy by Default',
              body:
                  'Advertisers must explicitly accept public phone display before submitting. Even on published ads, phone numbers remain hidden until a viewer presses Reveal Phone.',
            ),
          ],
          actions: [
            InfoActionLink(
              label: 'Read About Rishta Ads on Biah.pk',
              uri: ApiConfig.webAboutUrl,
            ),
          ],
        ),
      ),
    );
  }

  void _openPrivacy() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const InfoDocumentScreen(
          title: 'Privacy Policy',
          subtitle:
              'Transparent summary of how Pk Rishta handles data with the Biah.pk API.',
          sections: [
            InfoSection(
              heading: 'No Account or Advertising SDKs',
              body:
                  'Pk Rishta does not require login or registration, and does not include Firebase, third-party ad networks, or behavioral tracking SDKs.',
            ),
            InfoSection(
              heading: 'Data Sent When Browsing',
              body:
                  'When browsing or filtering ads, the app requests listings and city names from Biah.pk over HTTPS. Pressing Reveal Phone sends the selected advertisement ID to retrieve the advertiser phone number if consented and available.',
            ),
            InfoSection(
              heading: 'Data Sent When Posting an Ad',
              body:
                  'When you submit an advertisement, your ad text, city, gender, age, marital status, contact phone number, phone consent flag, and any optional contact name or email are transmitted over HTTPS to Biah.pk for moderation and publication.',
            ),
            InfoSection(
              heading: 'Local Device Storage',
              body:
                  'If you choose to hide an advertisement, only that advertisement ID is stored locally on your device via Android SharedPreferences so it remains hidden in your browse list.',
            ),
            InfoSection(
              heading: 'Adults 18+ Only',
              body:
                  'This service is intended strictly for adults aged 18 and above. Do not submit advertisements for minors or anyone under 18 years of age.',
            ),
          ],
          actions: [
            InfoActionLink(
              label: 'View Full Biah.pk Privacy Policy',
              uri: ApiConfig.webPrivacyUrl,
            ),
          ],
        ),
      ),
    );
  }

  void _openTerms() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const InfoDocumentScreen(
          title: 'Terms and Conditions',
          subtitle:
              'Guidelines for using Pk Rishta and Biah.pk Rishta Classifieds.',
          sections: [
            InfoSection(
              heading: '1. Eligibility (18+)',
              body:
                  'You must be at least 18 years old to use Pk Rishta. Submitted advertisements must relate strictly to lawful matrimonial proposals for adults aged 18 to 100.',
            ),
            InfoSection(
              heading: '2. Truthful & Respectful Content',
              body:
                  'Advertisers are responsible for the accuracy of their listings. Spam, abusive language, commercial promotions, misleading details, or unauthorized third-party phone numbers are prohibited.',
            ),
            InfoSection(
              heading: '3. Moderation & Removal',
              body:
                  'Biah.pk reviews all advertisements before publication and reserves the right to reject, edit, or remove any listing without notice.',
            ),
            InfoSection(
              heading: '4. No Verification Guarantee',
              body:
                  'Biah.pk provides a classifieds listing platform and does not independently verify the identity, background, marital status, or claims of advertisers. Users must exercise their own due diligence.',
            ),
          ],
          actions: [
            InfoActionLink(
              label: 'Read Full Terms on Biah.pk',
              uri: ApiConfig.webTermsUrl,
            ),
          ],
        ),
      ),
    );
  }

  void _openSafety() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const InfoDocumentScreen(
          title: 'Safety Guidelines',
          subtitle:
              'Practical precautions for families and individuals exploring matrimonial proposals.',
          sections: [
            InfoSection(
              heading: 'Verify Independently',
              body:
                  'Always verify personal, educational, employment, and family details independently before making commitments.',
            ),
            InfoSection(
              heading: 'Never Send Money',
              body:
                  'Never transfer money, gifts, processing fees, or financial assistance to anyone you contact through a classified advertisement.',
            ),
            InfoSection(
              heading: 'Involve Family & Meet Safely',
              body:
                  'Involve trusted family members early and hold initial meetings in safe, public places.',
            ),
            InfoSection(
              heading: 'Protect Your Phone & Personal Data',
              body:
                  'Remember that publicly displayed contact numbers can be copied by viewers. Do not share bank details, CNIC copies, or private photos with unverified contacts.',
            ),
            InfoSection(
              heading: 'Reporting Suspicious Ads',
              body:
                  'Use the Report Ad option on any listing to send details directly to Biah.pk support via email or the official contact page.',
            ),
          ],
          actions: [
            InfoActionLink(
              label: 'Read Biah.pk Rishta Safety Tips',
              uri: ApiConfig.webSafetyUrl,
            ),
          ],
        ),
      ),
    );
  }

  void _openContact() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const InfoDocumentScreen(
          title: 'Contact Biah.pk',
          subtitle:
              'Need help, want to request removal of an advertisement, or report abuse?',
          sections: [
            InfoSection(
              heading: 'Email Support',
              body:
                  'Write to support@biah.pk with the Advertisement ID (for example, RCA-000008) and your request so the moderation team can assist promptly.',
            ),
            InfoSection(
              heading: 'Web Contact Form',
              body:
                  'You can also reach the Biah.pk team directly through the official online contact page.',
            ),
          ],
          actions: [
            InfoActionLink(
              label: 'Email support@biah.pk',
              uri: 'mailto:${ApiConfig.supportEmail}',
              icon: Icons.email_outlined,
            ),
            InfoActionLink(
              label: 'Open Biah.pk Contact Page',
              uri: ApiConfig.webContactUrl,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppTheme.darkMutedInk : AppTheme.lightMutedInk;

    return Scaffold(
      appBar: AppBar(
        title: const Text('More'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 10),
          children: [
            ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/images/pk_rishta_mark.png',
                  width: 40,
                  height: 40,
                ),
              ),
              title: const Text(
                AppConstants.appName,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                '${AppConstants.appTagline} · 18+ Only',
              ),
            ),
            const Divider(),
            _buildTile(
              icon: Icons.info_outline_rounded,
              title: 'About Pk Rishta',
              onTap: _openAbout,
            ),
            _buildTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              onTap: _openPrivacy,
            ),
            _buildTile(
              icon: Icons.description_outlined,
              title: 'Terms and Conditions',
              onTap: _openTerms,
            ),
            _buildTile(
              icon: Icons.shield_outlined,
              title: 'Safety Guidelines',
              onTap: _openSafety,
            ),
            _buildTile(
              icon: Icons.support_agent_outlined,
              title: 'Contact Biah.pk',
              onTap: _openContact,
            ),
            const Divider(),
            _buildTile(
              icon: Icons.share_outlined,
              title: 'Share App',
              subtitle: 'Share Biah.pk Rishta Classifieds link',
              onTap: _shareApp,
            ),
            _buildTile(
              icon: Icons.language_rounded,
              title: 'Visit Biah.pk',
              subtitle: ApiConfig.websiteUrl,
              onTap: () => _openExternalUrl(ApiConfig.websiteUrl),
            ),
            if (_hiddenCount > 0)
              _buildTile(
                icon: Icons.visibility_outlined,
                title: 'Restore Hidden Ads',
                subtitle:
                    '$_hiddenCount ${_hiddenCount == 1 ? 'ad' : 'ads'} hidden on this device',
                onTap: _clearHiddenAds,
              ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.verified_outlined, color: muted),
              title: const Text('App Version'),
              subtitle: Text(
                '${AppConstants.versionName} (${AppConstants.packageName})',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.deepRose),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
