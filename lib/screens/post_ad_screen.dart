import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/validators.dart';
import '../models/ad_submission_request.dart';
import '../models/ad_submission_response.dart';
import '../services/api_exception.dart';
import '../services/rishta_api_service.dart';

/// Post Ad tab allowing users to submit a new rishta classified for moderation.
class PostAdScreen extends StatefulWidget {
  const PostAdScreen({
    super.key,
    required this.apiService,
  });

  final RishtaApiService apiService;

  @override
  State<PostAdScreen> createState() => _PostAdScreenState();
}

class _PostAdScreenState extends State<PostAdScreen> {
  static const String _manualCitySentinel = '__manual_city__';

  final _formKey = GlobalKey<FormState>();
  final _adTextController = TextEditingController();
  final _manualCityController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _emailController = TextEditingController();

  List<String> _apiCities = [];
  bool _isLoadingCities = true;
  String? _citiesLoadError;

  String _selectedCityOption = '';
  String _selectedGender = '';
  String _selectedMaritalStatus = '';
  bool _phoneConsent = false;
  bool _consentValidationError = false;

  bool _isSubmitting = false;
  AdSubmissionResponse? _lastSubmissionSuccess;
  String? _submissionError;

  @override
  void initState() {
    super.initState();
    _adTextController.addListener(() {
      if (mounted) setState(() {});
    });
    _loadCities();
  }

