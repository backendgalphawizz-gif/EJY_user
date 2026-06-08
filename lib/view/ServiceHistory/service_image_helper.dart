import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/service_history_model.dart'
    as history;
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:provider/provider.dart';

/// Resolves service / booking image file names to working network URLs.
class ServiceImageHelper {
  ServiceImageHelper._();

  static String? thumbnailFile(history.Service? service) {
    if (service == null) return null;
    final thumb = service.thumbnail?.trim();
    if (thumb != null && thumb.isNotEmpty && thumb.toLowerCase() != 'null') {
      return thumb;
    }
    return firstFileFromImagesField(service.images);
  }

  static String? firstFileFromImagesField(String? images) {
    if (images == null || images.trim().isEmpty) return null;
    final raw = images.trim();
    try {
      final decoded = json.decode(raw);
      if (decoded is List && decoded.isNotEmpty) {
        return decoded.first.toString().trim();
      }
      if (decoded is String && decoded.isNotEmpty) {
        return decoded;
      }
    } catch (_) {
      if (!raw.startsWith('[')) return raw;
    }
    return null;
  }

  static List<String> parseBookingImageFiles(String? images) {
    if (images == null || images.trim().isEmpty) return [];
    try {
      final decoded = json.decode(images.trim());
      if (decoded is List) {
        return decoded.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
      }
    } catch (_) {}
    return [];
  }

  static List<String> urlCandidates(BuildContext context, String? file) {
    if (file == null || file.trim().isEmpty) return [];
    final name = file.trim();
    if (name.startsWith('http://') || name.startsWith('https://')) {
      return [name];
    }

    final base = AppConstants.baseUrl;
    if (name.contains('/')) {
      final pathUrl = name.startsWith('/') ? '$base$name' : '$base/$name';
      return [pathUrl];
    }

    final splash = Provider.of<SplashProvider>(context, listen: false).baseUrls;
    final urls = <String>[];

    void add(String url) {
      if (!urls.contains(url)) urls.add(url);
    }

    void addBase(String? root) {
      if (root == null || root.isEmpty) return;
      add(root.endsWith('/') ? '$root$name' : '$root/$name');
    }

    // Config product_image_url → /storage/product/{file} (not /thumbnail/).
    addBase(splash?.productImageUrl);
    add('${AppConstants.baseUrl}/storage/app/public/product/$name');
    add('$base/storage/product/$name');
    // Do not use product_thumbnail_url — /product/thumbnail/{file} returns 404.

    return urls;
  }

  /// Primary URL used on home service cards.
  static String? primaryProductImageUrl(String? file) {
    if (file == null || file.trim().isEmpty) return null;
    final name = file.trim();
    if (name.startsWith('http://') || name.startsWith('https://')) return name;
    return '${AppConstants.baseUrl}/storage/app/public/product/$name';
  }
}

/// Network image with fallback URLs (matches home service cards).
class ServiceNetworkImage extends StatefulWidget {
  final history.Service? service;
  final String? fileName;
  /// Full URL from API (e.g. service_thumbnail_full_url) — used first when set.
  final String? directUrl;
  final double width;
  final double height;
  final BoxFit fit;
  final BorderRadius borderRadius;

  const ServiceNetworkImage({
    Key? key,
    this.service,
    this.fileName,
    this.directUrl,
    this.width = 56,
    this.height = 56,
    this.fit = BoxFit.cover,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
  }) : super(key: key);

  factory ServiceNetworkImage.fromService(
    history.Service? service, {
    String? directUrl,
    double width = 56,
    double height = 56,
    BoxFit fit = BoxFit.cover,
    BorderRadius? borderRadius,
  }) {
    return ServiceNetworkImage(
      service: service,
      directUrl: directUrl,
      width: width,
      height: height,
      fit: fit,
      borderRadius: borderRadius ?? const BorderRadius.all(Radius.circular(12)),
    );
  }

  factory ServiceNetworkImage.fromFile(
    String? fileName, {
    double width = 56,
    double height = 56,
    BoxFit fit = BoxFit.cover,
    BorderRadius? borderRadius,
  }) {
    return ServiceNetworkImage(
      fileName: fileName,
      width: width,
      height: height,
      fit: fit,
      borderRadius: borderRadius ?? const BorderRadius.all(Radius.circular(12)),
    );
  }

  @override
  State<ServiceNetworkImage> createState() => _ServiceNetworkImageState();
}

class _ServiceNetworkImageState extends State<ServiceNetworkImage> {
  int _urlIndex = 0;

  List<String> _urls(BuildContext context) {
    final direct = widget.directUrl?.trim();
    if (direct != null && direct.isNotEmpty) {
      return [direct];
    }
    if (widget.fileName != null) {
      return ServiceImageHelper.urlCandidates(context, widget.fileName);
    }
    return ServiceImageHelper.urlCandidates(
      context,
      ServiceImageHelper.thumbnailFile(widget.service),
    );
  }

  Widget _placeholder() {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: const Color(0xffFF3030).withOpacity(0.08),
        borderRadius: widget.borderRadius,
      ),
      child: Icon(
        Icons.home_repair_service_rounded,
        color: const Color(0xffFF3030).withOpacity(0.5),
        size: widget.width * 0.45,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final urls = _urls(context);
    if (urls.isEmpty) {
      return ClipRRect(
        borderRadius: widget.borderRadius,
        child: _placeholder(),
      );
    }

    final index = _urlIndex.clamp(0, urls.length - 1);
    final imageUrl = urls[index];

    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: FadeInImage.assetNetwork(
        key: ValueKey(imageUrl),
        placeholder: Images.placeholder,
        fit: widget.fit,
        width: widget.width,
        height: widget.height,
        image: imageUrl,
        imageErrorBuilder: (context, error, stackTrace) {
          if (index + 1 < urls.length) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _urlIndex == index) {
                setState(() => _urlIndex = index + 1);
              }
            });
            return SizedBox(
              width: widget.width,
              height: widget.height,
              child: const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }
          return _placeholder();
        },
      ),
    );
  }

  @override
  void didUpdateWidget(ServiceNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service != widget.service ||
        oldWidget.fileName != widget.fileName ||
        oldWidget.directUrl != widget.directUrl) {
      _urlIndex = 0;
    }
  }
}
