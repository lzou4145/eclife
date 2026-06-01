import 'package:cached_network_image/cached_network_image.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/display_text.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/product_controller.dart';
import 'package:eclife/controller/social_service.dart';
import 'package:eclife/pages/checkout/checkout_page.dart';
import 'package:eclife/pages/product/model/FeaturedListResp.dart';
import 'package:eclife/pages/product/model/ProductDetailResp.dart';
import 'package:eclife/pages/product/product_detail_tabbar.dart';
import 'package:eclife/pages/product/product_list_item.dart';
import 'package:eclife/utils/decimal_util.dart';
import 'package:eclife/widget/image_viewer_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';

class ProductDetailPage extends StatefulWidget {
  final String skuCode;

  const ProductDetailPage({super.key, required this.skuCode});

  @override
  State<StatefulWidget> createState() {
    return _ProductDetailPageState();
  }
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  /// 原设计稿图片区高度 446、详情上移参考 330，保留相同重叠比例（用于 Transform）。
  static const double _refImageAreaH = 446;
  static const double _refDetailTop = 330;

  late ProductController _productController;
  late SocialService _socialService;
  late PageController _pageController;

  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _currentPage = 0;
    _productController = ProductController();
    _productController.getProductDetail(widget.skuCode);
    _productController.getRelatedProductList(widget.skuCode);
    _socialService = SocialService();
  }

  @override
  void dispose() {
    _productController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imageAreaSize = MediaQuery.sizeOf(context).width;
    final detailOverlap =
        imageAreaSize * (_refImageAreaH - _refDetailTop) / _refImageAreaH;

    return Scaffold(
      backgroundColor: AppColor.surface,
      body: Obx(
        () => Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              bottom: 84,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: imageAreaSize,
                      child: PageView(
                        controller: _pageController,
                        scrollDirection: Axis.horizontal,
                        onPageChanged: (index) {
                          print('当前页面：$index');
                          setState(() {
                            _currentPage = index;
                          });
                        },
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: () {
                          final paths = _productController
                              .productDetail
                              .value
                              .result
                              ?.images;
                          if (paths == null || paths.isEmpty) {
                            return [
                              Container(
                                height: imageAreaSize,
                                color: AppColor.placeholder,
                              ),
                            ];
                          }
                          final urls = List<String>.from(paths);
                          return [
                            for (final e in urls.asMap().entries)
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => ImageViewerPage.open(
                                  context: context,
                                  images: urls,
                                  initialIndex: e.key,
                                ),
                                child: CachedNetworkImage(
                                  imageUrl: e.value,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: imageAreaSize,
                                  placeholder: (context, url) => Container(
                                    height: imageAreaSize,
                                    color: AppColor.placeholder,
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Container(
                                        height: imageAreaSize,
                                        color: AppColor.placeholder,
                                      ),
                                ),
                              ),
                          ];
                        }(),
                      ),
                    ),
                    Transform.translate(
                      offset: Offset(0, -40),
                      child: _buildDetailView(),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(top: 0, left: 0, right: 0, child: ProductDetailTabbar(onShare: () { 
              _socialService.showShareBottomDialog(7, 
              _productController.productDetail.value.result?.id ?? '', 
              _productController.productDetail.value.result?.images?.firstOrNull ?? '', 
              _productController.productDetail.value.result?.enRemark ?? '', 
              ''); }
              )
            ),
            Positioned(bottom: 0, left: 0, right: 0, child: _buildBottomView()),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomView() {
    return Container(
      width: double.infinity,
      height: 84,
      padding: EdgeInsets.only(bottom: 34),

      decoration: BoxDecoration(
        color: AppColor.surface,
        boxShadow: [
          BoxShadow(
            color: AppColor.shadow,
            spreadRadius: 0,
            blurRadius: 10,
            offset: Offset(0, -4), // 负值表示向上
          ),
        ],
      ),
      child: Row(
        children: [
          Flexible(
            flex: 1,
            child: Center(
              child: GestureDetector(
                onTap: () => _productController.addToCart(),
                child: Text(
                  'Add to Cart',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                    color: AppColor.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          Flexible(
            flex: 1,
            child: Container(
              decoration: BoxDecoration(
                color: AppColor.textPrimary,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(35),
                  topRight: Radius.circular(0),
                  bottomLeft: Radius.circular(0),
                  bottomRight: Radius.circular(0),
                ),
              ),
              child: Center(
                child: GestureDetector(
                  onTap: () => Get.to(CheckoutPage(sdk: widget.skuCode)),
                  child: Text(
                    'Buy Now',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      color: AppColor.colorWhite,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailView() {
    var detail = _productController.productDetail.value.result;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(left: 16, right: 16, top: 30, bottom: 1),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
          bottomLeft: Radius.circular(0),
          bottomRight: Radius.circular(0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          H(0),
          Row(
            children: [
              Expanded(
                child: Text(
                  _productController.productDetail.value.result?.enRemark ?? '',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight(700),
                    color: AppColor.textPrimary,
                  ),
                ),
              ),
              W(8),
              // VImage(
              //   'ic_like_22_22',
              //   width: 22,
              //   height: 22,
              //   onTap: () => _productController.likeProduct(),
              // ),
            ],
          ),
          H(6),
          Text(
            _productBriefSubtitle(detail),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.normal,
              color: AppColor.textPrimary,
            ),
            softWrap: true,
          ),
          H(10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight(600),
                  color: AppColor.textPrimary,
                ),
              ),
              W(2),
              Text(
                '${detail?.price?.toInt() ?? 0}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight(600),
                  color: AppColor.textPrimary,
                ),
              ),
              W(2),
              Text(
                '.${DecimalUtil.getDecimalPart(detail?.price ?? 0)}',
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight(600),
                  color: AppColor.textPrimary,
                ),
              ),
            ],
          ),
          H(10),
          Text(
            detail?.description ?? '',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight(400),
              color: AppColor.textSecondary,
            ),
          ),
          H(10),
          D(color: AppColor.divider),
          // SizedBox(
          //   height: 49,
          //   child: GestureDetector(
          //     onTap: () => _productController.showColorSheet(),
          //     child: Row(
          //       children: [
          //         Text(
          //           'Select',
          //           style: TextStyle(
          //             fontSize: 14,
          //             fontWeight: FontWeight(500),
          //             color: AppColor.textPrimary,
          //           ),
          //         ),
          //         const SizedBox(width: 34),
          //         Expanded(
          //           child: Text(
          //             _productController.selectedColor.value.colorName ?? '',
          //             textAlign: TextAlign.right,
          //             maxLines: 1,
          //             overflow: TextOverflow.ellipsis,
          //             style: TextStyle(
          //               fontSize: 14,
          //               fontWeight: FontWeight.normal,
          //               color: AppColor.textSecondary,
          //             ),
          //           ),
          //         ),
          //         const SizedBox(width: 7),
          //         VImage('ic_right_arrow_gray_16_16', width: 16, height: 16),
          //       ],
          //     ),
          //   ),
          // ),
          // D(color: AppColor.divider),
          SizedBox(
            height: 49,
            child: GestureDetector(
              onTap: () => _productController.showParametersSheet(),
              child: Row(
                children: [
                  Text(
                    'Parameters',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight(500),
                      color: AppColor.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 34),
                  Expanded(
                    child: Text(
                      _parametersSummary(detail),
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                        color: AppColor.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  VImage('ic_right_arrow_gray_16_16', width: 16, height: 16),
                ],
              ),
            ),
          ),
          D(color: AppColor.divider),
          SizedBox(
            height: 49,
            child: GestureDetector(
              onTap: () => _productController.showEvaluationSheet(),
              child: Row(
                children: [
                  Text(
                    'Evaluation',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight(500),
                      color: AppColor.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 34),
                  Expanded(
                    child: Text(
                      'View All',
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                        color: AppColor.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  VImage('ic_right_arrow_gray_16_16', width: 16, height: 16),
                ],
              ),
            ),
          ),
          D(color: AppColor.divider),
          SizedBox(
            height: 45,
            child: GestureDetector(
              onTap: () => (),
              child: Row(
                children: [
                  Text(
                    'Related Products',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight(500),
                      color: AppColor.textPrimary,
                    ),
                  ),
                  Spacer(),
                  // VImage('ic_right_arrow_gray_16_16', width: 16, height: 16),
                ],
              ),
            ),
          ),
          Obx(
            () => MasonryGridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              padding: EdgeInsets.all(0),
              shrinkWrap: true, // 关键：让 GridView 高度根据内容自适应
              physics: NeverScrollableScrollPhysics(), // 禁用 GridView 自身的滚动
              itemCount: _productController.relatedProductList.length,
              itemBuilder: (context, index) {
                return ProductListItem(
                  model: _productController.relatedProductList[index],
                ); //todo 有问题，需要修改
              },
            ),
          ),
        ],
      ),
    );
  }

  String _productBriefSubtitle(ProductDetailData? detail) {
    return joinNonEmpty([
      detail?.firstCategoryName,
      detail?.colorName,
      detail?.size,
    ]);
  }

  String _parametersSummary(ProductDetailData? detail) {
    final parts = <String>[];
    void add(String? value) {
      final text = value?.trim();
      if (text != null && text.isNotEmpty) {
        parts.add(text);
      }
    }

    add(detail?.colorName);
    add(detail?.material);
    add(detail?.dimensions);
    final weightText = detail?.weight?.toString().trim();
    if (weightText != null && weightText.isNotEmpty) {
      parts.add(weightText);
    }
    add(detail?.assembly);
    add(detail?.packaging);
    return parts.join(', ');
  }
}
