import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';

class HtmlBrandStyles {
  HtmlBrandStyles._();

  /// Replaces admin-panel reds in HTML so they match the app header.
  static String normalizeColors(String? html, Color primary) {
    if (html == null || html.isEmpty) return '';
    final hex =
        '#${primary.value.toRadixString(16).padLeft(8, '0').substring(2)}';
    return html.replaceAll(
      RegExp(
        r'#(?:ff3030|dc3545|e50019|bf3526|ff5555|f44336|c62828|b71c1c|'
        r'e53935|d32f2f|ff0000)',
        caseSensitive: false,
      ),
      hex,
    );
  }

  static Map<String, Style> contentStyles(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return {
      'body': Style(
        margin: Margins.zero,
        padding: HtmlPaddings.zero,
        color: Colors.black87,
        fontSize: FontSize(15),
        lineHeight: const LineHeight(1.5),
      ),
      'p': Style(margin: Margins.only(bottom: 10)),
      'a': Style(color: primary, textDecoration: TextDecoration.none),
      'h1': Style(color: Colors.black87, fontWeight: FontWeight.bold),
      'h2': Style(color: Colors.black87, fontWeight: FontWeight.bold),
      'h3': Style(color: Colors.black87, fontWeight: FontWeight.bold),
      'strong': Style(color: Colors.black87, fontWeight: FontWeight.bold),
      'div': Style(backgroundColor: Colors.transparent),
      'table': Style(
        backgroundColor: Colors.transparent,
        border: Border.all(color: Colors.grey.shade300, width: 0.5),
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
