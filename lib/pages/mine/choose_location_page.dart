import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';

class ChooseLocationPage extends StatefulWidget {
  final String? initialValue;

  const ChooseLocationPage({super.key, this.initialValue});

  @override
  State<ChooseLocationPage> createState() => _ChooseLocationPageState();
}

class _ChooseLocationPageState extends State<ChooseLocationPage> {
  static Color get _primaryTextColor => AppColor.textPrimary;
  static const Color _disabledAccentColor = Color(0x80E45B3A);
  static Color get _accentColor => AppColor.primary;
  static Color get _lineColor => AppColor.divider;

  final ScrollController _scrollController = ScrollController();

  List<RegionOption> _countries = const [];
  List<RegionOption> _states = const [];
  List<RegionOption> _cities = const [];

  RegionOption? _selectedCountry;
  RegionOption? _selectedState;
  RegionOption? _selectedCity;

  bool _loading = true;
  bool _loadingStates = false;
  bool _loadingCities = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCountries();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double scale = width / 375;
            double s(double value) => value * scale;

            final items = _currentItems;
            final loadingSection = _isCurrentSectionLoading;

            return Stack(
              children: [
                Positioned(
                  left: 0,
                  top: s(48),
                  right: 0,
                  child: Container(height: 1, color: AppColor.divider),
                ),
                Positioned(
                  left: s(12),
                  top: s(12),
                  width: s(24),
                  height: s(24),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: Get.back,
                    child: AppBackIcon(size: s(24)),
                  ),
                ),
                Positioned(
                  top: s(16),
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      _title,
                      style: MinePageStyles.pageTitle(scale),
                    ),
                  ),
                ),
                Positioned(
                  right: s(20),
                  top: s(12),
                  height: s(24),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _selectedCity == null
                        ? null
                        : () => Get.back(result: _buildResultLabel()),
                    child: Center(
                      child: Text(
                        'Save',
                        style: TextStyle(
                          fontSize: s(14),
                          height: 17 / 14,
                          fontWeight: FontWeight.w600,
                          color: _selectedCity == null
                              ? _disabledAccentColor
                              : _accentColor,
                          letterSpacing: -0.33 * scale,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: s(16),
                  top: s(64),
                  right: s(16),
                  bottom: 0,
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.textSecondary,
                              ),
                            ),
                          ),
                        )
                      : Stack(
                          children: [
                            ListView.builder(
                              controller: _scrollController,
                              physics: const BouncingScrollPhysics(),
                              padding: EdgeInsets.zero,
                              itemCount: items.length,
                              itemBuilder: (context, index) {
                                final item = items[index];
                                final selected = _isSelected(item);
                                return GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _handleItemTap(item),
                                  child: Container(
                                    height: s(53),
                                    decoration: BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                          color: _lineColor,
                                          width: index == items.length - 1
                                              ? 1.212 * scale
                                              : 1,
                                        ),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.only(top: s(12.2)),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Align(
                                              alignment: Alignment.topLeft,
                                              child: Text(
                                                item.label,
                                                style: TextStyle(
                                                  fontSize: s(16),
                                                  height: 24 / 16,
                                                  fontWeight: FontWeight.w400,
                                                  color: AppColor.textPrimary,
                                                ),
                                              ),
                                            ),
                                          ),
                                          if (selected)
                                            Padding(
                                              padding: EdgeInsets.only(
                                                right: s(4),
                                              ),
                                              child: SizedBox(
                                                width: s(18),
                                                height: s(18),
                                                child: SvgPicture.asset(
                                                  'assets/images/edit_gender_check.svg',
                                                  width: s(18),
                                                  height: s(18),
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            if (loadingSection)
                              const Positioned.fill(
                                child: Align(
                                  alignment: Alignment.center,
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                          ],
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String get _title {
    if (_selectedCountry == null) {
      return 'Choose Country';
    }
    if (_selectedState == null) {
      return 'Choose State';
    }
    return 'Choose City';
  }

  List<RegionOption> get _currentItems {
    if (_selectedCountry == null) {
      return _countries;
    }
    if (_selectedState == null) {
      return _states;
    }
    return _cities;
  }

  bool get _isCurrentSectionLoading {
    if (_selectedCountry == null) {
      return false;
    }
    if (_selectedState == null) {
      return _loadingStates;
    }
    return _loadingCities;
  }

  bool _isSelected(RegionOption option) {
    if (_selectedCountry == null) {
      return option.value == _selectedCountry?.value;
    }
    if (_selectedState == null) {
      return option.value == _selectedState?.value;
    }
    return option.value == _selectedCity?.value;
  }

  Future<void> _loadCountries() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final countries = await MineApiService.instance.fetchCountries(
        limit: 200,
      );
      if (!mounted) return;
      setState(() {
        _countries = countries;
        _loading = false;
      });
    } catch (error) {
      logMineError(error);
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load locations. Please try again later.';
        _loading = false;
      });
    }
  }

  Future<void> _handleItemTap(RegionOption item) async {
    if (_selectedCountry == null) {
      setState(() {
        _selectedCountry = item;
        _selectedState = null;
        _selectedCity = null;
        _states = const [];
        _cities = const [];
        _loadingStates = true;
      });
      try {
        final states = await MineApiService.instance.fetchStates(
          countryId: item.value,
          limit: 200,
        );
        if (!mounted) return;
        setState(() {
          _states = states;
          _loadingStates = false;
        });
      } catch (error) {
        logMineError(error);
        if (!mounted) return;
        setState(() {
          _loadingStates = false;
          _error = 'Unable to load states. Please try again later.';
        });
      }
      return;
    }

    if (_selectedState == null) {
      setState(() {
        _selectedState = item;
        _selectedCity = null;
        _cities = const [];
        _loadingCities = true;
      });
      try {
        final cities = item.leaf
            ? <RegionOption>[item]
            : await MineApiService.instance.fetchCities(
                stateId: item.value,
                limit: 200,
              );
        if (!mounted) return;
        setState(() {
          _cities = cities.isEmpty ? <RegionOption>[item] : cities;
          _loadingCities = false;
        });
      } catch (error) {
        logMineError(error);
        if (!mounted) return;
        setState(() {
          _loadingCities = false;
          _error = 'Unable to load cities. Please try again later.';
        });
      }
      return;
    }

    setState(() {
      _selectedCity = item;
    });
  }

  String _buildResultLabel() {
    final parts = <String>[
      _selectedCountry?.label ?? '',
      _selectedState?.label ?? '',
      _selectedCity?.label ?? '',
    ].where((item) => item.trim().isNotEmpty).toList(growable: false);

    final deduped = <String>[];
    for (final part in parts) {
      if (deduped.isEmpty || deduped.last != part) {
        deduped.add(part);
      }
    }
    return deduped.join(', ');
  }
}
