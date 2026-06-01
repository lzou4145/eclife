import 'package:eclife/controller/address_controller.dart';
import 'package:eclife/controller/region_controller.dart';
import 'package:eclife/pages/address/model/region_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:eclife/common/app_color.dart';

class RegionBottomSheet extends StatefulWidget {
  String? defaultCountryLabel;
  String? defaultStateLabel;
  String? defaultCityLabel;

  RegionBottomSheet({
    super.key,
    this.defaultCountryLabel,
    this.defaultStateLabel,
    this.defaultCityLabel,
  });

  @override
  State<RegionBottomSheet> createState() => _RegionBottomSheetState();
}

class _RegionBottomSheetState extends State<RegionBottomSheet> {
  static const double _pickerItemExtent = 44;

  bool countryLoading = false;
  bool stateLoading = false;
  bool cityLoading = false;

  late RegionController regionController;

  /// 单列滚轮文案：高度与 [itemExtent] 一致并居中，避免长文案溢出。
  Widget _pickerItemLabel(String label) {
    return SizedBox(
      height: _pickerItemExtent,
      width: double.infinity,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1,
              color: AppColor.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    regionController = Get.find<RegionController>();
    if (regionController.regionCountries.isEmpty ||
        regionController.regionStates.isEmpty ||
        regionController.regionCities.isEmpty) {
      print(1111);
      regionController.resetRegionList();
      regionController.loadRegionCountries();
    } else {
      if (regionController.address.value.country?.isNotEmpty == true &&
          regionController.address.value.state?.isNotEmpty == true &&
          regionController.address.value.city?.isNotEmpty == true) {
        regionController.selectedCountryIndex.value = regionController
            .regionCountries
            .indexWhere(
              (element) =>
                  element.label == regionController.address.value.country,
            );
        regionController.selectedStateIndex.value = regionController
            .regionStates
            .indexWhere(
              (element) =>
                  element.label == regionController.address.value.state,
            );
        regionController.selectedCityIndex.value = regionController.regionCities
            .indexWhere(
              (element) => element.label == regionController.address.value.city,
            );
        print(2222);
      } else {
        print(3333);
        regionController.resetRegionIndex();
      }
    }
    if (regionController.selectedCountryIndex.value < 0 ||
        regionController.selectedStateIndex.value < 0 ||
        regionController.selectedCityIndex.value < 0) {
      print(4444);
      regionController.resetRegionIndex();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      color: AppColor.surface,
      child: Column(
        children: [
          // 工具栏
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  '取消',
                  style: TextStyle(color: AppColor.textSecondary),
                ),
              ),
              TextButton(
                onPressed: () {
                  print(
                    "选中: ${regionController.regionCountries[regionController.selectedCountryIndex.value].label ?? ''}, ${regionController.regionStates[regionController.selectedStateIndex.value].label ?? ''}, ${regionController.regionCities[regionController.selectedCityIndex.value].label ?? ''}",
                  );
                  // Get.back(result: {
                  //   'country': regionController.regionCountries[regionController.selectedCountryIndex.value].label ?? '',
                  //   'state': regionController.regionStates[regionController.selectedStateIndex.value].label ?? '',
                  //   'city': regionController.regionCities[regionController.selectedCityIndex.value].label ?? '',
                  // });
                  regionController.setRegion(
                    regionController
                            .regionCountries[regionController
                                .selectedCountryIndex
                                .value]
                            .label ??
                        '',
                    regionController
                            .regionStates[regionController
                                .selectedStateIndex
                                .value]
                            .label ??
                        '',
                    regionController
                            .regionCities[regionController
                                .selectedCityIndex
                                .value]
                            .label ??
                        '',
                  );
                  Get.back();
                },
                child: Text(
                  '确定',
                  style: TextStyle(
                    color: AppColor.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          // 三级滚轮
          Obx(
            () => Expanded(
              child: Row(
                children: [
                  // 一级
                  Expanded(
                    child: ClipRect(
                      child: countryLoading
                          ? Center(child: CircularProgressIndicator())
                          : CupertinoPicker(
                              itemExtent: _pickerItemExtent,
                              scrollController: FixedExtentScrollController(
                                initialItem: regionController
                                    .selectedCountryIndex.value,
                              ),
                              onSelectedItemChanged: (index) {
                                regionController.selectedCountryIndex.value =
                                    index;
                                regionController.selectedStateIndex.value = 0;
                                regionController.selectedCityIndex.value = 0;
                                regionController.loadRegionStates(
                                  regionController
                                          .regionCountries[index]
                                          .value ??
                                      0,
                                );
                              },
                              children: regionController.regionCountries
                                  .map(
                                    (item) => _pickerItemLabel(
                                      item.label ?? '',
                                    ),
                                  )
                                  .toList(),
                            ),
                    ),
                  ),
                  //二级
                  Expanded(
                    child: ClipRect(
                      child: stateLoading
                          ? Center(child: CircularProgressIndicator())
                          : regionController.regionStates.isEmpty
                          ? Center(
                              child: Text(
                                'No data',
                                style: TextStyle(
                                  color: AppColor.textSecondary,
                                ),
                              ),
                            )
                          : CupertinoPicker(
                              itemExtent: _pickerItemExtent,
                              scrollController: FixedExtentScrollController(
                                initialItem:
                                    regionController.selectedStateIndex.value,
                              ),
                              onSelectedItemChanged: (index) {
                                regionController.selectedStateIndex.value =
                                    index;
                                if (index <
                                    regionController.regionStates.length) {
                                  regionController.selectedCityIndex.value = 0;
                                  regionController.loadRegionCities(
                                    regionController
                                            .regionStates[index]
                                            .value ??
                                        0,
                                  );
                                }
                              },
                              children: regionController.regionStates
                                  .map(
                                    (item) => _pickerItemLabel(
                                      item.label ?? '',
                                    ),
                                  )
                                  .toList(),
                            ),
                    ),
                  ),
                  // 三级
                  Expanded(
                    child: ClipRect(
                      child: cityLoading
                          ? Center(child: CircularProgressIndicator())
                          : regionController.regionCities.isEmpty
                          ? Center(
                              child: Text(
                                'No data',
                                style: TextStyle(
                                  color: AppColor.textSecondary,
                                ),
                              ),
                            )
                          : CupertinoPicker(
                              itemExtent: _pickerItemExtent,
                              scrollController: FixedExtentScrollController(
                                initialItem:
                                    regionController.selectedCityIndex.value,
                              ),
                              onSelectedItemChanged: (index) {
                                regionController.selectedCityIndex.value =
                                    index;
                              },
                              children: regionController.regionCities
                                  .map(
                                    (item) => _pickerItemLabel(
                                      item.label ?? '',
                                    ),
                                  )
                                  .toList(),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
