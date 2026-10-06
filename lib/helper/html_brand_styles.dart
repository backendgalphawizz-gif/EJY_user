import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';

class HtmlBrandStyles {
  HtmlBrandStyles._();

  static String _hex(Color color) =>
      '#${color.value.toRadixString(16).padLeft(8, '0').substring(2)}';

  /// Replaces admin-panel reds in HTML so they match the app header.
  static String normalizeColors(String? html, Color primary) {
    if (html == null || html.isEmpty) return '';
    return html.replaceAll(
      RegExp(
        r'#(?:ff3030|dc3545|e50019|bf3526|ff5555|f44336|c62828|b71c1c|'
        r'e53935|d32f2f|ff0000)',
        caseSensitive: false,
      ),
      _hex(primary),
    );
  }

  /// In dark mode, inline black text / white backgrounds from the admin
  /// editor would be unreadable, so they are mapped to theme colors.
  static String adaptToTheme(String html, BuildContext context) {
    if (Theme.of(context).brightness != Brightness.dark || html.isEmpty) {
      return html;
    }
    final text = _hex(AppColors.textPrimary(context));
    return html
        .replaceAll(
          RegExp(
            r'(?<![-\w])color\s*:\s*(?:#000000|#000|black|#212529|#333333|#333|'
            r'rgb\(\s*0\s*,\s*0\s*,\s*0\s*\))',
            caseSensitive: false,
          ),
          'color: $text',
        )
        .replaceAll(
          RegExp(
            r'background(?:-color)?\s*:\s*(?:#ffffff|#fff|white|'
            r'rgb\(\s*255\s*,\s*255\s*,\s*255\s*\))',
            caseSensitive: false,
          ),
          'background-color: transparent',
        );
  }

  static Map<String, Style> contentStyles(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final textPrimary = AppColors.textPrimary(context);
    final textSecondary = AppColors.textSecondary(context);
    return {
      'body': Style(
        margin: Margins.zero,
        padding: HtmlPaddings.zero,
        color: textSecondary,
        fontSize: FontSize(15),
        lineHeight: const LineHeight(1.6),
      ),
      'p': Style(margin: Margins.only(bottom: 10)),
      'a': Style(color: primary, textDecoration: TextDecoration.none),
      'h1': Style(color: textPrimary, fontWeight: FontWeight.bold),
      'h2': Style(color: textPrimary, fontWeight: FontWeight.bold),
      'h3': Style(color: textPrimary, fontWeight: FontWeight.bold),
      'strong': Style(color: textPrimary, fontWeight: FontWeight.bold),
      'li': Style(margin: Margins.only(bottom: 6)),
      'div': Style(backgroundColor: Colors.transparent),
      'table': Style(
        backgroundColor: Colors.transparent,
        border: Border.all(color: AppColors.outline(context), width: 0.5),
      ),
      'th': Style(
        backgroundColor: primary,
        color: Colors.white,
        padding: HtmlPaddings.all(8),
      ),
      'td': Style(padding: HtmlPaddings.all(8)),
    };
  }
}
