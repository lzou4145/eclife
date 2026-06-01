import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/address_controller.dart';
import 'package:eclife/pages/address/address_edit_page.dart';
import 'package:eclife/pages/address/model/address_model.dart';
import 'package:eclife/widget/CustomCheckbox.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddressListItem extends StatelessWidget {
  final AddressController controller = Get.find<AddressController>();
  final AddressDTO? address;
  final bool isSelected;

  AddressListItem({super.key, this.address, this.isSelected = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        controller.selectAddress(address);
        Get.back();
      },
      child: Container(
        // height: 134,
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColor.primary : Color(0x0F000000),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${address?.city ?? ''}, ${address?.state ?? ''} ${address?.postcode ?? ''}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColor.color333333,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            H(6),
            Text(
              address?.phone ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColor.color333333,
              ),
            ),
            H(6),
            Text(
              '${address?.recipientName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColor.color333333,
              ),
            ),
            H(10),
            D(),
            H(8),
            Row(
              children: [
                CustomCheckbox(
                  value: isDefault(),
                  onChanged: (value) {
                    controller.defaultAddress(address);
                  },
                  uncheckedImage: 'checkbox_unchecked',
                  checkedImage: 'checkbox_checked',
                  width: 13,
                  height: 13,
                ),
                W(4),
                Text(
                  'Make Default',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColor.textSecondary,
                  ),
                ),
                Spacer(),
                GestureDetector(
                  onTap: () {
                    Get.to(() => AddressEditPage(address: address));
                  },
                  child: Text(
                    'Edit',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ),
                W(12),
                GestureDetector(
                  onTap: () {
                    controller.deleteAddress(address?.id ?? '');
                  },
                  child: Text(
                    'Delete',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  bool isDefault() {
    if (address == null) return false;
    if (controller.addressType.value == AddressType.shipping) {
      return address?.isDefaultShipping == 1;
    } else if (controller.addressType.value == AddressType.billing) {
      return address?.isDefaultBilling == 1;
    }
    return false;
  }
}