  @override
  void dispose() {
    _adTextController.dispose();
    _manualCityController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _contactNameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadCities() async {
    setState(() {
      _isLoadingCities = true;
      _citiesLoadError = null;
    });
    try {
      final fetched = await widget.apiService.fetchCities();
      if (!mounted) return;
      setState(() {
        _apiCities = fetched;
        _isLoadingCities = false;
        if (_apiCities.isEmpty) {
          _selectedCityOption = _manualCitySentinel;
        } else if (!_apiCities.contains(_selectedCityOption) &&
            _selectedCityOption != _manualCitySentinel) {
          _selectedCityOption = '';
        }
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingCities = false;
        _citiesLoadError = e.message;
        _selectedCityOption = _manualCitySentinel;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingCities = false;
        _citiesLoadError = 'Could not load city suggestions from server.';
        _selectedCityOption = _manualCitySentinel;
      });
    }
  }

  bool get _usingManualCity =>
      _apiCities.isEmpty || _selectedCityOption == _manualCitySentinel;

  String get _resolvedCity => _usingManualCity
      ? _manualCityController.text.trim()
      : _selectedCityOption.trim();

  Future<void> _handleSubmitPressed() async {
    if (_isSubmitting) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _submissionError = null;
      _lastSubmissionSuccess = null;
      _consentValidationError = !_phoneConsent;
    });

    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || !_phoneConsent) {
      return;
    }

    final request = AdSubmissionRequest(
      adText: _adTextController.text.trim(),
      city: _resolvedCity,
      gender: _selectedGender,
      age: int.parse(_ageController.text.trim()),
      maritalStatus: _selectedMaritalStatus,
      phoneNumber: _phoneController.text.trim(),
      phoneConsent: _phoneConsent,
      contactName: _contactNameController.text.trim(),
      email: _emailController.text.trim(),
    );

    final confirmed = await _showConfirmationDialog(request);
    if (!mounted || confirmed != true) return;

    await _submitToServer(request);
  }

  Future<bool?> _showConfirmationDialog(AdSubmissionRequest request) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Ad Submission'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${request.gender}, ${request.age} yrs · ${request.maritalStatus} · ${request.city}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(request.adText),
              const SizedBox(height: 12),
              Text('Phone: ${request.phoneNumber}'),
              const SizedBox(height: 8),
              const Text(
                'You have explicitly agreed that your phone number may be shown publicly after moderator approval. Ads are reviewed before publication.',
                style: TextStyle(fontSize: 12.5, height: 1.4),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Edit'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Submit Ad'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitToServer(AdSubmissionRequest request) async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _submissionError = null;
      _lastSubmissionSuccess = null;
    });

    try {
      final response = await widget.apiService.submitAd(request);
      if (!mounted) return;

      if (!response.success) {
        setState(() {
          _isSubmitting = false;
          _submissionError = response.message.isNotEmpty
              ? response.message
              : 'Submission was rejected by the server.';
        });
        return;
      }

      setState(() {
        _isSubmitting = false;
        _lastSubmissionSuccess = response;
      });
      _resetFormFields();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submissionError = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submissionError =
            'An unexpected error occurred while submitting your ad.';
      });
    }
  }

  void _resetFormFields() {
    _formKey.currentState?.reset();
    _adTextController.clear();
    _manualCityController.clear();
    _ageController.clear();
    _phoneController.clear();
    _contactNameController.clear();
    _emailController.clear();
    setState(() {
      _selectedCityOption = _apiCities.isEmpty ? _manualCitySentinel : '';
      _selectedGender = '';
      _selectedMaritalStatus = '';
      _phoneConsent = false;
      _consentValidationError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppTheme.darkMutedInk : AppTheme.lightMutedInk;
    final remainingChars =
        AppConstants.maxAdTextLength - _adTextController.text.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Post Rishta Ad'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Adults-only & moderation info card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkSurface : AppTheme.roseTint,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? AppTheme.darkBorder : AppTheme.roseBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Free Matrimonial Classified (18+ Only)',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppTheme.darkInk : AppTheme.deepRose,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'No account required. Every advertisement is reviewed by Biah.pk moderators before appearing publicly and stays active for up to 7 days.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_lastSubmissionSuccess != null) ...[
                  const SizedBox(height: 16),
                  _buildSuccessBanner(_lastSubmissionSuccess!, theme, isDark),
                ],
                if (_submissionError != null) ...[
                  const SizedBox(height: 16),
                  _buildErrorBanner(_submissionError!, theme),
                ],
                const SizedBox(height: 18),
                // Advertisement text
                Row(
                  children: [
                    Text(
                      'Advertisement Text *',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$remainingChars chars left',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: remainingChars < 20
                            ? AppTheme.warningAmber
                            : muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _adTextController,
                  maxLines: 4,
                  maxLength: AppConstants.maxAdTextLength,
                  textInputAction: TextInputAction.newline,
                  enabled: !_isSubmitting,
                  decoration: const InputDecoration(
                    hintText:
                        'Example: Sunni family seeking educated match for 26yo Software Engineer in Lahore...',
                    counterText: '',
                  ),
                  validator: Validators.validateAdText,
                ),
                const SizedBox(height: 16),
                // City (dynamically populated from cities.php)
                Row(
                  children: [
                    Text(
                      'City *',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    if (_isLoadingCities)
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      TextButton(
                        onPressed: _isSubmitting ? null : _loadCities,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 30),
                        ),
                        child: const Text('Refresh cities'),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                if (_apiCities.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    key: ValueKey('post_city_$_selectedCityOption'),
                    initialValue: (_apiCities.contains(_selectedCityOption) ||
                            _selectedCityOption == _manualCitySentinel)
                        ? _selectedCityOption
                        : '',
                    items: [
                      const DropdownMenuItem<String>(
                        value: '',
                        child: Text('Select a city'),
                      ),
                      ..._apiCities.map(
                        (city) => DropdownMenuItem<String>(
                          value: city,
                          child: Text(city),
                        ),
                      ),
                      const DropdownMenuItem<String>(
                        value: _manualCitySentinel,
                        child: Text('Other city (enter manually)'),
                      ),
                    ],
                    onChanged: _isSubmitting
                        ? null
                        : (value) {
                            setState(() => _selectedCityOption = value ?? '');
                          },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a city.';
                      }
                      return null;
                    },
                  ),
                  if (_selectedCityOption == _manualCitySentinel) ...[
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _manualCityController,
                      maxLength: AppConstants.maxCityLength,
                      textCapitalization: TextCapitalization.words,
                      enabled: !_isSubmitting,
                      decoration: const InputDecoration(
                        labelText: 'Enter city name *',
                        hintText: 'e.g. Karachi',
                        counterText: '',
                      ),
                      validator: Validators.validateCity,
                    ),
                  ],
                ] else ...[
                  TextFormField(
                    controller: _manualCityController,
                    maxLength: AppConstants.maxCityLength,
                    textCapitalization: TextCapitalization.words,
                    enabled: !_isSubmitting,
                    decoration: InputDecoration(
                      hintText: 'Enter city name (e.g. Lahore, Karachi)',
                      helperText: _citiesLoadError ??
                          (_isLoadingCities
                              ? 'Checking active cities from Biah.pk...'
                              : 'City directory returned empty — enter your city name.'),
                      helperMaxLines: 2,
                      counterText: '',
                    ),
                    validator: Validators.validateCity,
                  ),
                ],
                const SizedBox(height: 16),
                // Gender & Age row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gender *',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            key: ValueKey('post_gender_$_selectedGender'),
                            initialValue: _selectedGender,
                            items: const [
                              DropdownMenuItem<String>(
                                value: '',
                                child: Text('Select'),
                              ),
                              DropdownMenuItem<String>(
                                value: 'Male',
                                child: Text('Male'),
                              ),
                              DropdownMenuItem<String>(
                                value: 'Female',
                                child: Text('Female'),
                              ),
                            ],
                            onChanged: _isSubmitting
                                ? null
                                : (value) {
                                    setState(
                                      () => _selectedGender = value ?? '',
                                    );
                                  },
                            validator: Validators.validateGender,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Age (18–100) *',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _ageController,
                            keyboardType: TextInputType.number,
                            enabled: !_isSubmitting,
                            decoration: const InputDecoration(
                              hintText: '25',
                            ),
                            validator: Validators.validateAge,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Marital Status
                Text(
                  'Marital Status *',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  key: ValueKey('post_marital_$_selectedMaritalStatus'),
                  initialValue: _selectedMaritalStatus,
                  items: [
                    const DropdownMenuItem<String>(
                      value: '',
                      child: Text('Select marital status'),
                    ),
                    ...AppConstants.maritalStatuses.map(
                      (status) => DropdownMenuItem<String>(
                        value: status,
                        child: Text(status),
                      ),
                    ),
                  ],
                  onChanged: _isSubmitting
                      ? null
                      : (value) {
                          setState(
                            () => _selectedMaritalStatus = value ?? '',
                          );
                        },
                  validator: Validators.validateMaritalStatus,
                ),
                const SizedBox(height: 16),
                // Phone number
                Text(
                  'Contact Phone Number *',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  maxLength: AppConstants.maxPhoneLength,
                  enabled: !_isSubmitting,
                  decoration: const InputDecoration(
                    hintText: 'e.g. 03001234567 or +923001234567',
                    counterText: '',
                  ),
                  validator: Validators.validatePhoneNumber,
                ),
                const SizedBox(height: 16),
                // Optional Contact Name
                Text(
                  'Contact Name (Optional)',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _contactNameController,
                  maxLength: AppConstants.maxContactNameLength,
                  textCapitalization: TextCapitalization.words,
                  enabled: !_isSubmitting,
                  decoration: const InputDecoration(
                    hintText: 'Parent / Guardian / Self name',
                    counterText: '',
                  ),
                  validator: Validators.validateOptionalContactName,
                ),
                const SizedBox(height: 16),
                // Optional Email
                Text(
                  'Email for Expiry Notices (Optional)',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  maxLength: AppConstants.maxEmailLength,
                  enabled: !_isSubmitting,
                  decoration: const InputDecoration(
                    hintText: 'name@example.com',
                    counterText: '',
                  ),
                  validator: Validators.validateOptionalEmail,
                ),
                const SizedBox(height: 16),
                // Explicit Phone Consent Checkbox
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _consentValidationError
                          ? AppTheme.errorCrimson
                          : (isDark
                                ? AppTheme.darkBorder
                                : AppTheme.lightBorder),
                    ),
                  ),
                  child: CheckboxListTile(
                    value: _phoneConsent,
                    activeColor: AppTheme.primaryRose,
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    onChanged: _isSubmitting
                        ? null
                        : (checked) {
                            setState(() {
                              _phoneConsent = checked ?? false;
                              if (_phoneConsent) {
                                _consentValidationError = false;
                              }
                            });
                          },
                    title: const Text(
                      'I explicitly agree that my phone number may be shown publicly with my approved ad.',
                      style: TextStyle(fontSize: 13.5, height: 1.35),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Once revealed publicly, phone numbers can be copied by others.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_consentValidationError) ...[
                  const SizedBox(height: 6),
                  Text(
                    'You must accept public phone display consent to submit.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.errorCrimson,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _handleSubmitPressed,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_rounded, size: 18),
                    label: Text(
                      _isSubmitting
                          ? 'Submitting Advertisement...'
                          : 'Review & Submit Ad',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessBanner(
    AdSubmissionResponse response,
    ThemeData theme,
    bool isDark,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.successGreen.withValues(alpha: isDark ? 0.2 : 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.successGreen.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                color: AppTheme.successGreen,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  response.message.isNotEmpty
                      ? response.message
                      : 'Advertisement submitted for review.',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppTheme.successGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (response.referenceId != null)
            Text(
              'Reference ID: ${response.referenceId}'
              '${response.status != null ? ' · Status: ${response.status}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          const SizedBox(height: 6),
          Text(
            'Moderation Notice: Your advertisement is subject to Biah.pk review and approval before it becomes visible in the public listings. Submission does not publish immediately.',
            style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String message, ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.errorCrimson.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.errorCrimson.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppTheme.errorCrimson,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.errorCrimson,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
