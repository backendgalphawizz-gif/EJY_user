import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_sixvalley_ecommerce/helper/api_config.dart';
import 'package:flutter_sixvalley_ecommerce/helper/booking_status_helper.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/provider/notification_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/plan_provider.dart';
import 'package:flutter_sixvalley_ecommerce/view/ServiceHistory/service_history_detail_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/order/order_details_screen.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

/// Android notification channel (must match AndroidManifest meta-data).
/// Bumped to v2 so the custom ringer sound is applied on devices that
/// already created the old channel without a custom sound.
const String kNotificationChannelId = 'ejy_high_importance_channel_v2';
const String kNotificationChannelName = 'EJY Notifications';
const String kNotificationSoundResource = 'business_ringer_lucky';
const String kNotificationSoundFile = 'business_ringer_lucky.mp3';

class NotificationPayload {
  final String? title;
  final String? body;
  final String? payload;
  final String? imageUrl;
  final String? type;
  final String? bookingId;
  final String? bookingStatus;
  final String? bookingStatusLabel;

  NotificationPayload({
    this.title,
    this.body,
    this.payload,
    this.imageUrl,
    this.type,
    this.bookingId,
    this.bookingStatus,
    this.bookingStatusLabel,
  });

  bool get isBooking => type == 'booking' && bookingId != null;

  /// Local-notification tap payload. Booking taps stay distinct from orders.
  String? get tapPayload {
    if (isBooking) return 'booking:$bookingId';
    return payload;
  }

  static NotificationPayload fromRemoteMessage(RemoteMessage message) {
    final data = message.data;
    final notification = message.notification;

    final type = _string(data['type']);
    final bookingId = _string(data['booking_id']);
    final bookingStatus = _string(data['booking_status']);
    final bookingStatusLabel = _string(data['booking_status_label']);
    final isBooking = type == 'booking';

    String? title = _string(data['title']) ?? notification?.title;
    String? body = _string(data['body']) ??
        notification?.body ??
        (isBooking ? bookingStatusLabel : null);
    String? payload = isBooking
        ? null
        : _string(data['order_id']) ??
            _string(data['id']) ??
            _string(data['payload']) ??
            notification?.titleLocKey;
    if (isBooking && (title == null || title.isEmpty)) {
      title = 'Booking update';
    }

    String? image = _string(data['image']);
    if (image != null && image.isNotEmpty && !image.startsWith('http')) {
      image =
          '${ApiConfig.defaultBaseUrl}/storage/app/public/notification/$image';
    }
    if (image == null || image.isEmpty) {
      if (Platform.isAndroid) {
        image = notification?.android?.imageUrl;
      } else if (Platform.isIOS) {
        image = notification?.apple?.imageUrl;
      }
    }
    if (image != null &&
        image.isNotEmpty &&
        !image.startsWith('http')) {
      image =
          '${ApiConfig.defaultBaseUrl}/storage/app/public/notification/$image';
    }

    return NotificationPayload(
      title: title ?? 'EJY',
      body: body ?? '',
      payload: payload,
      imageUrl: image,
      type: type,
      bookingId: bookingId,
      bookingStatus: bookingStatus,
      bookingStatusLabel: bookingStatusLabel,
    );
  }

  static String? _string(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}

class MyNotification {
  static bool _localNotificationsReady = false;

  static Future<void> initialize(
      FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin) async {
    await _initLocalNotifications(flutterLocalNotificationsPlugin);
    _registerForegroundListeners(flutterLocalNotificationsPlugin);
  }

  static Future<void> requestPermissions() async {
    await FirebaseMessaging.instance.setAutoInitEnabled(true);

    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
    if (kDebugMode) {
      print('FCM permission: ${settings.authorizationStatus}');
    }

    if (Platform.isIOS) {
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    if (Platform.isAndroid) {
      final androidPlugin = flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
    }
  }

  static Future<void> _initLocalNotifications(
      FlutterLocalNotificationsPlugin fln) async {
    if (_localNotificationsReady) return;

    if (Platform.isAndroid) {
      final androidPlugin =
          fln.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          kNotificationChannelId,
          kNotificationChannelName,
          description: 'Booking, orders and app alerts',
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
          sound: RawResourceAndroidNotificationSound(kNotificationSoundResource),
        ),
      );
    }

    const androidInitialize = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOSInitialize = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initializationsSettings = InitializationSettings(
      android: androidInitialize,
      iOS: iOSInitialize,
    );

    await fln.initialize(
      initializationsSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        _handleNotificationTap(response.payload);
      },
    );

