
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';

class TitleRow extends StatelessWidget {
  final String? title;
  final Function? icon;
  final Function? onTap;
  final Duration? eventDuration;
  final bool? isDetailsPage;
  final bool isFlash;
  const TitleRow({Key? key, required this.title,this.icon, this.onTap, this.eventDuration, this.isDetailsPage, this.isFlash = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    int? days, hours, minutes, seconds;
    if (eventDuration != null) {
      days = eventDuration!.inDays;
      hours = eventDuration!.inHours - days * 24;
      minutes = eventDuration!.inMinutes - (24 * days * 60) - (hours * 60);
      seconds = eventDuration!.inSeconds - (24 * days * 60 * 60) - (hours * 60 * 60) - (minutes * 60);
    }

    return Container(
      decoration: isFlash? BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(Dimensions.paddingSizeExtraSmall)),
        color: Theme.of(context).primaryColor.withOpacity(.05),
      ):null,
      child: Row(
          children: [
            if (isFlash)
              Padding(
                padding: const EdgeInsets.only(left: Dimensions.paddingSizeExtraSmall),
                child: Image.asset(Images.flashDeal, scale: 4,),
              ),
            Expanded(
              child: Text(title!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                      color: ColorResources.getTextTitle(context))),
            ),
            if (eventDuration != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
                child: Row(children: [
                  const SizedBox(width: 5),
                  TimerBox(time: days, day: getTranslated('day', context),),
                  Text(':', style: TextStyle(color: Theme.of(context).primaryColor)),
                  TimerBox(time: hours, day: getTranslated('hour', context)),
                  Text(':', style: TextStyle(color: Theme.of(context).primaryColor)),
                  TimerBox(time: minutes, day: getTranslated('min', context)),
                  Text(':', style: TextStyle(color: Theme.of(context).primaryColor)),
                  TimerBox(time: seconds, day: getTranslated('sec', context)),
                  const SizedBox(width: 5),
                ]),
              ),
            if (icon != null)
              InkWell(
                onTap: icon as void Function()?,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Image.asset(
                    Images.filterImage,
                    height: Dimensions.iconSizeDefault,
                    width: Dimensions.iconSizeDefault,
                    color: ColorResources.getPrimary(context),
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.filter_list,
                      size: Dimensions.iconSizeDefault,
                      color: ColorResources.getPrimary(context),
                    ),
                  ),
                ),
              ),
            if (onTap != null && isFlash)
              InkWell(
                onTap: onTap as void Function()?,
                child: Stack(
                  children: [
                    Container(
                      width: MediaQuery.of(context).size.width / 8,
                      height: MediaQuery.of(context).size.width / 6.5,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(
                                Dimensions.paddingSizeExtraSmall),
                            bottomRight: Radius.circular(
                                Dimensions.paddingSizeExtraSmall)),
                        color: Theme.of(context).primaryColor.withOpacity(.3),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      right: 12,
                      top: 18,
                      bottom: 18,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          borderRadius:
                              const BorderRadius.all(Radius.circular(25)),
                          color: Theme.of(context).primaryColor,
                        ),
                        child: Icon(Icons.arrow_forward_outlined,
                            size: 15, color: Theme.of(context).cardColor),
                      ),
                    ),
                  ],
                ),
              )
            else if (onTap != null)
              InkWell(
                onTap: onTap as void Function()?,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isDetailsPage == null)
                      Text(getTranslated('VIEW_ALL', context)!,
                          style: AppTextStyles.labelMedium.copyWith(
                            color: Theme.of(context).primaryColor,
                          )),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: isDetailsPage == null
                          ? Theme.of(context).primaryColor
                          : Theme.of(context).hintColor,
                      size: Dimensions.iconSizeSmall,
                    ),
                  ],
                ),
              ),
          ]),
    );
  }
}

class TimerBox extends StatelessWidget {
  final int? time;
  final bool isBorder;
  final String? day;

  const TimerBox({Key? key, required this.time, this.isBorder = false, this.day}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width/9.5,height: MediaQuery.of(context).size.width/9.5,
      decoration: BoxDecoration(
        color: isBorder ? null : ColorResources.getPrimary(context),
        border: isBorder ? Border.all(width: 2, color: ColorResources.getPrimary(context)) : null,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center,crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(time! < 10 ? '0$time' : time.toString(),
              style: robotoRegular.copyWith(
                color: isBorder ? ColorResources.getPrimary(context) : Theme.of(context).highlightColor,
                fontSize: Dimensions.fontSizeSmall,
              ),
            ),
            Text(day!, style: titilliumRegular.copyWith(color: isBorder ?
            ColorResources.getPrimary(context) : Theme.of(context).highlightColor,
              fontSize: Dimensions.fontSizeSmall,)),
          ],
        ),
      ),
    );
  }
}
