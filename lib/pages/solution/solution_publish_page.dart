import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:eclife/pages/forum/forum_widgets.dart';
import 'package:eclife/pages/solution/solution_publish_service.dart';
import 'package:eclife/widget/edge_swipe_back_wrapper.dart';
import 'package:eclife/utils/bottom_sheet_util.dart';
import 'package:eclife/utils/media_upload_limits.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';

class SolutionPublishPage extends StatefulWidget {
  const SolutionPublishPage({
    super.key,
    this.draftId,
    this.solutionId,
    this.autoPickImages = false,
  });

  final String? draftId;
  final String? solutionId;
  final bool autoPickImages;

  @override
  State<SolutionPublishPage> createState() => _SolutionPublishPageState();
}

class _SolutionPublishPageState extends State<SolutionPublishPage> {
  static const Color _primaryColor = Color(0xFFE45B3A);
  static const Color _primaryDisabledColor = Color(0xFFF3A08D);
  static Color get _borderColor => AppColor.divider;
  static Color get _hintColor => AppColor.textMuted;
  static Color get _textColor => AppColor.textPrimary;
  static Color get _selectedChipBackground =>
      AppColor.isDark() ? Colors.white : AppColor.textPrimary;
  static Color get _selectedChipText =>
      AppColor.isDark() ? const Color(0xFF333333) : Colors.white;
  static Color get _unselectedChipBackground =>
      AppColor.isDark() ? AppColor.specInputFill : const Color(0xFFFAFAFA);
  static const Color _addImageTileBackground = Color(0xFFEEEEEE);

  final SolutionPublishService _service = SolutionPublishService.instance;
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final FocusNode _descriptionFocusNode = FocusNode();

  bool _loadingInitial = true;
  bool _savingDraft = false;
  bool _publishing = false;
  bool _showDeleteZone = false;
  String? _draftId;
  String? _solutionId;

  List<SolutionTagOption> _roomOptions = const [];
  List<SolutionTagOption> _styleOptions = const [];
  List<SolutionSourceOption> _sourceOptions = const [];
  final List<String> _visibleRoomIds = <String>[];
  final List<_IdeaImageAsset> _images = <_IdeaImageAsset>[];

  String? _selectedRoomId;
  String? _selectedStyleId;
  int? _selectedSourceType;
  int _selectedCoverIndex = 0;

  @override
  void initState() {
    super.initState();
    _draftId = widget.draftId;
    _solutionId = widget.solutionId;
    unawaited(_loadInitialData());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _descriptionFocusNode.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    if (_images.isEmpty) return false;
    if (_selectedStyleId == null || _selectedStyleId!.trim().isEmpty) {
      return false;
    }
    if (_selectedSourceType == null) return false;
    return _images.any((item) => item.roomTypeId?.trim().isNotEmpty == true);
  }

  bool get _hasUnsavedChanges {
    return _titleController.text.trim().isNotEmpty ||
        _descriptionController.text.trim().isNotEmpty ||
        _images.isNotEmpty ||
        (_selectedStyleId ?? '').trim().isNotEmpty ||
        _selectedSourceType != null;
  }

  int get _remainingTitleCount =>
      math.max(0, 35 - _titleController.text.length.clamp(0, 35));

  int get _descriptionCount => _descriptionController.text.length.clamp(0, 500);

