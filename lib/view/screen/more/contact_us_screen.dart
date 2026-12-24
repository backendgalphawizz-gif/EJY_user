import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_state_views.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/custom_app_bar.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsScreen extends StatelessWidget {
  final String? title;

  const ContactUsScreen({Key? key, this.title}) : super(key: key);

  static String? _clean(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return null;
    return trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final config = Provider.of<SplashProvider>(context).configModel;
    final details = config?.contactUsDetails;

    final companyName = _clean(details?.companyName);
    final phone = _clean(details?.phone) ?? _clean(config?.companyPhone);
    final email = _clean(details?.email) ?? _clean(config?.companyEmail);
    final address = _clean(details?.address);
    final whatsapp = _clean(details?.whatsapp);

    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: Column(
        children: [
          CustomAppBar(title: title ?? getTranslated('contact_us', context)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (companyName != null) ...[
                    Text(
                      companyName,
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: AppColors.textPrimary(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    Text(
                      getTranslated('contact_us', context) ?? 'Contact Us',
                      style: robotoRegular.copyWith(
                        color: Theme.of(context).hintColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: Dimensions.paddingSizeLarge),
                  ],
                  if (phone != null)
                    _ContactTile(
                      icon: Icons.phone_outlined,
                      label: getTranslated('PHONE_NO', context) ?? 'Phone',
                      value: phone,
                      onTap: () => _launchPhone(context, phone),
                    ),
                  if (email != null)
                    _ContactTile(
                      icon: Icons.email_outlined,
                      label: getTranslated('EMAIL', context) ?? 'Email',
                      value: email,
                      onTap: () => _launchEmail(context, email),
                    ),
                  if (whatsapp != null)
                    _ContactTile(
                      icon: Icons.chat_outlined,
                      label: 'WhatsApp',
                      value: whatsapp,
                      onTap: () => _launchWhatsApp(context, whatsapp),
                    ),
                  if (address != null)
                    _ContactTile(
                      icon: Icons.location_on_outlined,
                      label: getTranslated('address', context) ?? 'Address',
                      value: address,
                      onTap: null,
                    ),
                  if (phone == null &&
                      email == null &&
                      address == null &&
                      whatsapp == null)
                    const Padding(
                      padding: EdgeInsets.only(top: 48),
                      child: AppEmptyView(
                        compact: true,
                        icon: Icons.support_agent_rounded,
                        message: 'Contact details are not available.',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchPhone(BuildContext context, String phone) async {
    final digits = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri.parse('tel:$digits');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      _showLaunchError(context);
    }
  }

  Future<void> _launchEmail(BuildContext context, String email) async {
    final uri = Uri(
      scheme: 'mailto',
      path: email,
    );
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      _showLaunchError(context);
    }
  }

  Future<void> _launchWhatsApp(BuildContext context, String number) async {
    final digits = number.replaceAll(RegExp(r'[^\d]'), '');
    final uri = Uri.parse('https://wa.me/$digits');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      _showLaunchError(context);
    }
  }

  void _showLaunchError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open. Please try again.')),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _ContactTile({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = ColorResources.getPrimary(context);
    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
        vertical: Dimensions.paddingSizeSmall,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primarySoft(context),
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            ),
            child: Icon(icon, color: primary),
          ),
          const SizedBox(width: Dimensions.paddingSizeDefault),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: robotoBold.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: onTap != null
                        ? primary
                        : AppColors.textPrimary(context),
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(Icons.chevron_right_rounded, color: AppColors.textMuted(context)),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      child: Material(
        color: AppColors.surface(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
          side: BorderSide(color: AppColors.outline(context)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: content,
        ),
      ),
    );
  }
}