    _localNotificationsReady = true;
  }

  static void _registerForegroundListeners(
      FlutterLocalNotificationsPlugin fln) {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('FCM foreground: ${message.messageId} data=${message.data}');
      }
      if (NotificationPayload.fromRemoteMessage(message).isBooking) {
        _refreshBookings();
      }
      _refreshNotificationList();
      showFromRemoteMessage(message, fln);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('FCM opened from background: ${message.messageId}');
      }
      _refreshNotificationList();
      _openFromRemoteMessage(message);
    });
  }

  static Future<void> _refreshNotificationList() async {
    final context = Get.context;
    if (context == null) return;
    try {
      await Provider.of<NotificationProvider>(context, listen: false)
          .initNotificationList(context);
    } catch (e) {
      if (kDebugMode) print('Notification list refresh failed: $e');
    }
  }

  static Future<void> _refreshBookings() async {
    final context = Get.context;
    if (context == null) return;
    try {
      await Provider.of<PlanProvider>(context, listen: false)
          .initServiceHistoryList(context);
    } catch (e) {
      if (kDebugMode) print('Booking refresh failed: $e');
    }
  }

  static Future<void> openBooking(String bookingId) async {
    await _refreshBookings();
    final context = Get.context;
    final nav = Get.navigator;
    if (context == null || nav == null) return;
    final item = BookingStatusHelper.find(
      Provider.of<PlanProvider>(context, listen: false).serviceList,
      bookingId,
    );
    if (item == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('Booking not found')),
      );
      return;
    }
    nav.push(
      MaterialPageRoute(
        builder: (_) => ServiceHistoryDetailScreen(serviceHistoryData: item),
      ),
    );
  }

  static void _handleNotificationTap(String? payload) {
    if (payload == null || payload.isEmpty) return;
    if (payload.startsWith('booking:')) {
      final bookingId = payload.substring('booking:'.length).trim();
      if (bookingId.isEmpty) return;
      openBooking(bookingId);
      return;
    }
    final orderId = int.tryParse(payload);
    if (orderId == null) return;
    final nav = Get.navigator;
    if (nav == null) return;
    nav.push(
      MaterialPageRoute(
        builder: (context) => OrderDetailsScreen(
          orderId: orderId,
          orderType: 'default',
        ),
      ),
    );
  }

  static void _openFromRemoteMessage(RemoteMessage message) {
    final payload = NotificationPayload.fromRemoteMessage(message);
    _handleNotificationTap(payload.tapPayload);
  }

  static Future<void> showFromRemoteMessage(
    RemoteMessage message,
    FlutterLocalNotificationsPlugin fln,
  ) async {
    await _initLocalNotifications(fln);
    final parsed = NotificationPayload.fromRemoteMessage(message);
    if ((parsed.title == null || parsed.title!.isEmpty) &&
        (parsed.body == null || parsed.body!.isEmpty)) {
      return;
    }
    await _showParsedNotification(parsed, fln);
  }

  static Future<void> _showParsedNotification(
    NotificationPayload parsed,
    FlutterLocalNotificationsPlugin fln,
  ) async {
    final title = parsed.title ?? 'EJY';
    final body = parsed.body ?? '';
    final orderID = parsed.tapPayload;
    final image = parsed.imageUrl;

    final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    if (image != null && image.isNotEmpty) {
      try {
        await showBigPictureNotificationHiddenLargeIcon(
          title,
          body,
          orderID,
          image,
          fln,
          notificationId,
        );
        return;
      } catch (e) {
        if (kDebugMode) print('Big picture notification failed: $e');
      }
    }
    await showBigTextNotification(title, body, orderID, fln, notificationId);
  }

  static Future<void> showBigTextNotification(
    String? title,
    String body,
    String? orderID,
    FlutterLocalNotificationsPlugin fln,
    int notificationId,
  ) async {
    final bigTextStyleInformation = BigTextStyleInformation(
      body,
      htmlFormatBigText: true,
      contentTitle: title,
      htmlFormatContentTitle: true,
    );
    final androidPlatformChannelSpecifics = AndroidNotificationDetails(
      kNotificationChannelId,
      kNotificationChannelName,
      importance: Importance.max,
      priority: Priority.high,
      styleInformation: bigTextStyleInformation,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound(kNotificationSoundResource),
      icon: '@mipmap/ic_launcher',
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: kNotificationSoundFile,
    );
    final platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iosDetails,
    );
    await fln.show(
      notificationId,
      title,
      body,
      platformChannelSpecifics,
      payload: orderID,
    );
  }

  static Future<void> showBigPictureNotificationHiddenLargeIcon(
    String? title,
    String? body,
    String? orderID,
    String image,
    FlutterLocalNotificationsPlugin fln,
    int notificationId,
  ) async {
    final largeIconPath = await _downloadAndSaveFile(image, 'largeIcon');
    final bigPicturePath = await _downloadAndSaveFile(image, 'bigPicture');
    final bigPictureStyleInformation = BigPictureStyleInformation(
      FilePathAndroidBitmap(bigPicturePath),
      hideExpandedLargeIcon: true,
      contentTitle: title,
      htmlFormatContentTitle: true,
      summaryText: body,
      htmlFormatSummaryText: true,
    );
    final androidPlatformChannelSpecifics = AndroidNotificationDetails(
      kNotificationChannelId,
      kNotificationChannelName,
      largeIcon: FilePathAndroidBitmap(largeIconPath),
      priority: Priority.high,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound(kNotificationSoundResource),
      styleInformation: bigPictureStyleInformation,
      importance: Importance.max,
      icon: '@mipmap/ic_launcher',
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: kNotificationSoundFile,
    );
    final platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iosDetails,
    );
    await fln.show(
      notificationId,
      title,
      body,
      platformChannelSpecifics,
      payload: orderID,
    );
  }

  static Future<String> _downloadAndSaveFile(String url, String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    final filePath = '${directory.path}/$fileName';
    final response =
        await Dio().get(url, options: Options(responseType: ResponseType.bytes));
    final file = File(filePath);
    await file.writeAsBytes(response.data);
    return filePath;
  }
}

/// Background / terminated — must be top-level.
@pragma('vm:entry-point')
Future<void> myBackgroundMessageHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  if (kDebugMode) {
    print('FCM background: ${message.messageId} data=${message.data}');
  }

  // Android already shows messages that carry a notification payload.
  if (message.notification != null) return;

  try {
    final fln = FlutterLocalNotificationsPlugin();
    await MyNotification.showFromRemoteMessage(message, fln);
  } catch (e) {
    if (kDebugMode) print('Background notification error: $e');
  }
}
