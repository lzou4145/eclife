import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/VLDImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/widget/SimpleTextField.dart';
import 'package:eclife/widget/app_back_icon.dart';
import 'package:flutter/material.dart';

class SearchAppBar extends StatelessWidget {
  final TextEditingController editingController;
  final Function(String)? onSearchChanged;
  final Function(String)? onSearchPressed;

  const SearchAppBar({
    super.key,
    required this.editingController,
    this.onSearchChanged,
    this.onSearchPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColor.surface,
      height: 90,
      child: Padding(
        padding: EdgeInsets.only(left: 12, right: 15, top: 60),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const AppBackIcon(),
                
            ),
            Expanded(
              child: Container(
                height: 30,
                decoration: BoxDecoration(
                  color: AppColor.surfaceSoft,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: SimpleTextField(
                    editingController: editingController,
                    onChanged: (value) => onSearchChanged?.call(value),
                    onSubmitted: (p0) => onSearchPressed?.call(p0),
                    textInputAction: TextInputAction.search,
                    radius: 15,
                    hint: 'Search',
                  ),
                ),
              ),
            ),
            W(12),
            SmartButton(
              text: 'Search',
              onPressed: () => onSearchPressed?.call(editingController.text),
              fontSize: 14,
              textColor: AppColor.textPrimary,
              fontWeight: FontWeight.w500,
              backgroundColor: Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}
