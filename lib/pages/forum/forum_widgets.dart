import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:eclife/common/app_image_url.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/display_text.dart';
import 'package:eclife/pages/forum/forum_models.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ForumSearchGlyph extends StatelessWidget {
  const ForumSearchGlyph({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                size * 0.15,
                size * 0.15,
                size * 0.22,
                size * 0.22,
              ),
              child: SvgPicture.asset(
                'assets/images/forum/forum_search_outline.svg',
              ),
            ),
          ),
          Positioned(
            right: size * 0.08,
            bottom: size * 0.1,
            width: size * 0.35,
            height: size * 0.35,
            child: SvgPicture.asset(
              'assets/images/forum/forum_search_handle.svg',
            ),
          ),
        ],
      ),
    );
  }
}

class ForumPlayBadge extends StatelessWidget {
  const ForumPlayBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(1),
              child: SvgPicture.asset(
                'assets/images/forum/forum_card_play_circle.svg',
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(7, 6, 6, 6),
              child: SvgPicture.asset(
                'assets/images/forum/forum_card_play_triangle.svg',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ForumNetworkImage extends StatelessWidget {
  const ForumNetworkImage({
    super.key,
    required this.imageUrl,
    required this.height,
    this.width,
    this.radius = 8,
    this.fit = BoxFit.cover,
  });

  final String imageUrl;
  final double? width;
  final double height;
  final double radius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl.trim();
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: _buildImage(url),
    );
  }

  Widget _buildImage(String url) {
    final resolvedUrl = AppImageUrl.networkUrl(url);
    if (resolvedUrl.isEmpty) {
      return Container(
        width: width,
        height: height,
        color: AppColor.placeholder,
      );
    }
    if (resolvedUrl.startsWith('http://') ||
        resolvedUrl.startsWith('https://')) {
      return CachedNetworkImage(
        imageUrl: resolvedUrl,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, _) => Container(
          width: width,
          height: height,
          color: AppColor.placeholder,
        ),
        errorWidget: (context, error, stackTrace) => Container(
          width: width,
          height: height,
          color: AppColor.placeholder,
        ),
      );
    }
    return Image.file(
      File(resolvedUrl),
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) =>
          Container(width: width, height: height, color: AppColor.placeholder),
    );
  }
}

class ForumRichText extends StatefulWidget {
  const ForumRichText({
    super.key,
    required this.text,
    this.style,
    this.topicStyle,
    this.mentionStyle,
    this.maxLines,
    this.overflow = TextOverflow.clip,
    this.onTopicTap,
    this.onMentionTap,
  });

  final String text;
  final TextStyle? style;
  final TextStyle? topicStyle;
  final TextStyle? mentionStyle;
  final int? maxLines;
  final TextOverflow overflow;
  final ValueChanged<String>? onTopicTap;
  final ValueChanged<String>? onMentionTap;

  @override
  State<ForumRichText> createState() => _ForumRichTextState();
}

class _ForumRichTextState extends State<ForumRichText> {
  static final RegExp _topicRegExp = RegExp(r'#([A-Za-z0-9_]{2,32})#?');
  static final RegExp _mentionRegExp = RegExp(
    r'@\[([^\]]{1,128})\]\(uid:([^)]+)\)',
  );

  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
    super.dispose();
  }

  InlineSpan _buildSpan(
    String text, {
    required TextStyle baseStyle,
    TextStyle? style,
    VoidCallback? onTap,
  }) {
    if (onTap == null) {
      return TextSpan(text: text, style: style ?? baseStyle);
    }
    final recognizer = TapGestureRecognizer()..onTap = onTap;
    _recognizers.add(recognizer);
    return TextSpan(
      text: text,
      style: style ?? baseStyle,
      recognizer: recognizer,
    );
  }

  @override
  Widget build(BuildContext context) {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();

    final baseStyle =
        widget.style ??
        TextStyle(color: AppColor.textPrimary, fontSize: 14, height: 1.35);
    final topicStyle =
        widget.topicStyle ??
        baseStyle.copyWith(
          color: AppColor.mainColor,
          fontWeight: FontWeight.w500,
        );
    final mentionStyle =
        widget.mentionStyle ??
        baseStyle.copyWith(
          color: Color(0xFF1F6DCC),
          fontWeight: FontWeight.w500,
        );

    final spans = <InlineSpan>[];
    var currentIndex = 0;
    final combined = <RegExpMatch>[];
    combined.addAll(_topicRegExp.allMatches(widget.text));
    combined.addAll(_mentionRegExp.allMatches(widget.text));
    combined.sort((a, b) => a.start.compareTo(b.start));

    for (final match in combined) {
      if (match.start < currentIndex) continue;
      if (match.start > currentIndex) {
        spans.add(
          _buildSpan(
            widget.text.substring(currentIndex, match.start),
            baseStyle: baseStyle,
          ),
        );
      }

      final matchedText = widget.text.substring(match.start, match.end);
      if (match.pattern == _mentionRegExp) {
        final displayName = match.group(1) ?? '';
        final userId = match.group(2) ?? '';
        spans.add(
          _buildSpan(
            '@$displayName',
            baseStyle: baseStyle,
            style: mentionStyle,
            onTap: userId.isEmpty || widget.onMentionTap == null
                ? null
                : () => widget.onMentionTap!(userId),
          ),
        );
      } else {
        final topic = match.group(1) ?? matchedText.replaceAll('#', '');
        spans.add(
          _buildSpan(
            '#$topic',
            baseStyle: baseStyle,
            style: topicStyle,
            onTap: topic.isEmpty || widget.onTopicTap == null
                ? null
                : () => widget.onTopicTap!(topic),
          ),
        );
      }
      currentIndex = match.end;
    }

    if (currentIndex < widget.text.length) {
      spans.add(
        _buildSpan(widget.text.substring(currentIndex), baseStyle: baseStyle),
      );
    }

    return Text.rich(
      TextSpan(children: spans, style: baseStyle),
      maxLines: widget.maxLines,
      overflow: widget.overflow,
    );
  }
}

