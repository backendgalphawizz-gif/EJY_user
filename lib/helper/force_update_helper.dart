import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shows a blocking "Update required" dialog whenever Google Play reports a
/// newer version of the app. The dialog cannot be dismissed; the only way out
/// is to update.
class ForceUpdateHelper {
  static const String _playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.ejyuser';

  static bool _isDialogShowing = false;
  static bool _isChecking = false;

  static Future<void> check(BuildContext context) async {
    if (!Platform.isAndroid || _isDialogShowing || _isChecking) return;
    _isChecking = true;
    try {
      final AppUpdateInfo info = await InAppUpdate.checkForUpdate();
      final bool needsUpdate =
          info.updateAvailability == UpdateAvailability.updateAvailable ||
              info.updateAvailability ==
                  UpdateAvailability.developerTriggeredUpdateInProgress;
      if (needsUpdate && context.mounted && !_isDialogShowing) {
        _showDialog(context, info.immediateUpdateAllowed);
      }
    } catch (e) {
      // Play in-app updates only work for Play-installed builds; debug or
      // sideloaded builds throw here and should continue normally.
      debugPrint('ForceUpdateHelper: update check failed: $e');
    } finally {
      _isChecking = false;
    }
  }

  static void _showDialog(BuildContext context, bool immediateAllowed) {
    _isDialogShowing = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (_) => _ForceUpdateDialog(immediateAllowed: immediateAllowed),
    ).whenComplete(() => _isDialogShowing = false);
  }

  static Future<void> _startUpdate(bool immediateAllowed) async {
    if (immediateAllowed) {
      try {
        final AppUpdateResult result =
            await InAppUpdate.performImmediateUpdate();
        if (result != AppUpdateResult.inAppUpdateFailed) return;
      } catch (e) {
        debugPrint('ForceUpdateHelper: immediate update failed: $e');
      }
    }
    await _openPlayStore();
  }

  static Future<void> _openPlayStore() async {
    try {
      await launchUrl(
        Uri.parse(_playStoreUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      debugPrint('ForceUpdateHelper: could not open Play Store: $e');
    }
  }
}

class _ForceUpdateDialog extends StatefulWidget {
  final bool immediateAllowed;

  const _ForceUpdateDialog({required this.immediateAllowed});

  @override
  State<_ForceUpdateDialog> createState() => _ForceUpdateDialogState();
}

class _ForceUpdateDialogState extends State<_ForceUpdateDialog> {
  bool _updating = false;

  Future<void> _onUpdatePressed() async {
    if (_updating) return;
    setState(() => _updating = true);
    await ForceUpdateHelper._startUpdate(widget.immediateAllowed);
    if (mounted) setState(() => _updating = false);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Update Required',
          style: titilliumSemiBold.copyWith(fontSize: 18),
        ),
        content: Text(
          'A new version of the app is available. Please update to the latest '
          'version to continue using the app.',
          style: titilliumRegular.copyWith(fontSize: 15),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _updating ? null : _onUpdatePressed,
              child: _updating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Update Now'),
            ),
          ),
        ],
      ),
    );
  }
}
