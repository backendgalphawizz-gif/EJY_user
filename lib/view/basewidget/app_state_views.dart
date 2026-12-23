import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

String _tr(BuildContext context, String key, String fallback) {
  try {
    return getTranslated(key, context) ?? fallback;
  } catch (_) {
    return fallback;
  }
}

/// Centered branded spinner for full-screen or section loading.
class AppLoadingView extends StatelessWidget {
  final String? message;
  final double size;
  final EdgeInsetsGeometry padding;

  const AppLoadingView({
    Key? key,
    this.message,
    this.size = 32,
    this.padding = const EdgeInsets.all(Dimensions.paddingSizeLarge),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: size,
              width: size,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).primaryColor),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: Dimensions.paddingSizeDefault),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary(context)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StateLayout extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  const _StateLayout({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final double circle = compact ? 64 : 88;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeExtraLarge,
          vertical: compact
              ? Dimensions.paddingSizeDefault
              : Dimensions.paddingSizeOverLarge,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: circle,
              width: circle,
              decoration: BoxDecoration(
                color: iconBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: circle * 0.46, color: iconColor),
            ),
            SizedBox(height: compact ? 12 : 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.titleMedium
                  .copyWith(color: AppColors.textPrimary(context)),
            ),
            if (message != null && message!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary(context)),
              ),
            ],
            if (onAction != null) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(actionLabel ?? _tr(context, 'RETRY', 'Retry')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Friendly empty-state with icon, title and optional message/action.
class AppEmptyView extends StatelessWidget {
  final String? title;
  final String? message;
  final IconData icon;
  final VoidCallback? onRetry;
  final String? actionLabel;
  final bool compact;

  const AppEmptyView({
    Key? key,
    this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.onRetry,
    this.actionLabel,
    this.compact = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      icon: icon,
      iconColor: Theme.of(context).primaryColor,
      iconBackground: AppColors.primarySoft(context),
      title: title ?? _tr(context, 'no_data_found', 'No data found'),
      message: message,
      actionLabel: actionLabel,
      onAction: onRetry,
      compact: compact,
    );
  }
}

/// Error-state for failed requests with an optional retry.
class AppErrorView extends StatelessWidget {
  final String? title;
  final String? message;
  final VoidCallback? onRetry;
  final bool compact;

  const AppErrorView({
    Key? key,
    this.title,
    this.message,
    this.onRetry,
    this.compact = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      icon: Icons.cloud_off_rounded,
      iconColor: AppColors.error,
      iconBackground: AppColors.error.withValues(alpha: 0.1),
      title: title ?? _tr(context, 'sorry', 'Something went wrong'),
      message: message,
      onAction: onRetry,
      compact: compact,
    );
  }
}