class _ForumPostCardCover extends StatefulWidget {
  const _ForumPostCardCover({
    required this.imageUrl,
    required this.fallbackAspectRatio,
  });

  final String imageUrl;
  final double fallbackAspectRatio;

  @override
  State<_ForumPostCardCover> createState() => _ForumPostCardCoverState();
}

class _ForumPostCardCoverState extends State<_ForumPostCardCover> {
  ImageStream? _imageStream;
  ImageStreamListener? _imageStreamListener;
  double? _resolvedAspectRatio;

  @override
  void initState() {
    super.initState();
    _resolveAspectRatio();
  }

  @override
  void didUpdateWidget(covariant _ForumPostCardCover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _removeImageListener();
      _resolvedAspectRatio = null;
      _resolveAspectRatio();
    }
  }

  @override
  void dispose() {
    _removeImageListener();
    super.dispose();
  }

  void _resolveAspectRatio() {
    final url = AppImageUrl.networkUrl(widget.imageUrl);
    if (url.isEmpty) return;

    final ImageProvider<Object> provider;
    if (url.startsWith('http://') || url.startsWith('https://')) {
      provider = CachedNetworkImageProvider(url);
    } else {
      provider = FileImage(File(url));
    }

    final stream = provider.resolve(const ImageConfiguration());
    final listener = ImageStreamListener((imageInfo, synchronousCall) {
      if (!mounted) return;
      final image = imageInfo.image;
      if (image.width <= 0 || image.height <= 0) return;
      final aspectRatio = image.width / image.height;
      void apply() {
        if (!mounted) return;
        setState(() {
          _resolvedAspectRatio = aspectRatio;
        });
      }

      if (synchronousCall) {
        WidgetsBinding.instance.addPostFrameCallback((_) => apply());
      } else {
        apply();
      }
    });
    _imageStream = stream;
    _imageStreamListener = listener;
    stream.addListener(listener);
  }

  void _removeImageListener() {
    if (_imageStream != null && _imageStreamListener != null) {
      _imageStream!.removeListener(_imageStreamListener!);
    }
    _imageStream = null;
    _imageStreamListener = null;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final fallback = widget.fallbackAspectRatio;
        final aspectRatio = _resolvedAspectRatio ??
            (fallback.isFinite && fallback > 0 ? fallback : 1.0);
        final height = (width / aspectRatio).clamp(135.0, 240.0);
        return ForumNetworkImage(
          imageUrl: widget.imageUrl,
          width: width,
          height: height,
          radius: 0,
          fit: BoxFit.fitWidth,
        );
      },
    );
  }
}

class ForumPostCardTile extends StatelessWidget {
  const ForumPostCardTile({
    super.key,
    required this.post,
    required this.onTap,
    this.onAuthorTap,
    this.onLikeTap,
  });

  final ForumPostCard post;
  final VoidCallback onTap;
  final VoidCallback? onAuthorTap;
  final VoidCallback? onLikeTap;

  @override
  Widget build(BuildContext context) {
    final media = post.primaryMedia;
    final imageUrl = media?.preferredImageUrl ?? '';
    final bodyText = displayText(
      post.title.isNotEmpty ? post.title : post.content,
    );
    final authorLabel = displayText(post.authorName);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                  child: imageUrl.isEmpty
                      ? Container(
                          height: 180,
                          width: double.infinity,
                          color: AppColor.placeholder,
                        )
                      : _ForumPostCardCover(
                          imageUrl: imageUrl,
                          fallbackAspectRatio: media?.aspectRatio ?? 1.0,
                        ),
                ),
                if (post.isVideo)
                  Positioned(top: 6, right: 6, child: ForumPlayBadge()),
              ],
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(9, 10, 9, 0),
              child: Text(
                bodyText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.22,
                  fontWeight: FontWeight.w500,
                  color: AppColor.textPrimary,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(9, 10, 9, 10),
              child: Row(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onAuthorTap,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipOval(
                          child: ForumNetworkImage(
                            imageUrl: post.authorAvatar,
                            width: 18,
                            height: 18,
                            radius: 9,
                          ),
                        ),
                        SizedBox(width: 4),
                      ],
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onAuthorTap,
                      child: Text(
                        authorLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColor.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 6),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onLikeTap ?? () {},
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 44,
                        minHeight: 32,
                      ),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              post.isLiked
                                  ? 'assets/images/forum/forum_detail_like_filled.svg'
                                  : 'assets/images/forum/forum_detail_like.svg',
                              width: 18,
                              height: 18,
                              colorFilter: post.isLiked
                                  ? null
                                  : ColorFilter.mode(
                                      AppColor.textPrimary,
                                      BlendMode.srcIn,
                                    ),
                            ),
                            SizedBox(width: 2),
                            Text(
                              post.likeCount.toString(),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColor.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ForumSectionEmpty extends StatelessWidget {
  const ForumSectionEmpty({
    super.key,
    required this.message,
    this.padding = const EdgeInsets.symmetric(vertical: 48),
  });

  final String message;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Center(
        child: Text(
          message,
          style: TextStyle(fontSize: 14, color: AppColor.textMuted),
        ),
      ),
    );
  }
}
