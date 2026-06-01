import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/address_controller.dart';
import 'package:eclife/pages/address/AddressListItem.dart';
import 'package:eclife/pages/address/address_edit_page.dart';
import 'package:eclife/pages/address/model/address_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:eclife/common/app_color.dart';

class AddressListBottomSheet extends StatelessWidget {
  final AddressController controller = Get.find<AddressController>();
  final Function(AddressDTO)? onAddressSelected;

  AddressListBottomSheet({super.key, this.onAddressSelected}) {
    controller.getAddressList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 570,
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          H(16),
          Row(
            children: [
              W(16),
              Text(
                'Address List',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Spacer(),
              VImage(
                'close_gray_34_34',
                width: 34,
                height: 34,
                onTap: () {
                  Get.back();
                },
              ),
              W(10),
            ],
          ),
          H(16),
          D(),
          Expanded(
            child: Obx(
              () => ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                itemBuilder: (context, index) {
                  return AddressListItem(
                    address: controller.addressList[index],
                    isSelected:
                        controller.getSelectedAddress()?.id ==
                        controller.addressList[index].id,
                  );
                },
                separatorBuilder: (context, index) {
                  return H(12);
                },
                itemCount: controller.addressList.length,
              ),
            ),
          ),
          _buildBottom(),
        ],
      ),
    );
  }

  Widget _buildBottom() {
    return Container(
      height: 88,
      padding: EdgeInsets.only(left: 12, right: 12, top: 6, bottom: 40),
      decoration: BoxDecoration(
        color: AppColor.surface,
        boxShadow: [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 6,
            offset: Offset(0, -4),
            spreadRadius: -1,
          ),
        ],
      ),
      child: SmartButton(
        text: '+ Add New Address',
        radius: 21,
        onPressed: () {
          // Get.to(AddressEditPage());
          Get.to(() => AddressEditPage());
        },
        // width: double.infinity, height: 42,
        fontSize: 16,
        textColor: Colors.white,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
