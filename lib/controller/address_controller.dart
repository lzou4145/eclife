import 'package:eclife/controller/BaseController.dart';

import 'package:eclife/network/Api.dart';
import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/address/AddressListBottomSheet.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/utils/bottom_sheet_util.dart';
import 'package:eclife/pages/address/model/address_model.dart';
import 'package:eclife/pages/address/model/region_model.dart';
import 'package:eclife/pages/address/region_bottom_sheet.dart';
import 'package:get/get.dart';


class AddressController extends BaseController {

  var selectedShippingAddress = Rxn<AddressDTO>();
  var selectedBillingAddress = Rxn<AddressDTO>();
  var sameAddress = false.obs;
  var addressList = <AddressDTO>[].obs;
  var addressDetail = Rxn<AddressDTO>();
  var addressType = AddressType.both.obs;
  
  AddressController();

  @override
  void onReqSuccess<T>(T t, int code, String message, String path) {
    super.onReqSuccess(t, code, message, path);
    if (t is AddressDefaultResp) {
      if (path.contains(Api.getDefaultShippingAddress().path)) {
        selectedShippingAddress.value = t.result;
        selectedBillingAddress.refresh();
      } else if (path.contains(Api.getDefaultBillingAddress().path)) {
        selectedBillingAddress.value = t.result;
        selectedShippingAddress.refresh();
      } else  if (path.contains(Api.getAddressDetail().path)) {
        addressDetail.value = t.result;
        addressList.refresh();
      } 
    } else if (t is AddressListResp) {
      addressList.value = t.result ?? [];
      var checkShippingAddress = addressList.firstWhereOrNull((element) => element.id == selectedShippingAddress.value?.id);
      var checkBillingAddress = addressList.firstWhereOrNull((element) => element.id == selectedBillingAddress.value?.id);
      if (checkShippingAddress == null) {
        selectedShippingAddress.value = null;
      }
      if (checkBillingAddress == null) {
        selectedBillingAddress.value = null;
      }
    } else if (t is BaseResp) {
       if (path.contains(Api.setDefaultAddress().path)) {
        print('set default address success');
        getAddressList();
      } else if (path.contains(Api.deleteAddress().path)) {
        print('delete address success');
        getAddressList();
      }
    }
  }

  void getShippingAddress() {
    sendReq(Api.getDefaultShippingAddress(), AddressDefaultResp());
  }

  void getBillingAddress() {
    sendReq(Api.getDefaultBillingAddress(), AddressDefaultResp());
  }

  void getAddressList() {
    sendReq(Api.getAddressList(), AddressListResp());
  }

  void getAddressDetail(String id) {
    sendReq(Api.getAddressDetail(), AddressDefaultResp(), queryParameters: {'id': id});
  }

  /// [countryId] 必填；[keyword]、[limit] 可选（有 keyword 时服务端默认 limit 50，最大 200）
  void getRegionStates(int countryId, {String? keyword, int? limit}) {
    final q = <String, dynamic>{'countryId': countryId};
    if (keyword != null && keyword.isNotEmpty) {
      q['keyword'] = keyword;
    }
    if (limit != null) {
      q['limit'] = limit;
    }
    sendReq(Api.getRegionStates(), RegionResp(), queryParameters: q);
  }

  void addAddress(AddressDTO address) {
    sendReq(Api.addAddress(), BaseResp(), data: address.toJson());
  }

  void editAddress(AddressDTO address) {
    sendReq(Api.editAddress(), BaseResp(), data: address.toJson());
  }

  void deleteAddress(String id) {
    sendReq(Api.deleteAddress(), BaseResp(), queryParameters: {'id': id});
  }

  void setDefaultAddress(String id) {
    sendReq(Api.setDefaultAddress(), BaseResp(), queryParameters: {'id': id, 'addressType': addressType.value.name});
  }

  void showAddressListBottomSheet(AddressType addressType) {
    this.addressType.value = addressType;
    AppBottomSheet.showGet(
      AddressListBottomSheet(),
      bottomSafeAreaColor: AppColor.surface,
    );
  }

  AddressDTO? getSelectedAddress() {
    return addressType.value == AddressType.shipping ? 
    selectedShippingAddress.value : addressType.value == AddressType.billing ? 
    selectedBillingAddress.value : null;
  }

  void selectAddress(AddressDTO? address) {
    if (address == null) {
      return;
    }
    if (addressType.value == AddressType.shipping) {
      selectedShippingAddress.value = address;
    } else if (addressType.value == AddressType.billing) {
      selectedBillingAddress.value = address;
    }
  }

  void defaultAddress(AddressDTO? address) {
    if (address == null || address.id == null) {
      print('address is null or id is null');
      return;
    }
    
    if (addressType.value == AddressType.shipping) {
      if (address.isDefaultShipping == 1) {
        print('default shipping address is already set');
        return;
      }
      print('set default shipping address');
      setDefaultAddress(address.id!);
    } else if (addressType.value == AddressType.billing) {
      if (address.isDefaultBilling == 1) {
        print('default billing address is already set');
        return;
      }
      print('set default billing address');
      setDefaultAddress(address.id!);
    }
  }

  
}

enum AddressType {
  both,
  shipping,
  billing,
}