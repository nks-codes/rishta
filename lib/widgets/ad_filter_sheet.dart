import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/validators.dart';
import '../models/ad_filter.dart';

/// Bottom sheet allowing users to configure filters before applying them.
///
/// API requests are only triggered when the user taps "Apply Filters" or
/// "Clear Filters", preventing unnecessary network traffic while editing fields.
class AdFilterSheet extends StatefulWidget {
  const AdFilterSheet({
    super.key,
    required this.initialFilter,
    required this.cities,
    required this.isLoadingCities,
    this.citiesError,
    required this.onRefreshCities,
  });

  final AdFilter initialFilter;
  final List<String> cities;
  final bool isLoadingCities;
  final String? citiesError;
  final Future<List<String>> Function() onRefreshCities;

  @override
  State<AdFilterSheet> createState() => _AdFilterSheetState();
}

class _AdFilterSheetState extends State<AdFilterSheet> {
  final _formKey = GlobalKey<FormState>();
  late String _selectedCity;
  late String _selectedGender;
  late String _selectedMaritalStatus;
  late TextEditingController _minAgeController;
  late TextEditingController _maxAgeController;
  late List<String> _cities;
  late bool _loadingCities;
  String? _citiesError;
  String? _ageRangeError;

  @override
  void initState() {
    super.initState();
    _selectedCity = widget.initialFilter.city;
    _selectedGender = widget.initialFilter.gender;
    _selectedMaritalStatus = widget.initialFilter.maritalStatus;
    _minAgeController = TextEditingController(
      text: widget.initialFilter.minAge?.toString() ?? '',
    );
    _maxAgeController = TextEditingController(
      text: widget.initialFilter.maxAge?.toString() ?? '',
    );
    _cities = List<String>.from(widget.cities);
    _loadingCities = widget.isLoadingCities;
    _citiesError = widget.citiesError;
  }

  @override
  void dispose() {
    _minAgeController.dispose();
    _maxAgeController.dispose();
    super.dispose();
  }

  Future<void> _reloadCities() async {
    setState(() {
      _loadingCities = true;
      _citiesError = null;
    });
    try {
      final fetched = await widget.onRefreshCities();
      if (!mounted) return;
      setState(() {
        _cities = fetched;
        _loadingCities = false;
        if (_selectedCity.isNotEmpty && !_cities.contains(_selectedCity)) {
          _selectedCity = '';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingCities = false;
        _citiesError = e.toString();
      });
    }
  }

  void _apply() {
    setState(() => _ageRangeError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final minText = _minAgeController.text.trim();
    final maxText = _maxAgeController.text.trim();
    final minAge = minText.isEmpty ? null : int.tryParse(minText);
    final maxAge = maxText.isEmpty ? null : int.tryParse(maxText);

    if (minAge != null && maxAge != null && minAge > maxAge) {
      setState(() {
        _ageRangeError = 'Minimum age cannot exceed maximum age.';
      });
      return;
    }

    Navigator.of(context).pop(
      AdFilter(
        city: _selectedCity,
        gender: _selectedGender,
        maritalStatus: _selectedMaritalStatus,
        minAge: minAge,
        maxAge: maxAge,
      ),
    );
  }

  void _clear() {
    Navigator.of(context).pop(AdFilter.empty);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppTheme.darkMutedInk : AppTheme.lightMutedInk;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final cityItems = <String>[
      ..._cities,
      if (_selectedCity.isNotEmpty && !_cities.contains(_selectedCity))
        _selectedCity,
    ];

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Filter Advertisements',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      tooltip: 'Close filters',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      'City',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    if (_loadingCities)
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      TextButton(
                        onPressed: _reloadCities,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 32),
                        ),
                        child: const Text('Refresh cities'),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  key: ValueKey('city_$_selectedCity'),
                  initialValue: cityItems.contains(_selectedCity)
                      ? _selectedCity
                      : '',
                  decoration: const InputDecoration(
                    hintText: 'All cities',
                  ),
                  items: [
                    const DropdownMenuItem<String>(
                      value: '',
                      child: Text('All cities'),
                    ),
                    ...cityItems.map(
                      (city) => DropdownMenuItem<String>(
                        value: city,
                        child: Text(city),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedCity = value ?? '');
                  },
                ),
                if (_citiesError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _citiesError!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.errorCrimson,
                    ),
                  ),
                ] else if (!_loadingCities && cityItems.isEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'No active cities are currently returned by the API.',
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  'Gender',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment<String>(value: '', label: Text('All')),
                    ButtonSegment<String>(value: 'Male', label: Text('Male')),
                    ButtonSegment<String>(
                      value: 'Female',
                      label: Text('Female'),
                    ),
                  ],
                  selected: {_selectedGender},
                  onSelectionChanged: (selection) {
                    setState(() => _selectedGender = selection.first);
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Age Range (${AppConstants.minAge}–${AppConstants.maxAge})',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _minAgeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Min age',
                          hintText: '18',
                        ),
                        validator: Validators.validateOptionalFilterAge,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _maxAgeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Max age',
                          hintText: '100',
                        ),
                        validator: Validators.validateOptionalFilterAge,
                      ),
                    ),
                  ],
                ),
                if (_ageRangeError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _ageRangeError!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.errorCrimson,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  'Marital Status',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _selectedMaritalStatus,
                  items: [
                    const DropdownMenuItem<String>(
                      value: '',
                      child: Text('Any marital status'),
                    ),
                    ...AppConstants.maritalStatuses.map(
                      (status) => DropdownMenuItem<String>(
                        value: status,
                        child: Text(status),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedMaritalStatus = value ?? '');
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _clear,
                        child: const Text('Clear Filters'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _apply,
                        child: const Text('Apply Filters'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
