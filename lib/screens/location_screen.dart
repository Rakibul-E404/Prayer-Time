// lib/screens/location_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/prayer_provider.dart';
import '../services/api_service.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  String _selectedCountry = 'Bangladesh';
  int _selectedMethod = 1;
  String _countrySearch = '';
  bool _showCountrySearch = false;

  final List<String> _countries = ApiService.getCountries();
  final List<Map<String, String>> _methods =
      ApiService.getCalculationMethods();

  @override
  void initState() {
    super.initState();
    final provider = context.read<PrayerProvider>();
    _selectedCountry = provider.country;
    _selectedMethod = provider.method;
  }

  @override
  void dispose() {
    super.dispose();
  }

  List<String> get _filteredCountries {
    if (_countrySearch.isEmpty) return _countries;
    return _countries
        .where((c) =>
            c.toLowerCase().contains(_countrySearch.toLowerCase()))
        .toList();
  }

  void _save() async {
    final provider = context.read<PrayerProvider>();
    // We use country name as city for the API fallback
    await provider.updateLocation(_selectedCountry, _selectedCountry, _selectedMethod);
    if (mounted) Navigator.pop(context);
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Location',
          style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'Save',
              style: TextStyle(
                  color: Color(0xFF6C9EFF),
                  fontSize: 15,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: Consumer<PrayerProvider>(
        builder: (context, provider, _) {
          final isLoading = provider.status == LoadStatus.loading;
          return AbsorbPointer(
            absorbing: isLoading,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionLabel('Select Country'),
                  const SizedBox(height: 10),
                  _buildCountrySelector(),
                  if (_showCountrySearch) ...[
                    const SizedBox(height: 8),
                    _buildCountrySearch(),
                  ],
                  const SizedBox(height: 24),
                  _sectionLabel('Calculation Method'),
                  const SizedBox(height: 10),
                  _buildMethodDropdown(),
                  const SizedBox(height: 40),
                  _buildSaveButton(isLoading),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        color: Colors.white.withOpacity(0.4),
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildCountrySelector() {
    return GestureDetector(
      onTap: () => setState(() => _showCountrySearch = !_showCountrySearch),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2035),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2A3550)),
        ),
        child: Row(
          children: [
            const Icon(Icons.public_rounded,
                color: Color(0xFF6C9EFF), size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _selectedCountry,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
            Icon(
              _showCountrySearch
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              color: const Color(0xFF6C9EFF),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountrySearch() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A2035),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2A3550)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search country...',
                hintStyle:
                    TextStyle(color: Colors.white.withOpacity(0.3)),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: Color(0xFF6C9EFF), size: 18),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      BorderSide(color: Colors.white.withOpacity(0.1)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      const BorderSide(color: Color(0xFF6C9EFF)),
                ),
                filled: true,
                fillColor: const Color(0xFF0A0E1A),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
              ),
              onChanged: (v) => setState(() => _countrySearch = v),
            ),
          ),
          SizedBox(
            height: 220,
            child: ListView.builder(
              itemCount: _filteredCountries.length,
              itemBuilder: (_, i) {
                final country = _filteredCountries[i];
                final selected = country == _selectedCountry;
                return ListTile(
                  dense: true,
                  title: Text(
                    country,
                    style: TextStyle(
                      color: selected
                          ? const Color(0xFF6C9EFF)
                          : Colors.white,
                      fontSize: 14,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  trailing: selected
                      ? const Icon(Icons.check_rounded,
                          color: Color(0xFF6C9EFF), size: 18)
                      : null,
                  onTap: () => setState(() {
                    _selectedCountry = country;
                    _showCountrySearch = false;
                    _countrySearch = '';
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMethodDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2035),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2A3550)),
      ),
      child: DropdownButton<int>(
        value: _selectedMethod,
        isExpanded: true,
        dropdownColor: const Color(0xFF1A2035),
        underline: const SizedBox(),
        icon: const Icon(Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF6C9EFF)),
        style: const TextStyle(color: Colors.white, fontSize: 13),
        items: _methods.map((m) {
          return DropdownMenuItem<int>(
            value: int.tryParse(m['id']!) ?? 1,
            child: Text(
              m['name']!,
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: (v) => setState(() => _selectedMethod = v ?? 1),
      ),
    );
  }

  Widget _buildSaveButton(bool isLoading) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : _save,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6C9EFF),
          disabledBackgroundColor: const Color(0xFF6C9EFF).withOpacity(0.4),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
            : const Text(
                'Apply Location',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }
}
