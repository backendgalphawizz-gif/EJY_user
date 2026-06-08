import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_sixvalley_ecommerce/helper/app_system_ui.dart';
import 'package:flutter_sixvalley_ecommerce/helper/config_api_log.dart';
import 'package:flutter_sixvalley_ecommerce/helper/html_brand_styles.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/custom_app_bar.dart';

class HtmlViewScreen extends StatelessWidget {
  final String? title;
  final String? url;
  final String? configKey;

  const HtmlViewScreen({
    Key? key,
    required this.url,
    required this.title,
    this.configKey,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const primary = AppColors.brandPrimary;
    final html = HtmlBrandStyles.normalizeColors(url, primary);

    ConfigApiLog.logScreenContent(
      screenTitle: title ?? '',
      configKey: configKey ?? 'html_content',
      contentPreview: url,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.brand,
      child: Scaffold(
        backgroundColor: Theme.of(context).cardColor,
        body: Column(
          children: [
            CustomAppBar(title: title),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                physics: const BouncingScrollPhysics(),
                child: Html(
                  data: html,
                  style: HtmlBrandStyles.contentStyles(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
