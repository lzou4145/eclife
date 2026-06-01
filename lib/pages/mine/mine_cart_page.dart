import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/widget/app_network_image.dart';

class MineCartPage extends StatefulWidget {
  const MineCartPage({super.key});

  @override
  State<MineCartPage> createState() => _MineCartPageState();
}

class _MineCartPageState extends State<MineCartPage> {
  List<CartItem> _items = const [];
  CartSummary _summary = CartSummary(
    totalQuantity: 0,
    checkedQuantity: 0,
    checkedTotalAmount: 0,
    checkedTotalLinedAmount: 0,
    checkedTotalDiscount: 0,
    checkedShipping: 0,
    allChecked: false,
  );
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPage();
  }

  Future<void> _loadPage() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait<dynamic>([
        MineApiService.instance.fetchCartPage(showLoading: false),
        MineApiService.instance.fetchCartSummary(showLoading: false),
      ]);
      if (!mounted) return;
      final page = results[0] as CartPageData;
      final summary = results[1] as CartSummary;
      setState(() {
        _items = page.items;
        _summary = summary;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _toggleAll(bool checked) async {
    await MineApiService.instance.updateCartAllChecked(checked, showLoading: false);
    await _loadPage();
  }

  Future<void> _toggleItem(CartItem item, bool checked) async {
    await MineApiService.instance.updateCartItemChecked(
      id: item.id,
      checked: checked,
      showLoading: false,
    );
    await _loadPage();
  }

  Future<void> _updateQuantity(CartItem item, int next) async {
    if (next < 1) return;
    await MineApiService.instance.updateCartItemQuantity(
      id: item.id,
      quantity: next,
      showLoading: false,
    );
    await _loadPage();
  }

  Future<void> _deleteItem(CartItem item) async {
    await MineApiService.instance.deleteCartItem(item.id, showLoading: false);
    await _loadPage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColor.surface,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: Get.back,
          icon: const AppBackIcon(),
        ),
        title: Text(
          'Cart',
          style: MinePageStyles.pageTitle(MinePageStyles.scaleOf(context)),
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(strokeWidth: 2))
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(_error!),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Row(
                    children: [
                      _CartCheckbox(
                        checked: _summary.allChecked,
                        onTap: () => _toggleAll(!_summary.allChecked),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Select All (${_items.length} items)',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColor.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(top: 14),
                    children: [
                      for (final item in _items)
                        Dismissible(
                          key: ValueKey(item.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: const Color(0xFFFF2D2D),
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.delete_outline, color: Colors.white),
                                SizedBox(height: 4),
                                Text(
                                  'Delete',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          confirmDismiss: (_) async {
                            await _deleteItem(item);
                            return true;
                          },
                          child: _CartItemTile(
                            item: item,
                            onCheckedTap: () =>
                                _toggleItem(item, !item.isChecked),
                            onDecrease: () =>
                                _updateQuantity(item, item.quantity - 1),
                            onIncrease: () =>
                                _updateQuantity(item, item.quantity + 1),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: _CartSummaryCard(summary: _summary),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 121,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 23),
                  decoration: BoxDecoration(
                    color: AppColor.surface,
                    boxShadow: [
                      BoxShadow(
                        color: AppColor.shadow,
                        blurRadius: 12,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            'Total',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColor.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            formatCurrency(_summary.checkedTotalAmount),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColor.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _summary.checkedQuantity > 0
                              ? const Color(0xFFE45B3A)
                              : AppColor.textMuted,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _summary.checkedQuantity > 0
                              ? 'Checkout (${_summary.checkedQuantity})'
                              : 'Select Items to Checkout',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({
    required this.item,
    required this.onCheckedTap,
    required this.onDecrease,
    required this.onIncrease,
  });

  final CartItem item;
  final VoidCallback onCheckedTap;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 113,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: AppColor.surface,
        border: Border(bottom: BorderSide(color: AppColor.divider)),
      ),
      child: Row(
        children: [
          _CartCheckbox(checked: item.isChecked, onTap: onCheckedTap),
          const SizedBox(width: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: item.imageUrl.isNotEmpty
                ? AppNetworkImage(
                    imageUrl: item.imageUrl,
                    width: 68,
                    height: 68,
                    fit: BoxFit.cover,
                    borderRadius: 8,
                    errorWidget: Container(
                      width: 68,
                      height: 68,
                      color: AppColor.placeholder,
                    ),
                  )
                : Container(width: 68, height: 68, color: AppColor.placeholder),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Color: ${item.color}',
                  style: TextStyle(fontSize: 12, color: AppColor.textSecondary),
                ),
                const Spacer(),
                Row(
                  children: [
                    Text(
                      formatCurrency(item.price),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (item.linedPrice > 0)
                      Text(
                        formatCurrency(item.linedPrice),
                        style: TextStyle(
                          fontSize: 12,
                          decoration: TextDecoration.lineThrough,
                          color: AppColor.textMuted,
                        ),
                      ),
                    const Spacer(),
                    _CartQuantityButton(icon: Icons.remove, onTap: onDecrease),
                    SizedBox(
                      width: 28,
                      child: Center(
                        child: Text(
                          '${item.quantity}',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColor.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    _CartQuantityButton(icon: Icons.add, onTap: onIncrease),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CartSummaryCard extends StatelessWidget {
  const _CartSummaryCard({required this.summary});

  final CartSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 153,
      padding: const EdgeInsets.fromLTRB(25, 16, 25, 16),
      decoration: BoxDecoration(
        color: AppColor.surface,
        border: Border.all(color: AppColor.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _row('Subtotal', formatCurrency(summary.checkedTotalLinedAmount)),
          const SizedBox(height: 8),
          _row('Discount', formatCurrency(summary.checkedTotalDiscount)),
          const SizedBox(height: 8),
          _row('Shipping', formatCurrency(summary.checkedShipping)),
          const SizedBox(height: 12),
          Divider(height: 1, color: AppColor.divider),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Choose coupon',
              style: TextStyle(fontSize: 16, color: AppColor.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14, color: AppColor.textSecondary),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(fontSize: 14, color: AppColor.textSecondary),
        ),
      ],
    );
  }
}

class _CartCheckbox extends StatelessWidget {
  const _CartCheckbox({required this.checked, required this.onTap});

  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: checked ? const Color(0xFFE45B3A) : AppColor.surface,
          border: Border.all(
            color: checked ? const Color(0xFFE45B3A) : AppColor.border,
          ),
        ),
        alignment: Alignment.center,
        child: checked
            ? Icon(Icons.check, size: 14, color: Colors.white)
            : null,
      ),
    );
  }
}

class _CartQuantityButton extends StatelessWidget {
  const _CartQuantityButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColor.surfaceMuted,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 16, color: AppColor.textSecondary),
      ),
    );
  }
}
