


import 'package:eclife/controller/BaseController.dart';
import 'package:eclife/controller/address_controller.dart';
import 'package:eclife/pages/address/model/address_model.dart';
import 'package:eclife/pages/address/model/region_model.dart';
import 'package:eclife/network/Api.dart';
import 'package:eclife/pages/address/region_bottom_sheet.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/utils/bottom_sheet_util.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:eclife/network/response/BaseResp.dart';

class RegionController extends BaseController {
  var regionCountries = <RegionOptionVO>[].obs;
  var regionStates = <RegionOptionVO>[].obs;
  var regionCities = <RegionOptionVO>[].obs;
  var selectedCountryIndex = 0.obs;
  var selectedStateIndex = 0.obs;
  var selectedCityIndex = 0.obs;
  var address = AddressDTO().obs;

  late TextEditingController locationController;
  late TextEditingController recipientNameController;
  late TextEditingController locationTextController;
  late TextEditingController phoneNumberController;
  late TextEditingController emailController;
  late TextEditingController address0Controller;
  late TextEditingController address1Controller;
  late TextEditingController postcodeController;

  RegionController(AddressDTO address) {
    this.address.value = address;
    locationController = TextEditingController(text: '');
    recipientNameController = TextEditingController(text: address.recipientName);
    locationTextController = TextEditingController(text: '');
    phoneNumberController = TextEditingController(text: address.phone);
    emailController = TextEditingController(text: address.mail);
    address0Controller = TextEditingController(text: address.detail);
    address1Controller = TextEditingController(text: address.detail1);
    postcodeController = TextEditingController(text: address.postcode);
  }

  void resetRegionList() {
    regionCountries.value = [];
    regionStates.value = [];
    regionCities.value = [];
  }

  void resetRegionIndex() {
    selectedCountryIndex.value = 0;
    selectedStateIndex.value = 0;
    selectedCityIndex.value = 0;
  }

  void loadRegionCountries() {
    sendReq(Api.getRegionCountries(), RegionResp());
  }

  void loadRegionStates(int countryId) {
    sendReq(Api.getRegionStates(), RegionResp(), queryParameters: {'countryId': countryId});
  }

  void loadRegionCities(int stateId) {
    sendReq(Api.getRegionCities(), RegionResp(), queryParameters: {'stateId': stateId});
  }

  void addAddress(AddressDTO address) {
    sendReq(Api.addAddress(), BaseResp(), data: address.toJson());
  }

  void editAddress(AddressDTO address) {
    sendReq(Api.editAddress(), BaseResp(), data: address.toJson());
  }

   @override
  void onReqSuccess<T>(T t, int code, String message, String path) {
    super.onReqSuccess(t, code, message, path);
    if (t is RegionResp) {
      if (path.contains(Api.getRegionCountries().path)) {
        regionCountries.value = t.result ?? [];
        regionCountries.refresh();
        if (regionCountries.isNotEmpty) {
          loadRegionStates(regionCountries.first.value ?? 0);
        }
      } else if (path.contains(Api.getRegionStates().path)) {
        regionStates.value = t.result ?? [];
        regionStates.refresh();
        if (regionStates.isNotEmpty) {
          loadRegionCities(regionStates.first.value ?? 0);
        }
      } else if (path.contains(Api.getRegionCities().path)) {
        regionCities.value = t.result ?? [];
        regionCities.refresh();
      }
    } else if (t is BaseResp) {
      if (path.contains(Api.addAddress().path)) {
        Fluttertoast.showToast(msg: message);
        Get.back();
      } else if (path.contains(Api.editAddress().path)) {
        Fluttertoast.showToast(msg: message);
        Get.back();
      }
      AddressController addressController = Get.find();
      addressController.getAddressList();
    }
  }

  @override
  void onReqError(int code, String message) {
    super.onReqError(code, message);
    Fluttertoast.showToast(msg: message);
  }

  void showRegionBottomSheet(String? defaultCountryLabel, String? defaultStateLabel, String? defaultCityLabel) {
    AppBottomSheet.showGet(
      RegionBottomSheet(
        defaultCountryLabel: defaultCountryLabel,
        defaultStateLabel: defaultStateLabel,
        defaultCityLabel: defaultCityLabel,
      ),
      bottomSafeAreaColor: AppColor.surface,
    );
  }

  void setRegion(String country, String state, String city) {
    address.value.country = country;
    address.value.state = state;
    address.value.city = city;
    address.refresh();
  }

  void saveAddress() {
    address.value.detail = address0Controller.text;
    address.value.detail1 = address1Controller.text;
    address.value.postcode = postcodeController.text;
    address.value.recipientName = recipientNameController.text;
    address.value.phone = phoneNumberController.text;
    address.value.mail = emailController.text;
    if (address.value.id == null) {
      addAddress(address.value);
    } else {
      editAddress(address.value);
    }
  }


}

  