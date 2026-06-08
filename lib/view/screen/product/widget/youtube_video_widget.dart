import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:webview_flutter/webview_flutter.dart';
class YoutubeVideoWidget extends StatelessWidget {
  final String? url;
  const YoutubeVideoWidget({Key? key, required this.url}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return url!.isNotEmpty ?
    Container(height: width/1.55,width:width,
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
        child:InAppWebView(
          initialData: InAppWebViewInitialData(
            data: Uri.dataFromString("""<html><body><iframe width="1920" height="1080" src="$url"  frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture" allowfullscreen></iframe></body></html>""", mimeType: 'text/html').toString(),
            mimeType: 'text/html',
            encoding: 'utf-8',
            // baseUrl: Uri.parse("about:blank"),
          ),
          initialOptions: InAppWebViewGroupOptions(
            crossPlatform: InAppWebViewOptions(
              javaScriptEnabled: true,
              useShouldOverrideUrlLoading: true,
              mediaPlaybackRequiresUserGesture: false,
            ),
          ),
        ),
        // WebView(
        //   initialUrl: Uri.dataFromString('<html><body><iframe width="1920" height="1080" src="$url"  frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture" allowfullscreen></iframe></body></html>', mimeType: 'text/html').toString(),
        //   javascriptMode: JavascriptMode.unrestricted,
        // ),
    ) :
    const SizedBox.shrink();
  }
}
