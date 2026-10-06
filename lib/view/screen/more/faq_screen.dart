import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/helper/config_api_log.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_card.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_state_views.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/custom_app_bar.dart';
import 'package:provider/provider.dart';
class FaqScreen extends StatefulWidget {
  final String? title;
  const FaqScreen({Key? key, required this.title}) : super(key: key);

  @override
  FaqScreenState createState() => FaqScreenState();
}

class FaqScreenState extends State<FaqScreen> {
  bool isExpanded = false;

  @override
  void initState() {
    super.initState();
    final faq = Provider.of<SplashProvider>(context, listen: false).configModel?.faq;
    ConfigApiLog.logScreenContent(
      screenTitle: widget.title ?? 'FAQ',
      configKey: 'faq',
      contentPreview: 'items: ${faq?.length ?? 0}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: Column(children: [
        CustomAppBar(title: widget.title),

        Provider.of<SplashProvider>(context).configModel!.faq != null && Provider.of<SplashProvider>(context).configModel!.faq!.isNotEmpty? Expanded(
          child: ListView.separated(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              itemCount: Provider.of<SplashProvider>(context).configModel!.faq!.length,
              separatorBuilder: (_, __) => const SizedBox(height: Dimensions.paddingSizeSmall),
              itemBuilder: (ctx, index){
                return  Consumer<SplashProvider>(
                  builder: (ctx, faq, child){
                    return Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: appCardDecoration(context),
                      child: Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          iconColor: Theme.of(context).primaryColor,
                          collapsedIconColor: AppColors.textMuted(context),
                          tilePadding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                          childrenPadding: const EdgeInsets.fromLTRB(
                              Dimensions.paddingSizeDefault, 0, Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault),
                          title: Text(faq.configModel!.faq![index].question!,
                              style: AppTextStyles.titleSmall.copyWith(color: AppColors.textPrimary(context))),
                          leading: Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft(context),
                              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                            ),
                            child: Icon(Icons.help_outline_rounded, size: 20, color: Theme.of(context).primaryColor),
                          ),
                          children: <Widget>[
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(faq.configModel!.faq![index].answer!,
                                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary(context)),
                                textAlign: TextAlign.justify,),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
        ): const Expanded(child: AppEmptyView(icon: Icons.help_outline_rounded))

      ],),
    );
  }
}
