import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/provider/order_provider.dart';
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
        return InkWell(
          onTap: () => order.setPaymentMethod(index),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              width: fullWidth ? double.infinity : null,
              padding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeSmall,
                  vertical: Dimensions.paddingSizeExtraSmall),
              decoration: BoxDecoration(
                color: order.paymentMethodIndex == index? Theme.of(context).primaryColor.withOpacity(.5) : Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall),
                boxShadow: [BoxShadow(color: order.paymentMethodIndex == index?
                Theme.of(context).hintColor.withOpacity(.2):Theme.of(context).hintColor.withOpacity(.1), spreadRadius: 1, blurRadius: 1, offset: const Offset(0,1))]
              ),
              child: Row(children: [
                Checkbox(
                  shape: const CircleBorder(),
                  value: order.paymentMethodIndex == index,
                  activeColor: Theme.of(context).primaryColor,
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
