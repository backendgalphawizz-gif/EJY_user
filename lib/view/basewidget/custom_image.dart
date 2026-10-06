import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';

class CustomImage extends StatelessWidget {
  final String image;
  final double? height;
  final double? width;
  final BoxFit fit;
  final String placeholder;
  final double radius;

  const CustomImage({
    Key? key,
    required this.image,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.placeholder = Images.placeholder,
    this.radius = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Widget img = FadeInImage.assetNetwork(
      placeholder: placeholder,
      image: image,
      fit: fit,
      height: height,
      width: width,
      fadeInDuration: const Duration(milliseconds: 250),
      imageErrorBuilder: (c, o, s) => Container(
        height: height,
        width: width,
        color: ColorResources.getImageBg(context),
        alignment: Alignment.center,
        child: Image.asset(placeholder, height: height, width: width, fit: BoxFit.cover),
      ),
    );
    if (radius <= 0) return img;
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: img);
  }
}
