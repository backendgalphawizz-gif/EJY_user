import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/exception/api_error_handler.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:fluttertoast/fluttertoast.dart';

String _sanitizeSnackMessage(String? raw, bool isError) {
  final text = (raw ?? '').trim();
  if (text.isEmpty || ApiErrorHandler.looksLikeHtml(text)) {
    return isError ? 'Something went wrong. Please try again.' : '';
  }
  return text;
}

SnackBar _buildSnackBar(String message, bool isError) {
  return SnackBar(
    behavior: SnackBarBehavior.floating,
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    backgroundColor: isError ? AppColors.error : AppColors.success,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
    ),
    content: Row(
      children: [
        Icon(
          isError
              ? Icons.error_outline_rounded
              : Icons.check_circle_outline_rounded,
          color: Colors.white,
          size: 20,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Ubuntu',
              color: Colors.white,
              fontSize: Dimensions.fontSizeDefault,
            ),
          ),
        ),
      ],
    ),
  );
}

void showCustomSnackBar(String? message, BuildContext context,
    {bool isError = true, bool isToaster = false}) {
  final safeMessage = _sanitizeSnackMessage(message, isError);
  if (safeMessage.isEmpty) return;
  if (isToaster) {
    Fluttertoast.showToast(
        msg: safeMessage,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: isError ? AppColors.error : AppColors.success,
        textColor: Colors.white,
        fontSize: 15.0);
  } else {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(_buildSnackBar(safeMessage, isError));
  }
}

void showCustomSnackBarTop(String? message, BuildContext context,
    {bool isError = true, bool isToaster = false}) {
  final safeMessage = _sanitizeSnackMessage(message, isError);
  if (safeMessage.isEmpty) return;
  if (isToaster) {
    Fluttertoast.showToast(
        msg: safeMessage,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.TOP,
        timeInSecForIosWeb: 1,
        backgroundColor: isError ? AppColors.error : AppColors.success,
        textColor: Colors.white,
        fontSize: 15.0);
  } else {
    _showTopBanner(safeMessage, context, isError);
  }
}

OverlayEntry? _topBannerEntry;

/// Uses the root overlay so the banner stays visible after the calling
/// screen is popped.
void _showTopBanner(String message, BuildContext context, bool isError) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  _topBannerEntry?.remove();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _TopBanner(
      message: message,
      isError: isError,
      onDismissed: () {
        if (entry.mounted) entry.remove();
        if (identical(_topBannerEntry, entry)) _topBannerEntry = null;
      },
    ),
  );
  _topBannerEntry = entry;
  overlay.insert(entry);
}

class _TopBanner extends StatefulWidget {
  final String message;
  final bool isError;
  final VoidCallback onDismissed;
  const _TopBanner(
      {required this.message,
      required this.isError,
      required this.onDismissed});

  @override
  State<_TopBanner> createState() => _TopBannerState();
}

class _TopBannerState extends State<_TopBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  );
  late final Animation<Offset> _offset = Tween<Offset>(
    begin: const Offset(0, -1.2),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    _controller.forward();
    Future.delayed(const Duration(milliseconds: 2800), _dismiss);
  }

  Future<void> _dismiss() async {
    if (!mounted) return;
    await _controller.reverse();
    widget.onDismissed();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: SlideTransition(
          position: _offset,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Material(
              elevation: 6,
              color: widget.isError ? AppColors.error : AppColors.success,
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              child: InkWell(
                onTap: _dismiss,
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Icon(
                        widget.isError
                            ? Icons.error_outline_rounded
                            : Icons.check_circle_outline_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.message,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Ubuntu',
                            color: Colors.white,
                            fontSize: Dimensions.fontSizeDefault,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
