import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/provider/order_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:provider/provider.dart';

class CustomCheckBox extends StatelessWidget {
  final int index;
  final bool isDigital;
  final String? icon;
  final bool fullWidth;
  const CustomCheckBox({
    Key? key,
    required this.index,
    this.isDigital = false,
    this.icon,
    this.fullWidth = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, order, child) {
        final bool selected = order.paymentMethodIndex == index;
        final Color primary = Theme.of(context).primaryColor;
        return Padding(
          padding: const EdgeInsets.all(6.0),
          child: InkWell(
            onTap: () => order.setPaymentMethod(index),
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: fullWidth ? double.infinity : null,
              padding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeSmall,
                  vertical: Dimensions.paddingSizeExtraSmall),
              decoration: BoxDecoration(
                color: selected ? AppColors.primarySoft(context) : AppColors.surface(context),
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                border: Border.all(
                  color: selected ? primary : AppColors.outline(context),
                  width: selected ? 1.4 : 1,
                ),
              ),
              child: Row(children: [
                Checkbox(
                  shape: const CircleBorder(),
                  value: selected,
                  activeColor: primary,
                  onChanged: (bool? isChecked) => order.setPaymentMethod(index),
                ),
                if (fullWidth)
                  Expanded(
                    child: Image.asset(
                      icon!,
                      height: 36,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerLeft,
                    ),
                  )
                else
                  SizedBox(width: 100, child: Image.asset(icon!)),
              ]),
            ),
          ),
        );
      },
    );
  }
}
