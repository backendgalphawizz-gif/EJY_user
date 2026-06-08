import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';

/// First back is ignored; second back within [interval] shows exit dialog.
class DoubleBackExitHelper {
  DateTime? _lastPressed;
  static const Duration interval = Duration(seconds: 2);

  void reset() => _lastPressed = null;

  Future<bool> handle(BuildContext context) async {
    final now = DateTime.now();
    if (_lastPressed == null ||
        now.difference(_lastPressed!) > interval) {
      _lastPressed = now;
      return false;
    }
    _lastPressed = null;
    return BackPressHandler.confirmExit(context);
  }
}

/// Blocks immediate app exit; shows Yes/No dialog before [SystemNavigator.pop].
class BackPressHandler {
  static Future<bool> confirmExit(BuildContext context) async {
    final shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            getTranslated('exit_app', context) ?? 'Exit App',
            style: titilliumSemiBold.copyWith(fontSize: 18),
          ),
          content: Text(
            getTranslated('want_to_exit_app', context) ??
                'Do you want to leave the app?',
            style: titilliumRegular.copyWith(fontSize: 15),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                getTranslated('NO', context) ?? 'No',
                style: titilliumRegular.copyWith(
                  color: Theme.of(context).hintColor,
                  fontSize: 16,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                getTranslated('YES', context) ?? 'Yes',
                style: titilliumSemiBold.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldExit == true) {
      SystemNavigator.pop();
    }
    return false;
  }
}
