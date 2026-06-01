import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/utils/bottom_sheet_util.dart';
import 'package:eclife/widget/app_back_icon.dart';

class AddEditAddressPage extends StatefulWidget {
  final String? addressId;

  const AddEditAddressPage({super.key, this.addressId});

  @override
  State<AddEditAddressPage> createState() => _AddEditAddressPageState();
}

class _AddEditAddressPageState extends State<AddEditAddressPage> {
  static Color get _lineColor => AppColor.border;
  static Color get _primaryTextColor => AppColor.textPrimary;
  static const Color _accentColor = Color(0xCCE45B3A);

  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _street1Controller;
  late final TextEditingController _street2Controller;
  late final TextEditingController _zipCodeController;

  bool _defaultShipping = false;
  bool _defaultBilling = false;
  bool _loading = false;
  bool _loadingCountries = false;
  bool _loadingStates = false;
  bool _loadingCities = false;
  String? _error;

  String? _selectedCountry;
  String? _selectedCity;
  String? _selectedState;
  List<RegionOption> _countryOptions = const [];
  List<RegionOption> _stateOptions = const [];
  List<RegionOption> _cityOptions = const [];
  RegionOption? _selectedCountryOption;
  RegionOption? _selectedStateOption;
  RegionOption? _selectedCityOption;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _street1Controller = TextEditingController();
    _street2Controller = TextEditingController();
    _zipCodeController = TextEditingController();
    _loadCountries();
    if (widget.addressId != null) {
      _loadDetail();
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _street1Controller.dispose();
    _street2Controller.dispose();
    _zipCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double scale = width / 375;
            double s(double value) => value * scale;

            return SizedBox(
              width: width,
              height: constraints.maxHeight,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(color: AppColor.pageBackground),
                  ),
                  Container(
                    width: width,
                    height: s(92),
                    color: AppColor.surface,
                    child: Stack(
                      children: [
                        Positioned(
                          left: s(12),
                          top: s(50),
                          width: s(24),
                          height: s(24),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: Get.back,
                            child: AppBackIcon(size: s(24)),
                          ),
                        ),
                        Positioned(
                          top: s(54),
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Text(
                              widget.addressId == null
                                  ? 'Add New Address'
                                  : 'Edit Address',
                              style: MinePageStyles.pageTitle(scale),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(height: 1, color: AppColor.divider),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: s(92),
                    bottom: 0,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          s(20),
                          0,
                          s(20),
                          MediaQuery.viewInsetsOf(context).bottom + s(34),
                        ),
                        child: Column(
                          children: [
                            SizedBox(height: s(14)),
                            _InputRow(
                              scale: scale,
                              label: 'First name',
                              requiredField: true,
                              controller: _firstNameController,
                            ),
                            _InputRow(
                              scale: scale,
                              label: 'Last name',
                              requiredField: true,
                              controller: _lastNameController,
                            ),
                            _InputRow(
                              scale: scale,
                              label: 'Phone number',
                              requiredField: true,
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                            ),
                            _InputRow(
                              scale: scale,
                              label: 'Email address',
                              requiredField: true,
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            _InputRow(
                              scale: scale,
                              label: 'Street address',
                              requiredField: true,
                              controller: _street1Controller,
                            ),
                            _InputRow(
                              scale: scale,
                              label: 'Street address 2',
                              requiredField: false,
                              controller: _street2Controller,
                            ),
                            _SelectRow(
                              scale: scale,
                              label: 'Country',
                              requiredField: true,
                              value: _selectedCountry,
                              loading: _loadingCountries,
                              onTap: _loadingCountries ? null : _selectCountry,
                            ),
                            _SelectRow(
                              scale: scale,
                              label: 'State',
                              requiredField: true,
                              value: _selectedState,
                              loading: _loadingStates,
                              onTap:
                                  _selectedCountryOption == null ||
                                      _loadingStates
                                  ? null
                                  : _selectState,
                            ),
                            _SelectRow(
                              scale: scale,
                              label: 'City',
                              requiredField: true,
                              value: _selectedCity,
                              loading: _loadingCities,
                              onTap:
                                  _selectedStateOption == null || _loadingCities
                                  ? null
                                  : _selectCity,
                            ),
                            _InputRow(
                              scale: scale,
                              label: 'ZIP code',
                              requiredField: true,
                              controller: _zipCodeController,
                              keyboardType: TextInputType.number,
                            ),
                            SizedBox(height: s(30)),
                            _CheckboxRow(
                              scale: scale,
                              value: _defaultShipping,
                              text: 'Use as my default shipping address.',
                              onTap: () {
                                setState(() {
                                  _defaultShipping = !_defaultShipping;
                                });
                              },
                            ),
                            SizedBox(height: s(17)),
                            _CheckboxRow(
                              scale: scale,
                              value: _defaultBilling,
                              text: 'Use as my default billing address.',
                              onTap: () {
                                setState(() {
                                  _defaultBilling = !_defaultBilling;
                                });
                              },
                            ),
                            SizedBox(height: s(124)),
                            if (_error != null)
                              Padding(
                                padding: EdgeInsets.only(bottom: s(12)),
                                child: Text(
                                  _error!,
                                  style: TextStyle(
                                    fontSize: s(12),
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _loading ? null : _save,
                              child: Container(
                                width: double.infinity,
                                height: s(42),
                                decoration: BoxDecoration(
                                  color: _accentColor,
                                  borderRadius: BorderRadius.circular(s(30)),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _loading ? 'Saving...' : 'Save',
                                  style: TextStyle(
                                    fontSize: s(16),
                                    height: 19 / 16,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                    letterSpacing: -0.33 * scale,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<RegionOption?> _selectRegionOption({
    required String title,
    required List<RegionOption> items,
    required RegionOption? currentValue,
    Future<List<RegionOption>> Function(String keyword)? onSearch,
  }) async {
    return AppBottomSheet.show<RegionOption>(
      context: context,
      backgroundColor: AppColor.surface,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return _RegionOptionPickerSheet(
          title: title,
          items: items,
          currentValue: currentValue,
          onSearch: onSearch,
        );
      },
    );
  }

  Future<void> _loadDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final item = await MineApiService.instance.fetchAddressDetail(
        widget.addressId!,
        showLoading: false,
      );
      final names = item.recipientName.trim().split(RegExp(r'\s+'));
      _firstNameController.text = names.isNotEmpty ? names.first : '';
      _lastNameController.text = names.length > 1
          ? names.sublist(1).join(' ')
          : '';
      _phoneController.text = item.phone;
      _emailController.text = item.mail;
      _street1Controller.text = item.detail;
      _street2Controller.text = item.detail1;
      _zipCodeController.text = item.postcode;
      _selectedCountry = item.country;
      _selectedCity = item.city;
      _selectedState = item.state;
      _defaultShipping = item.isDefaultShipping;
      _defaultBilling = item.isDefaultBilling;
      await _syncRegionSelectionFromDetail();
    } catch (error) {
      _error = error.toString();
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<void> _save() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await MineApiService.instance.saveAddress(
        AddressItem(
          id: widget.addressId ?? '',
          recipientName:
              '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}'
                  .trim(),
          phone: _phoneController.text.trim(),
          company: '',
          country: _selectedCountry ?? '',
          state: _selectedState ?? '',
          city: _selectedCity ?? '',
          detail: _street1Controller.text.trim(),
          detail1: _street2Controller.text.trim(),
          postcode: _zipCodeController.text.trim(),
          mail: _emailController.text.trim(),
          isDefaultBilling: _defaultBilling,
          isDefaultShipping: _defaultShipping,
        ),
        isEdit: widget.addressId != null,
        showLoading: false,
      );
      if (!mounted) return;
      Get.back(result: true);
    } catch (error) {
      setState(() {
        _error = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<void> _loadCountries() async {
    setState(() {
      _loadingCountries = true;
    });
    try {
      final countries = await MineApiService.instance.fetchCountries(
        limit: 200,
      );
      if (!mounted) return;
      setState(() {
        _countryOptions = countries;
      });
      if ((_selectedCountry ?? '').isNotEmpty) {
        await _syncRegionSelectionFromDetail();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingCountries = false;
        });
      }
    }
  }

  Future<void> _syncRegionSelectionFromDetail() async {
    if (_countryOptions.isEmpty || (_selectedCountry ?? '').isEmpty) return;
    final country = await _findCountryOptionByLabel(_selectedCountry!);
    if (country == null) return;
    _selectedCountryOption = country;
    await _loadStates(country, syncOnly: true);
    if ((_selectedState ?? '').isEmpty) return;
    final state = await _findStateOptionByLabel(
      countryId: country.value,
      label: _selectedState!,
    );
    if (state == null) return;
    _selectedStateOption = state;
    await _loadCities(state, syncOnly: true);
    if ((_selectedCity ?? '').isEmpty) return;
    final city = await _findCityOptionByLabel(
      state: state,
      label: _selectedCity!,
    );
    if (city != null) {
      _selectedCityOption = city;
    }
  }

  Future<void> _loadStates(
    RegionOption country, {
    bool syncOnly = false,
  }) async {
    setState(() {
      _loadingStates = true;
      if (!syncOnly) {
        _stateOptions = const [];
        _cityOptions = const [];
      }
    });
    try {
      final states = await MineApiService.instance.fetchStates(
        countryId: country.value,
        limit: 200,
      );
      if (!mounted) return;
      setState(() {
        _stateOptions = states;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingStates = false;
        });
      }
    }
  }

  Future<void> _loadCities(RegionOption state, {bool syncOnly = false}) async {
    setState(() {
      _loadingCities = true;
      if (!syncOnly) {
        _cityOptions = const [];
      }
    });
    try {
      final cities = state.leaf
          ? <RegionOption>[state]
          : await MineApiService.instance.fetchCities(
              stateId: state.value,
              limit: 200,
            );
      if (!mounted) return;
      setState(() {
        _cityOptions = cities.isEmpty ? <RegionOption>[state] : cities;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingCities = false;
        });
      }
    }
  }

  Future<void> _selectCountry() async {
    final result = await _selectRegionOption(
      title: 'Country',
      items: _countryOptions,
      currentValue: _selectedCountryOption,
      onSearch: (keyword) =>
          MineApiService.instance.fetchCountries(keyword: keyword, limit: 200),
    );
    if (result == null) return;
    setState(() {
      _selectedCountryOption = result;
      _selectedCountry = result.label;
      _selectedStateOption = null;
      _selectedCityOption = null;
      _selectedState = null;
      _selectedCity = null;
    });
    await _loadStates(result);
  }

  Future<void> _selectState() async {
    final result = await _selectRegionOption(
      title: 'State',
      items: _stateOptions,
      currentValue: _selectedStateOption,
      onSearch: (keyword) => MineApiService.instance.fetchStates(
        countryId: _selectedCountryOption!.value,
        keyword: keyword,
        limit: 200,
      ),
    );
    if (result == null) return;
    setState(() {
      _selectedStateOption = result;
      _selectedState = result.label;
      _selectedCityOption = null;
      _selectedCity = null;
    });
    await _loadCities(result);
  }

  Future<void> _selectCity() async {
    final result = await _selectRegionOption(
      title: 'City',
      items: _cityOptions,
      currentValue: _selectedCityOption,
      onSearch: _selectedStateOption!.leaf
          ? null
          : (keyword) => MineApiService.instance.fetchCities(
              stateId: _selectedStateOption!.value,
              keyword: keyword,
              limit: 200,
            ),
    );
    if (result == null) return;
    setState(() {
      _selectedCityOption = result;
      _selectedCity = result.label;
    });
  }

  Future<RegionOption?> _findCountryOptionByLabel(String label) async {
    final matched = _matchRegionOptionByLabel(_countryOptions, label);
    if (matched != null) return matched;
    final remote = await MineApiService.instance.fetchCountries(
      keyword: label,
      limit: 200,
    );
    final option = _matchRegionOptionByLabel(remote, label);
    if (option != null && mounted) {
      setState(() {
        _countryOptions = _mergeRegionOption(_countryOptions, option);
      });
    }
    return option;
  }

  Future<RegionOption?> _findStateOptionByLabel({
    required int countryId,
    required String label,
  }) async {
    final matched = _matchRegionOptionByLabel(_stateOptions, label);
    if (matched != null) return matched;
    final remote = await MineApiService.instance.fetchStates(
      countryId: countryId,
      keyword: label,
      limit: 200,
    );
    final option = _matchRegionOptionByLabel(remote, label);
    if (option != null && mounted) {
      setState(() {
        _stateOptions = _mergeRegionOption(_stateOptions, option);
      });
    }
    return option;
  }

  Future<RegionOption?> _findCityOptionByLabel({
    required RegionOption state,
    required String label,
  }) async {
    final matched = _matchRegionOptionByLabel(_cityOptions, label);
    if (matched != null) return matched;
    if (state.leaf && state.label.toLowerCase() == label.trim().toLowerCase()) {
      if (mounted) {
        setState(() {
          _cityOptions = _mergeRegionOption(_cityOptions, state);
        });
      }
      return state;
    }
    final remote = await MineApiService.instance.fetchCities(
      stateId: state.value,
      keyword: label,
      limit: 200,
    );
    final option = _matchRegionOptionByLabel(remote, label);
    if (option != null && mounted) {
      setState(() {
        _cityOptions = _mergeRegionOption(_cityOptions, option);
      });
    }
    return option;
  }

  RegionOption? _matchRegionOptionByLabel(
    List<RegionOption> items,
    String label,
  ) {
    final normalized = label.trim().toLowerCase();
    return items
        .where((item) => item.label.trim().toLowerCase() == normalized)
        .firstOrNull;
  }

  List<RegionOption> _mergeRegionOption(
    List<RegionOption> items,
    RegionOption option,
  ) {
    if (items.any((item) => item.value == option.value)) {
      return items;
    }
    return <RegionOption>[...items, option];
  }
}

class _RegionOptionPickerSheet extends StatefulWidget {
  final String title;
  final List<RegionOption> items;
  final RegionOption? currentValue;
  final Future<List<RegionOption>> Function(String keyword)? onSearch;

  const _RegionOptionPickerSheet({
    required this.title,
    required this.items,
    required this.currentValue,
    required this.onSearch,
  });

  @override
  State<_RegionOptionPickerSheet> createState() =>
      _RegionOptionPickerSheetState();
}

class _RegionOptionPickerSheetState extends State<_RegionOptionPickerSheet> {
  late final TextEditingController _searchController;
  late List<RegionOption> _items;
  Timer? _searchDebounce;
  bool _loading = false;
  String? _error;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _items = widget.items;
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      unawaited(_reloadItems(value));
    });
  }

  Future<void> _reloadItems(String keyword) async {
    final trimmedKeyword = keyword.trim();
    if (widget.onSearch == null) {
      setState(() {
        _error = null;
        if (trimmedKeyword.isEmpty) {
          _items = widget.items;
        } else {
          _items = widget.items
              .where(
                (item) => item.label.toLowerCase().contains(
                  trimmedKeyword.toLowerCase(),
                ),
              )
              .toList(growable: false);
        }
      });
      return;
    }

    final currentRequestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await widget.onSearch!(trimmedKeyword);
      if (!mounted || currentRequestId != _requestId) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || currentRequestId != _requestId) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.72,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Text(
                  'Select ${widget.title}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textPrimary,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: TextField(
                  controller: _searchController,
                  onChanged: _handleSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search ${widget.title}',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                    filled: true,
                    fillColor: const Color(0xFFF7F7F7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Expanded(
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
                              fontSize: 13,
                              color: Colors.redAccent,
                            ),
                          ),
                        ),
                      )
                    : _items.isEmpty
                    ? Center(
                        child: Text(
                          'No matching ${widget.title.toLowerCase()} found.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColor.textSecondary,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: _items.length,
                        separatorBuilder: (_, separatorIndex) =>
                            Divider(height: 1),
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          final selected =
                              item.value == widget.currentValue?.value;
                          return ListTile(
                            title: Text(item.label),
                            trailing: selected
                                ? SvgPicture.asset(
                                    'assets/images/edit_gender_check.svg',
                                    width: 18,
                                    height: 18,
                                  )
                                : null,
                            onTap: () => Get.back(result: item),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputRow extends StatelessWidget {
  final double scale;
  final String label;
  final bool requiredField;
  final TextEditingController controller;
  final TextInputType keyboardType;

  const _InputRow({
    required this.scale,
    required this.label,
    required this.requiredField,
    required this.controller,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 44 * scale,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  style: TextStyle(
                    fontSize: 14 * scale,
                    height: 17 / 14,
                    fontWeight: FontWeight.w400,
                    color: _AddEditAddressPageState._primaryTextColor,
                    letterSpacing: -0.33 * scale,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isCollapsed: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: requiredField ? '$label*' : label,
                    hintStyle: TextStyle(
                      fontSize: 14 * scale,
                      height: 17 / 14,
                      fontWeight: FontWeight.w400,
                      color: _AddEditAddressPageState._primaryTextColor,
                      letterSpacing: -0.33 * scale,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(height: 1, color: _AddEditAddressPageState._lineColor),
      ],
    );
  }
}

class _SelectRow extends StatelessWidget {
  final double scale;
  final String label;
  final bool requiredField;
  final String? value;
  final VoidCallback? onTap;
  final bool loading;

  const _SelectRow({
    required this.scale,
    required this.label,
    required this.requiredField,
    required this.value,
    this.loading = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            height: 44 * scale,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    loading
                        ? 'Loading...'
                        : value ?? (requiredField ? '$label*' : label),
                    style: TextStyle(
                      fontSize: 14 * scale,
                      height: 17 / 14,
                      fontWeight: FontWeight.w400,
                      color: _AddEditAddressPageState._primaryTextColor,
                      letterSpacing: -0.33 * scale,
                    ),
                  ),
                ),
                RotatedBox(
                  quarterTurns: 3,
                  child: SvgPicture.asset(
                    'assets/images/edit_profile_back.svg',
                    width: 14 * scale,
                    height: 14 * scale,
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(height: 1, color: _AddEditAddressPageState._lineColor),
      ],
    );
  }
}

class _CheckboxRow extends StatelessWidget {
  final double scale;
  final bool value;
  final String text;
  final VoidCallback onTap;

  const _CheckboxRow({
    required this.scale,
    required this.value,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        children: [
          value
              ? Image.asset(
                  'assets/images/checkbox_checked.png',
                  width: 16 * scale,
                  height: 16 * scale,
                  fit: BoxFit.contain,
                )
              : Image.asset(
                  'assets/images/checkbox_unchecked.png',
                  width: 16 * scale,
                  height: 16 * scale,
                  fit: BoxFit.contain,
                ),
          SizedBox(width: 6 * scale),
          Text(
            text,
            style: TextStyle(
              fontSize: 14 * scale,
              height: 17 / 14,
              fontWeight: FontWeight.w400,
              color: AppColor.textPrimary,
              letterSpacing: -0.33 * scale,
            ),
          ),
        ],
      ),
    );
  }
}
