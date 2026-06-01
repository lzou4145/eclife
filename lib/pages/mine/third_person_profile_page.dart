import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class ThirdPersonProfilePage extends StatefulWidget {
  const ThirdPersonProfilePage({super.key});

  @override
  State<ThirdPersonProfilePage> createState() => _ThirdPersonProfilePageState();
}

class _ThirdPersonProfilePageState extends State<ThirdPersonProfilePage> {
  int _selectedTab = 0;

  final List<double> _leftColumnHeights = const [193, 223];
  final List<double> _rightColumnHeights = const [218, 218];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 92,
              child: Stack(
                children: [
                  Positioned(
                    left: 12,
                    top: 50,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: Get.back,
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: const AppBackIcon(),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 14,
                    top: 50,
                    child: IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () {},
                      icon: Icon(
                        Icons.reply_outlined,
                        size: 23,
                        color: AppColor.textPrimary,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColor.divider,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/images/third_profile_avatar.png',
                        width: 68,
                        height: 68,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'HueHunter',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        color: AppColor.textPrimary,
                        letterSpacing: -0.33,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Layering rugs without breaking your neck',
                      style: TextStyle(
                        fontSize: 13,
                        height: 16 / 13,
                        fontWeight: FontWeight.w400,
                        color: AppColor.textSecondary,
                        letterSpacing: -0.33,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          'Seattle, WA',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColor.textPrimary,
                            letterSpacing: -0.33,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.surfaceMuted,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          alignment: Alignment.center,
                          child: SvgPicture.asset(
                            'assets/images/figma_sync/mine_male.svg',
                            width: 9,
                            height: 9,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        _StatBlock(value: '120', label: 'Followers'),
                        SizedBox(width: 26),
                        SizedBox(
                          height: 41,
                          child: VerticalDivider(
                            width: 1,
                            thickness: 1,
                            color: AppColor.divider,
                          ),
                        ),
                        SizedBox(width: 26),
                        _StatBlock(value: '6', label: 'Following'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _ProfileTabs(
                selectedIndex: _selectedTab,
                onSelected: (index) {
                  setState(() {
                    _selectedTab = index;
                  });
                },
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final itemWidth = (constraints.maxWidth - 5) / 2;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: itemWidth,
                          child: Column(
                            children: _leftColumnHeights
                                .map(
                                  (height) => Padding(
                                    padding: const EdgeInsets.only(bottom: 5),
                                    child: _PlaceholderTile(
                                      height: height,
                                      width: itemWidth,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        const SizedBox(width: 5),
                        SizedBox(
                          width: itemWidth,
                          child: Column(
                            children: _rightColumnHeights
                                .map(
                                  (height) => Padding(
                                    padding: const EdgeInsets.only(bottom: 5),
                                    child: _PlaceholderTile(
                                      height: height,
                                      width: itemWidth,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColor.textPrimary,
            letterSpacing: -0.33,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(fontSize: 14, color: AppColor.textSecondary),
        ),
      ],
    );
  }
}

class _ProfileTabs extends StatelessWidget {
  const _ProfileTabs({required this.selectedIndex, required this.onSelected});

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    const labels = ['Ideas', 'Posts', 'Saves'];
    return SizedBox(
      height: 26,
      child: Stack(
        children: [
          const Positioned(
            left: 5,
            right: 5,
            bottom: 0,
            child: Divider(height: 1, color: Color(0xFFE3E5E8)),
          ),
          Positioned.fill(
            child: Row(
              children: List.generate(labels.length, (index) {
                final selected = index == selectedIndex;
                return GestureDetector(
                  onTap: () => onSelected(index),
                  child: Container(
                    width: index == 0 ? 58 : 59,
                    alignment: Alignment.topCenter,
                    margin: EdgeInsets.only(left: index == 0 ? 18 : 0),
                    child: Column(
                      children: [
                        Text(
                          labels[index],
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColor.textPrimary,
                            letterSpacing: -0.33,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 26,
                          height: 2,
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFFE45B3A)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderTile extends StatelessWidget {
  const _PlaceholderTile({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColor.placeholder,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