  String get _requestTitle {
    final explicit = _titleController.text.trim();
    if (explicit.isNotEmpty) return explicit;
    final derived = _descriptionController.text
        .trim()
        .replaceAll('\n', ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
    if (derived.isEmpty) return '';
    return derived.length > 35 ? derived.substring(0, 35) : derived;
  }

  String get _selectedStyleLabel =>
      _firstWhereOrNull(
        _styleOptions,
        (item) => item.id == _selectedStyleId,
      )?.label ??
      '';

  String get _selectedSourceLabel =>
      _firstWhereOrNull(
        _sourceOptions,
        (item) => item.value == _selectedSourceType,
      )?.label ??
      '';

  bool get _isEditingPublishedSolution =>
      (_solutionId ?? '').trim().isNotEmpty && (_draftId ?? '').trim().isEmpty;

  Future<void> _loadInitialData() async {
    try {
      final rooms = await _safeFetch(_service.fetchRoomOptions()) ?? const [];
      final styles = await _safeFetch(_service.fetchStyleOptions()) ?? const [];
      final sources =
          await _safeFetch(_service.fetchSourceOptions()) ?? const [];
      final draft = (_draftId ?? '').trim().isNotEmpty
          ? await _safeFetch(_service.fetchDraftDetail(_draftId!.trim()))
          : null;
      final publishedDetail =
          draft == null && (_solutionId ?? '').trim().isNotEmpty
          ? await _safeFetch(
              _service.fetchPublishedDetail(_solutionId!.trim()),
            )
          : null;
      if (!mounted) return;

      _roomOptions = rooms;
      _styleOptions = styles;
      _sourceOptions = sources;
      _visibleRoomIds
        ..clear()
        ..addAll(rooms.take(4).map((item) => item.id));
      _selectedRoomId = _visibleRoomIds.isNotEmpty
          ? _visibleRoomIds.first
          : null;

      if (draft != null) {
        _applyDraft(draft);
      } else if (publishedDetail != null) {
        _applyPublishedDetail(publishedDetail, rooms);
      } else {
        _ensureVisibleRoomIds();
      }

      setState(() {
        _loadingInitial = false;
      });

      if (widget.autoPickImages && draft == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          await _pickImages(closeIfCancelled: true);
        });
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingInitial = false;
      });
      Get.snackbar(
        'Error',
        error.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<T?> _safeFetch<T>(Future<T> future) async {
    try {
      return await future;
    } catch (_) {
      return null;
    }
  }

  void _applyDraft(SolutionDraftDetail draft) {
    _titleController.text = draft.title;
    _descriptionController.text = draft.description;
    _selectedStyleId = draft.styleTypeId.trim().isEmpty
        ? null
        : draft.styleTypeId;
    _selectedSourceType = draft.sourceType;
    _images
      ..clear()
      ..addAll(
        draft.items.expand((room) {
          return room.images.map(
            (image) {
              final ratio = draft.cover != null &&
                      image.imgUrl.trim() == draft.cover!.coverUrl.trim()
                  ? _normalizeRatioPair(
                      draft.cover!.coverRatioWidth,
                      draft.cover!.coverRatioHeight,
                    )
                  : _normalizeRatioPair(
                      image.imgRatioWidth,
                      image.imgRatioHeight,
                    );
              return _IdeaImageAsset(
                id: '${room.roomTypeId}_${image.imgUrl}',
                url: image.imgUrl,
                localPath: '',
                ratioWidth: ratio.$1,
                ratioHeight: ratio.$2,
                roomTypeId: room.roomTypeId,
              );
            },
          );
        }),
      );
    for (final room in draft.items) {
      if (room.roomTypeId.trim().isNotEmpty &&
          !_visibleRoomIds.contains(room.roomTypeId)) {
        _visibleRoomIds.add(room.roomTypeId);
      }
    }
    _ensureVisibleRoomIds();
    if (draft.cover != null) {
      final coverIndex = _images.indexWhere(
        (item) => item.url == draft.cover!.coverUrl,
      );
      _selectedCoverIndex = coverIndex >= 0 ? coverIndex : 0;
    } else {
      _selectedCoverIndex = 0;
    }
  }

  void _applyPublishedDetail(
    Map<String, dynamic> detail,
    List<SolutionTagOption> rooms,
  ) {
    _titleController.text = _firstNonEmptyString([
      detail['name'],
      detail['title'],
    ]);
    _descriptionController.text = _firstNonEmptyString([
      detail['description'],
    ]);
    final sourceType = _asIntOrNull(detail['type'] ?? detail['sourceType']);
    if (sourceType != null && sourceType >= 1 && sourceType <= 3) {
      _selectedSourceType = sourceType;
    }
    final styleTypeId = _firstNonEmptyString([
      detail['styleTypeId'],
    ]);
    if (styleTypeId.isNotEmpty) {
      _selectedStyleId = styleTypeId;
    }

    _images.clear();
    final itemList = detail['itemList'];
    if (itemList is List) {
      for (final item in itemList) {
        if (item is! Map) continue;
        final roomTypeName = _firstNonEmptyString([
          item['roomType'],
          item['roomTypeName'],
        ]);
        final roomTypeId = _resolveRoomTypeId(roomTypeName, rooms);
        final images = item['itemImgList'];
        if (images is! List) continue;
        for (final image in images) {
          if (image is! Map) continue;
          final url = _firstNonEmptyString([image['imgUrl'], image['url']]);
          if (url.isEmpty) continue;
          final ratio = _normalizeRatioPair(
            _firstNonEmptyString([image['imgRatioWidth']]),
            _firstNonEmptyString([image['imgRatioHeight']]),
          );
          _images.add(
            _IdeaImageAsset(
              id: url,
              url: url,
              localPath: '',
              ratioWidth: ratio.$1,
              ratioHeight: ratio.$2,
              roomTypeId: roomTypeId,
            ),
          );
          if (roomTypeId != null && !_visibleRoomIds.contains(roomTypeId)) {
            _visibleRoomIds.add(roomTypeId);
          }
        }
      }
    }
    _ensureVisibleRoomIds();
    _selectedCoverIndex = 0;
  }

  String? _resolveRoomTypeId(
    String roomTypeName,
    List<SolutionTagOption> rooms,
  ) {
    if (roomTypeName.trim().isEmpty) return null;
    final normalized = roomTypeName.trim().toLowerCase();
    for (final room in rooms) {
      final candidates = [
        room.label.trim().toLowerCase(),
        room.code.trim().toLowerCase(),
        room.id.trim().toLowerCase(),
      ];
      if (candidates.contains(normalized)) {
        return room.id;
      }
    }
    return null;
  }

  String _firstNonEmptyString(
    List<dynamic> values, {
    String fallback = '',
  }) {
    for (final value in values) {
      final text = value?.toString().trim() ?? '';
      if (text.isNotEmpty) return text;
    }
    return fallback;
  }

  int? _asIntOrNull(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  void _ensureVisibleRoomIds() {
    if (_visibleRoomIds.isEmpty && _roomOptions.isNotEmpty) {
      _visibleRoomIds.addAll(_roomOptions.take(4).map((item) => item.id));
    }
    if (_selectedRoomId == null || !_visibleRoomIds.contains(_selectedRoomId)) {
      _selectedRoomId = _visibleRoomIds.isNotEmpty
          ? _visibleRoomIds.first
          : null;
    }
  }

  Future<void> _pickImages({bool closeIfCancelled = false}) async {
    if (_images.length >= 10) {
      _showSnack('You can upload up to 10 images.');
      return;
    }
    final picked = await _picker.pickMultiImage(imageQuality: 92);
    if (picked.isEmpty) {
      if (closeIfCancelled && mounted && _images.isEmpty) {
        Get.back();
      }
      return;
    }
    final remainCount = 10 - _images.length;
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final validFiles = <XFile>[];
    var rejected = 0;
    for (final file in picked.take(remainCount)) {
      final error = await MediaUploadLimits.validateImagePath(file.path);
      if (error == null) {
        validFiles.add(file);
      } else {
        rejected++;
      }
    }
    if (rejected > 0) {
      _showSnack(
        rejected == 1
            ? '1 image exceeded 10 MB and was skipped.'
            : '$rejected images exceeded 10 MB and were skipped.',
      );
    }
    if (validFiles.isEmpty) {
      return;
    }
    messenger.showSnackBar(
      const SnackBar(content: Text('Uploading images...')),
    );
    try {
      final uploaded = <_IdeaImageAsset>[];
      for (final file in validFiles) {
        final ratio = await _readImageRatio(file.path);
        final url = await _service.uploadSolutionImage(file.path);
        uploaded.add(
          _IdeaImageAsset(
            id: url,
            url: url,
            localPath: file.path,
            ratioWidth: ratio.$1,
            ratioHeight: ratio.$2,
            roomTypeId: null,
          ),
        );
      }
      if (!mounted) return;
      setState(() {
        final previousLength = _images.length;
        _images.addAll(uploaded);
        if (previousLength == 0) {
          _selectedCoverIndex = 0;
        }
      });
      messenger.hideCurrentSnackBar();
    } catch (error) {
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      _showSnack(error.toString());
    }
  }

  Future<(String, String)> _readImageRatio(String filePath) async {
    final bytes = await File(filePath).readAsBytes();
    final completer = Completer<(int, int)>();
    ui.decodeImageFromList(bytes, (ui.Image image) {
      final width = image.width <= 0 ? 1 : image.width;
      final height = image.height <= 0 ? 1 : image.height;
      final divisor = _greatestCommonDivisor(width, height);
      completer.complete((width ~/ divisor, height ~/ divisor));
    });
    final size = await completer.future;
    return ('${size.$1}', '${size.$2}');
  }

  int _greatestCommonDivisor(int a, int b) {
    var left = a.abs();
    var right = b.abs();
    while (right != 0) {
      final next = left % right;
      left = right;
      right = next;
    }
    return left == 0 ? 1 : left;
  }

  /// 发布接口要求比例为互质整数（如 4:5），草稿详情可能返回像素尺寸或空值。
  (String, String) _normalizeRatioPair(String width, String height) {
    const fallback = ('4', '5');
    final trimmedWidth = width.trim();
    final trimmedHeight = height.trim();
    if (trimmedWidth.contains(':')) {
      final parts = trimmedWidth.split(':');
      if (parts.length == 2) {
        return _normalizeRatioPair(parts[0], parts[1]);
      }
    }
    final parsedWidth = double.tryParse(trimmedWidth);
    final parsedHeight = double.tryParse(trimmedHeight);
    if (parsedWidth == null ||
        parsedHeight == null ||
        parsedWidth <= 0 ||
        parsedHeight <= 0) {
      return fallback;
    }
    var normalizedWidth = parsedWidth.round();
    var normalizedHeight = parsedHeight.round();
    if (normalizedWidth <= 0) normalizedWidth = 1;
    if (normalizedHeight <= 0) normalizedHeight = 1;
    final divisor = _greatestCommonDivisor(normalizedWidth, normalizedHeight);
    return (
      '${normalizedWidth ~/ divisor}',
      '${normalizedHeight ~/ divisor}',
    );
  }

  bool _isImageAssigned(_IdeaImageAsset image) =>
      (image.roomTypeId ?? '').trim().isNotEmpty;

  void _releaseImageFromRoom(_IdeaImageAsset image) {
    setState(() {
      image.roomTypeId = null;
    });
  }

  void _assignImageToCurrentRoom(_IdeaImageAsset image) {
    if (_selectedRoomId == null || _isImageAssigned(image)) return;
    setState(() {
      image.roomTypeId = _selectedRoomId;
    });
  }

  void _onTopGridImageTap(_IdeaImageAsset image) {
    if (_isImageAssigned(image)) return;
    _assignImageToCurrentRoom(image);
  }

  void _removeImageAt(int index) {
    if (index < 0 || index >= _images.length) return;
    setState(() {
      _images.removeAt(index);
      if (_images.isEmpty) {
        _selectedCoverIndex = 0;
      } else if (_selectedCoverIndex >= _images.length) {
        _selectedCoverIndex = _images.length - 1;
      }
      _showDeleteZone = false;
    });
  }

  List<_IdeaImageAsset> _assignedImagesForSelectedRoom() {
    final roomId = _selectedRoomId;
    if (roomId == null) return const [];
    return _images
        .where((item) => item.roomTypeId == roomId)
        .toList(growable: false);
  }

  Future<void> _chooseMoreRoom() async {
    final selected = await _showOptionSheet<SolutionTagOption>(
      title: 'Select Room',
      options: _roomOptions
          .where((item) => !_visibleRoomIds.contains(item.id))
          .toList(),
      labelBuilder: (item) => item.label,
    );
    if (selected == null) return;
    setState(() {
      _visibleRoomIds.add(selected.id);
      _selectedRoomId = selected.id;
    });
  }

  void _removeVisibleRoom(String roomId) {
    if (!_canRemoveRoom(roomId)) return;
    setState(() {
      _visibleRoomIds.remove(roomId);
      for (final image in _images) {
        if (image.roomTypeId == roomId) {
          image.roomTypeId = null;
        }
      }
      _ensureVisibleRoomIds();
    });
  }

  bool _canRemoveRoom(String roomId) {
    if (_visibleRoomIds.length <= 1) return false;
    return _visibleRoomIds.contains(roomId);
  }

  Future<void> _selectStyle() async {
    _dismissKeyboard();
    final selected = await _showOptionSheet<SolutionTagOption>(
      title: 'Select Style',
      options: _styleOptions,
      currentValue: _selectedStyleId,
      labelBuilder: (item) => item.label,
      valueBuilder: (item) => item.id,
    );
    if (selected == null) return;
    _dismissKeyboard();
    setState(() {
      _selectedStyleId = selected.id;
    });
  }

  Future<void> _selectSourceType() async {
    _dismissKeyboard();
    final selected = await _showOptionSheet<SolutionSourceOption>(
      title: 'Source Type',
      options: _sourceOptions,
      currentValue: _selectedSourceType,
      labelBuilder: (item) => item.label,
      valueBuilder: (item) => item.value,
    );
    if (selected == null) return;
    _dismissKeyboard();
    setState(() {
      _selectedSourceType = selected.value;
    });
  }

  Future<T?> _showOptionSheet<T>({
    required String title,
    required List<T> options,
    required String Function(T item) labelBuilder,
    Object? currentValue,
    Object? Function(T item)? valueBuilder,
  }) async {
    if (options.isEmpty) {
      _showSnack('No options available right now.');
      return null;
    }
    _dismissKeyboard();
    return AppBottomSheet.show<T>(
      context: context,
      backgroundColor: AppColor.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColor.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _textColor,
                ),
              ),
              const SizedBox(height: 10),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: options.length,
                  separatorBuilder: (context, index) =>
                      Divider(height: 1, color: AppColor.divider),
                  itemBuilder: (context, index) {
                    final option = options[index];
                    final current = valueBuilder?.call(option) ?? option;
                    final isSelected =
                        currentValue != null && current == currentValue;
                    return ListTile(
                      title: Text(
                        labelBuilder(option),
                        style: TextStyle(fontSize: 14, color: _textColor),
                      ),
                      trailing: isSelected
                          ? Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: _primaryColor,
                            )
                          : null,
                      onTap: () => Navigator.of(sheetContext).pop(option),
                    );
                  },
                ),
              ),
            ],
          );
      },
    );
  }

  Future<void> _selectCoverImage() async {
    if (_images.isEmpty) return;
    var selectedIndex = _selectedCoverIndex.clamp(0, _images.length - 1);
    final result = await AppBottomSheet.show<int>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: AppColor.overlay,
      padBottomSafeArea: false,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AppBottomSheet.fixedHeight(
              context: context,
              height: 414,
              decoration: BoxDecoration(
                color: AppColor.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                  children: [
                    Container(
                      height: 60,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColor.divider),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Select Thumbnail',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: _textColor,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(sheetContext).pop(),
                            behavior: HitTestBehavior.opaque,
                            child: SizedBox(
                              width: 34,
                              height: 34,
                              child: Center(
                                child: SvgPicture.asset(
                                  'assets/images/forum/forum_publish_cover_close.svg',
                                  width: 18,
                                  height: 18,
                                  colorFilter: ColorFilter.mode(
                                    AppColor.textPrimary,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Select image',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              height: 246,
                              decoration: BoxDecoration(
                                color: AppColor.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColor.textMuted),
                              ),
                              padding: const EdgeInsets.all(12),
                              child: GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _images.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 4,
                                      mainAxisSpacing: 8,
                                      crossAxisSpacing: 8,
                                      childAspectRatio: 1,
                                    ),
                                itemBuilder: (context, index) {
                                  final image = _images[index];
                                  final isSelected = selectedIndex == index;
                                  return GestureDetector(
                                    onTap: () {
                                      setModalState(() {
                                        selectedIndex = index;
                                      });
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: isSelected
                                              ? _primaryColor
                                              : Colors.transparent,
                                          width: 1.5,
                                        ),
                                      ),
                                      padding: EdgeInsets.all(
                                        isSelected ? 1 : 0,
                                      ),
                                      child: ForumNetworkImage(
                                        imageUrl: image.displayUrl,
                                        width: 52,
                                        height: 52,
                                        radius: 4,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const Spacer(),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                              ),
                              child: GestureDetector(
                                onTap: () => Navigator.of(
                                  sheetContext,
                                ).pop(selectedIndex),
                                child: Container(
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: _primaryColor,
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  alignment: Alignment.center,
                                  child: const Text(
                                    'Confirm',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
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
          },
        );
      },
    );
    if (result == null || result < 0 || result >= _images.length) return;
    setState(() {
      _selectedCoverIndex = result;
    });
  }

  Future<void> _saveDraft() async {
    if (_savingDraft) return;
    if (_images.isEmpty) {
      _showSnack('Add at least one image before saving.');
      return;
    }
    final payload = _buildPayload(validateRequired: true);
    if (payload == null) return;
    setState(() {
      _savingDraft = true;
    });
    try {
      final draftId = await _service.saveDraft(payload);
      if (!mounted) return;
      setState(() {
        _draftId = draftId.trim().isEmpty ? _draftId : draftId.trim();
        _savingDraft = false;
      });
      _showSnack('Draft saved successfully.');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _savingDraft = false;
      });
      _showSnack(error.toString());
    }
  }

  Future<void> _publish() async {
    if (_publishing) return;
    final payload = _buildPayload(validateRequired: true);
    if (payload == null) return;
    setState(() {
      _publishing = true;
    });
    try {
      await _service.publish(payload);
      if (!mounted) return;
      setState(() {
        _publishing = false;
      });
      Get.back(result: true);
      Get.snackbar(
        'Success',
        _isEditingPublishedSolution
            ? 'Your idea has been updated.'
            : 'Your idea has been uploaded.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _publishing = false;
      });
      Get.snackbar(
        'Error',
        error.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  SolutionDraftPayload? _buildPayload({required bool validateRequired}) {
    if (_images.isEmpty) {
      _showSnack('Please upload at least one image.');
      return null;
    }
    final grouped = <String, List<_IdeaImageAsset>>{};
    for (final image in _images) {
      final roomId = image.roomTypeId?.trim() ?? '';
      if (roomId.isEmpty) continue;
      grouped.putIfAbsent(roomId, () => <_IdeaImageAsset>[]).add(image);
    }
    if (grouped.isEmpty) {
      _showSnack('Please assign at least one image to a room.');
      return null;
    }
    if (validateRequired) {
      if ((_selectedStyleId ?? '').trim().isEmpty) {
        _showSnack('Please select a style.');
        return null;
      }
      if (_selectedSourceType == null) {
        _showSnack('Please select a source type.');
        return null;
      }
    }

    final title = _requestTitle;
    final coverImage =
        _images[_selectedCoverIndex.clamp(0, _images.length - 1)];
    final coverRatio = _normalizeRatioPair(
      coverImage.ratioWidth,
      coverImage.ratioHeight,
    );
    final roomOrder = _roomOptions.asMap().map(
      (index, item) => MapEntry(item.id, index),
    );
    final items = grouped.entries.toList()
      ..sort(
        (left, right) => (roomOrder[left.key] ?? 1 << 20).compareTo(
          roomOrder[right.key] ?? 1 << 20,
        ),
      );

    return SolutionDraftPayload(
      id: _solutionId ?? _draftId ?? '',
      title: title,
      description: _descriptionController.text.trim(),
      cover: SolutionCoverInfo(
        coverUrl: coverImage.url,
        coverRatioWidth: coverRatio.$1,
        coverRatioHeight: coverRatio.$2,
      ),
      sourceType: _selectedSourceType ?? 1,
      styleTypeId: _selectedStyleId ?? '',
      items: items
          .asMap()
          .entries
          .map((entry) {
            final roomId = entry.value.key;
            final images = entry.value.value;
            return SolutionDraftRoomItem(
              roomTypeId: roomId,
              sortNo: entry.key,
              images: images
                  .map(
                    (image) {
                      final ratio = _normalizeRatioPair(
                        image.ratioWidth,
                        image.ratioHeight,
                      );
                      return SolutionImageInfo(
                        imgUrl: image.url,
                        imgRatioWidth: ratio.$1,
                        imgRatioHeight: ratio.$2,
                      );
                    },
                  )
                  .toList(growable: false),
            );
          })
          .toList(growable: false),
    );
  }

  Future<void> _handleClose() async {
    if (_isEditingPublishedSolution) {
      Get.back();
      return;
    }
    if (!_hasUnsavedChanges) {
      Get.back();
      return;
    }
    await AppBottomSheet.show<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: AppColor.overlay,
      padBottomSafeArea: false,
      builder: (sheetContext) => _buildDraftPromptSheet(sheetContext),
    );
  }

  Widget _buildDraftPromptSheet(BuildContext context) {
    final bottomInset = AppBottomSheet.bottomInset(context);
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            color: AppColor.specContentSurface,
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 19),
            child: Text(
              'Do you want to save it as a draft?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColor.textPrimary),
            ),
          ),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColor.specTopBottom,
              border: Border(top: BorderSide(color: AppColor.divider)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 70,
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                            Get.back();
                          },
                          child: SizedBox(
                            height: 36,
                            child: Center(
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            Navigator.of(context).pop();
                            await _saveDraft();
                            if (!mounted) return;
                            Get.back();
                          },
                          child: SizedBox(
                            height: 36,
                            child: Center(
                              child: Text(
                                'Save Draft',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _primaryColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: bottomInset),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveDraftIcon() {
    final Color? bodyTint =
        AppColor.isDark() ? AppColor.textPrimary : null;
    return SizedBox(
      width: 24,
      height: 24,
      child: Stack(
        fit: StackFit.expand,
        children: [
          SvgPicture.asset(
            'assets/images/solution/solution_save_draft_body.svg',
            width: 24,
            height: 24,
            fit: BoxFit.contain,
            colorFilter: bodyTint != null
                ? ColorFilter.mode(bodyTint, BlendMode.srcIn)
                : null,
          ),
          SvgPicture.asset(
            'assets/images/solution/solution_save_draft_accent.svg',
            width: 24,
            height: 24,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(double topInset) {
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 14 + topInset, 14, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: _handleClose,
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 24,
              height: 24,
              child: Center(
                child: AppBackIcon(size: 24),
              ),
            ),
          ),
          const Spacer(),
          Text(
            _isEditingPublishedSolution ? 'Edit idea' : 'Create your idea',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColor.textPrimary,
            ),
          ),
          const Spacer(),
          if (!_isEditingPublishedSolution)
            GestureDetector(
              onTap: _saveDraft,
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                width: 24,
                height: 24,
                child: _savingDraft
                    ? Padding(
                        padding: EdgeInsets.all(4),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColor.textPrimary,
                        ),
                      )
                    : _buildSaveDraftIcon(),
              ),
            )
          else
            const SizedBox(width: 24, height: 24),
        ],
      ),
    );
  }

  Widget _buildImageDeleteBadge({required VoidCallback onTap}) {
    return Positioned(
      top: 4,
      left: 4,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 18,
          height: 18,
          decoration: const BoxDecoration(
            color: Color(0xB3000000),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.close, size: 12, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildImageSourceTile(int index, double tileSize) {
    final image = _images[index];
    final assigned = _isImageAssigned(image);
    final tile = ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ForumNetworkImage(
            imageUrl: image.displayUrl,
            width: tileSize,
            height: tileSize,
            radius: 4,
          ),
          if (assigned)
            Container(
              color: Colors.black.withValues(alpha: 0.4),
            ),
        ],
      ),
    );
    final tileContent = GestureDetector(
      onTap: () => _onTopGridImageTap(image),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          SizedBox(width: tileSize, height: tileSize, child: tile),
          _buildImageDeleteBadge(onTap: () => _removeImageAt(index)),
        ],
      ),
    );

    if (assigned) {
      return tileContent;
    }

    return LongPressDraggable<int>(
      data: index,
      onDragStarted: () {
        setState(() {
          _showDeleteZone = true;
        });
      },
      onDragEnd: (_) {
        if (!mounted) return;
        setState(() {
          _showDeleteZone = false;
        });
      },
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: tileSize,
          height: tileSize,
          child: Opacity(opacity: 0.92, child: tile),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: tile),
      child: tileContent,
    );
  }

  Widget _buildAddImageTile(double tileSize) {
    return GestureDetector(
      onTap: _pickImages,
      child: Container(
        width: tileSize,
        height: tileSize,
        decoration: BoxDecoration(
          color: _addImageTileBackground,
          borderRadius: BorderRadius.circular(4),
        ),
        alignment: Alignment.center,
        child: SvgPicture.asset(
          'assets/images/forum/forum_publish_plus_black.svg',
          width: 21,
          height: 21,
        ),
      ),
    );
  }

  Widget _buildImageTopGrid() {
    const tileSize = 81.0;
    final slots = <Widget>[
      for (var index = 0; index < _images.length; index++)
        _buildImageSourceTile(index, tileSize),
    ];
    if (_images.length < 10) {
      slots.add(_buildAddImageTile(tileSize));
    }
    return Wrap(
      spacing: 8,
      runSpacing: 9,
      children: slots,
    );
  }

  Widget _buildRoomChip(SolutionTagOption room) {
    final selected = room.id == _selectedRoomId;
    final canRemove = selected && _canRemoveRoom(room.id);
    final chip = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() {
          _selectedRoomId = room.id;
        });
      },
      child: Container(
        height: 22,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? _selectedChipBackground : _unselectedChipBackground,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? _selectedChipBackground : AppColor.border,
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              room.label,
              style: TextStyle(
                fontSize: 12,
                color: selected ? _selectedChipText : _textColor,
              ),
            ),
          ],
        ),
      ),
    );

    if (!canRemove) return chip;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        chip,
        Positioned(
          top: -4,
          right: -6,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _removeVisibleRoom(room.id),
            child: SizedBox(
              width: 18,
              height: 18,
              child: SvgPicture.asset(
                'assets/images/forum/forum_publish_room_close.svg',
                width: 18,
                height: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoomCategoryRow() {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        clipBehavior: Clip.none,
        children: [
          for (final roomId in _visibleRoomIds)
            if (_firstWhereOrNull(
                  _roomOptions,
                  (item) => item.id == roomId,
                ) !=
                null)
              _buildRoomChip(
                _firstWhereOrNull(
                  _roomOptions,
                  (item) => item.id == roomId,
                )!,
              ),
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: GestureDetector(
              onTap: _chooseMoreRoom,
              child: SizedBox(
                width: 22,
                height: 22,
                child: SvgPicture.asset(
                  'assets/images/forum/forum_publish_add_room.svg',
                  width: 22,
                  height: 22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssignedRoomGrid() {
    const tileSize = 81.0;
    final assignedImages = _assignedImagesForSelectedRoom();
    return DragTarget<int>(
      onWillAcceptWithDetails: (details) {
        final index = details.data;
        if (index < 0 || index >= _images.length) return false;
        return !_isImageAssigned(_images[index]);
      },
      onAcceptWithDetails: (details) {
        final index = details.data;
        if (index >= 0 && index < _images.length) {
          _assignImageToCurrentRoom(_images[index]);
        }
      },
      builder: (context, candidateData, rejectedData) {
        return Container(
          constraints: const BoxConstraints(minHeight: 81),
          alignment: Alignment.topLeft,
          child: Wrap(
            spacing: 8,
            runSpacing: 9,
            children: [
              for (final image in assignedImages)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    GestureDetector(
                      onTap: () => _releaseImageFromRoom(image),
                      child: ForumNetworkImage(
                        imageUrl: image.displayUrl,
                        width: tileSize,
                        height: tileSize,
                        radius: 4,
                      ),
                    ),
                    _buildImageDeleteBadge(
                      onTap: () {
                        final index = _images.indexOf(image);
                        if (index >= 0) {
                          _removeImageAt(index);
                        }
                      },
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionRow({
    required String label,
    required VoidCallback onTap,
    bool requiredFlag = false,
    String value = '',
  }) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 49,
        child: Row(
          children: [
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: _textColor,
                ),
                children: [
                  if (requiredFlag)
                    const TextSpan(
                      text: '*',
                      style: TextStyle(color: Color(0xFFFB1515)),
                    ),
                  TextSpan(text: label),
                ],
              ),
            ),
            const Spacer(),
            if (value.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: AppColor.textSecondary),
                ),
              ),
            Image.asset(
              'assets/images/ic_right_arrow_gray_16_16.png',
              width: 16,
              height: 16,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFixedUploadBar(double bottomInset) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColor.surface,
            border: Border(top: BorderSide(color: _borderColor)),
          ),
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
          child: Center(
            child: GestureDetector(
              onTap: _canSubmit && !_publishing ? _publish : null,
              child: Container(
                width: 211,
                height: 37,
                decoration: BoxDecoration(
                  color: _canSubmit ? _primaryColor : _primaryDisabledColor,
                  borderRadius: BorderRadius.circular(51),
                ),
                alignment: Alignment.center,
                child: _publishing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isEditingPublishedSolution ? 'Save' : 'Upload',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ),
        ),
        SizedBox(height: bottomInset),
      ],
    );
  }

  static const double _fixedUploadBarContentHeight = 51;

  Widget _buildBody({required double bottomPadding}) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(14, 16, 14, bottomPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 36,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _titleController,
                    maxLines: 1,
                    maxLength: 35,
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: 'Good headlines attract more people!',
                      border: InputBorder.none,
                      hintStyle: TextStyle(fontSize: 14, color: _hintColor),
                    ),
                    style: TextStyle(fontSize: 14, color: _textColor),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$_remainingTitleCount',
                  style: TextStyle(fontSize: 13, color: _hintColor),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: _borderColor),
          SizedBox(
            height: 98,
            child: TextField(
              controller: _descriptionController,
              focusNode: _descriptionFocusNode,
              expands: true,
              minLines: null,
              maxLines: null,
              maxLength: 500,
              decoration: InputDecoration(
                counterText: '',
                border: InputBorder.none,
                isCollapsed: true,
                contentPadding: EdgeInsets.only(top: 14),
              ),
              style: TextStyle(
                fontSize: 13,
                height: 1.35,
                color: AppColor.textPrimary,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '$_descriptionCount/500',
              style: TextStyle(fontSize: 13, color: _hintColor),
            ),
          ),
          Divider(height: 1, color: _borderColor),
          const SizedBox(height: 18),
          Text(
            'Edit Pictures',
            style: TextStyle(fontSize: 14, color: _textColor),
          ),
          const SizedBox(height: 6),
          _buildImageTopGrid(),
          const SizedBox(height: 6),
          Text(
            'Drag and drop to the appropriate room',
            style: TextStyle(fontSize: 10, color: AppColor.textSecondary),
          ),
          const SizedBox(height: 10),
          Text(
            'Room Category',
            style: TextStyle(fontSize: 14, color: _textColor),
          ),
          const SizedBox(height: 10),
          _buildRoomCategoryRow(),
          const SizedBox(height: 10),
          _buildAssignedRoomGrid(),
          const SizedBox(height: 16),
          _buildActionRow(
            label: 'Crop/Select Thumbnail',
            onTap: _selectCoverImage,
          ),
          _buildActionRow(
            label: 'Select Style',
            value: _selectedStyleLabel,
            onTap: _selectStyle,
            requiredFlag: true,
          ),
          _buildActionRow(
            label: 'Source Type',
            value: _selectedSourceLabel,
            onTap: _selectSourceType,
            requiredFlag: true,
          ),
        ],
      ),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  T? _firstWhereOrNull<T>(Iterable<T> items, bool Function(T item) test) {
    for (final item in items) {
      if (test(item)) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final showFixedUploadBar = !_loadingInitial && !_showDeleteZone;
    final uploadBarHeight =
        _fixedUploadBarContentHeight + (showFixedUploadBar ? bottomInset : 0);
    final scrollBottomPadding = showFixedUploadBar ? uploadBarHeight + 16 : 24.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: EdgeSwipeBackWrapper(
        onBackRequested: _handleClose,
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            await _handleClose();
          },
          child: Scaffold(
            backgroundColor: AppColor.surface,
            body: _loadingInitial
                ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                : Column(
                    children: [
                      _buildHeader(topInset),
                      Expanded(
                        child: _buildBody(bottomPadding: scrollBottomPadding),
                      ),
                      if (showFixedUploadBar) _buildFixedUploadBar(bottomInset),
                    ],
                  ),
            bottomNavigationBar: _showDeleteZone
                ? AppBottomSheet.extendBackground(
                    context: context,
                    backgroundColor: AppColor.primary.withValues(alpha: 0.55),
                    child: DragTarget<int>(
                      onWillAcceptWithDetails: (details) => true,
                      onAcceptWithDetails: (details) {
                        _removeImageAt(details.data);
                      },
                      builder: (context, candidateData, rejectedData) {
                        return Container(
                          height: 76,
                          color: AppColor.primary.withValues(alpha: 0.55),
                          alignment: const Alignment(0, -0.05),
                          child: const Text(
                            'Drag here to delete',
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        );
                      },
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class _IdeaImageAsset {
  _IdeaImageAsset({
    required this.id,
    required this.url,
    required this.localPath,
    required this.ratioWidth,
    required this.ratioHeight,
    this.roomTypeId,
  });

  final String id;
  final String url;
  final String localPath;
  final String ratioWidth;
  final String ratioHeight;
  String? roomTypeId;

  String get displayUrl => localPath.isNotEmpty ? localPath : url;
}
