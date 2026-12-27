import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:flutter_kit/flutter_kit.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:toml/toml.dart';
import 'package:flutter/services.dart' show rootBundle;

class Utils {
  static final Utils _instance = Utils._internal();

  factory Utils() {
    return _instance;
  }

  Utils._internal() {
    // init
  }

  TimeOfDay addMinutesToTimeOfDay(TimeOfDay time, int minutes) {
    final totalMinutes = time.hour * 60 + time.minute + minutes;

    return TimeOfDay(
      hour: (totalMinutes ~/ 60) % 24,
      minute: totalMinutes % 60,
    );
  }

  Future<void> checkForNewVersion(BuildContext context, String app) async {
    final rc = FirebaseRemoteConfig.instance;

    await rc.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: const Duration(
          seconds: 0,
        ), // keep for production: Duration(hours: 6)
      ),
    );

    await rc.setDefaults({
      "${app}_trigger_update": false,
      "${app}_version": "0.0.0",
      "${app}_version_suffix": 0,
    });
    await rc.fetchAndActivate();

    final info = await PackageInfo.fromPlatform();
    int curver = int.parse(info.buildNumber);
    String newverStr = rc.getString("${app}_version_suffix");
    int newver = int.tryParse(newverStr) ?? 0;
    if (newver > curver) {
      String newverName = rc.getString("${app}_version");

      String msg = "New version available: $newverName";
      if (kIsWeb) {
        msg += "\n\nKindly press the browser refresh button to update";
      } else {
        msg += "\n\nPlease contact admin for new version";
      }

      JWidgets().showMessage(context, msg);
    }
  }

  T convertRawToDatatype<T>(
    Map raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    Map<String, dynamic> map = Map<String, dynamic>.from(raw);
    return fromJson(map);
  }

  Map<String, dynamic> convertRawToJson(dynamic raw) {
    if (raw is Map) {
      Map<String, dynamic> map = Map<String, dynamic>.from(raw);
      return map;
    } else {
      throw Exception("Raw data is not a Map");
    }
  }

  DateTime convertDbKeyToTimestamp(String dbkey) {
    String datetimeElem = dbkey.replaceAll("^", ".");
    return DateTime.parse(datetimeElem);
  }

  Future<void> fetchFestivalIcons() async {
    if (festivalIcons.isEmpty) {
      List sevaListRaw = await FB().getList(path: "Settings/NityaSevaList");
      for (var sevaRaw in sevaListRaw) {
        Map<String, dynamic> sevaMap = Map<String, dynamic>.from(sevaRaw);
        festivalIcons.add({'name': sevaMap['name'], 'icon': sevaMap['icon']});
      }
    }
  }

  Future<void> fetchUserBasics() async {
    final String? u = await LS().read('userbasics');
    if (u != null) {
      _userbasics = UserBasics.fromJson(jsonDecode(u));
    } else {
      _userbasics = null;
    }
  }

  Future<UserBasics?> fetchOrGetUserBasics() async {
    if (_userbasics == null) {
      await fetchUserBasics();
    }
    return _userbasics;
  }

  String getFestivalIcon(String festival) {
    for (var seva in festivalIcons) {
      if (seva['name'] == festival) {
        return seva['icon'] ?? "assets/images/Logo/KrishnaLilaPark_square.png";
      }
    }
    return "";
  }

  final List<Color> darkColors = [
    Colors.lightGreen,
    Colors.redAccent,
    Colors.blueAccent,
    Colors.purpleAccent,
    Colors.pinkAccent,
    Colors.deepPurpleAccent,
    Colors.lightBlueAccent,
    Colors.indigoAccent,
    Colors.brown,
    Colors.blueGrey,
    Colors.grey,
    Colors.deepOrange,
    Colors.teal,
    Colors.cyan,
    Colors.orange,
  ];

  final List<Color> lightColors = [
    Colors.greenAccent,
    Colors.lightBlueAccent,
    Colors.lightGreenAccent,
    Colors.amberAccent,
    Colors.tealAccent,
    const Color.fromARGB(255, 153, 249, 249),
    Colors.limeAccent,
    Color.fromARGB(255, 255, 169, 169),
    const Color.fromARGB(255, 248, 139, 175),
    Color.fromARGB(255, 235, 124, 255),
  ];

  List<Map<String, String>> festivalIcons = [];
  UserBasics? _userbasics;

  Color getRandomDarkColor() {
    final random = Random();
    return darkColors[random.nextInt(darkColors.length)];
  }

  Color getRandomLightColor() {
    return lightColors[DateTime.now().millisecond % lightColors.length];
  }

  String formatIndianCurrency(int amount) {
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );
    final number = int.parse(
      amount.toString().replaceAll(RegExp(r'[^\d]'), ''),
    );
    return formatter.format(number);
  }

  String getUsername() {
    return _userbasics?.name ?? "";
  }

  UserBasics? getUserBasics() {
    return _userbasics;
  }

  void printType(dynamic value) {
    print("${value.runtimeType}: $value");
  }

  void resetUserBasics() {
    _userbasics = null;
  }

  Future<void> sendNotification({
    required String fcmToken,
    required String title,
    required String body,
    Map<String, String>? data,
  }) async {
    final response = await http.post(
      Uri.parse("https://sendnotification-26lx7cfwtq-uc.a.run.app"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'token': fcmToken,
        'title': title,
        'body': body,
        'data': data,
      }),
    );

    if (response.statusCode != 200) {
      print('Notification failed: ${response.body}');
    }
  }

  Future<void> sendNotificationToTopic({
    required String topic,
    required String title,
    required String body,
    Map<String, String>? data,
  }) async {
    final response = await http.post(
      Uri.parse("https://sendtopicnotification-26lx7cfwtq-uc.a.run.app"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'topic': topic,
        'title': title,
        'body': body,
        'data': data,
      }),
    );

    if (response.statusCode != 200) {
      print('Failed to send notification: ${response.body}');
    }
  }

  Future<void> sendWhatsAppMessage(String phoneNumber, String message) async {
    final url = Uri.parse(
      "https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}",
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      Toaster().error('Could not launch WhatsApp');
    }
  }

  Future<void> setUserBasics(UserBasics userbasics) async {
    _userbasics = userbasics;
    await LS().write('userbasics', jsonEncode(userbasics.toJson()));
  }

  // sample usage: Utils().tryExecute(() => File(path).delete());
  Future<T?> tryExecute<T>(FutureOr<T> Function() callback) async {
    try {
      return await callback();
    } catch (_) {
      return null;
    }
  }

  // return true if success, false if failed
  Future<bool> uploadFileToDrive(String path, String fileName) async {
    bool ret = true;

    // parse config
    final configFileStr = await rootBundle.loadString(
      'config/kcd-scanner-config.toml',
    );
    final config = TomlDocument.parse(configFileStr).toMap();
    final scriptUrl = config['gdrive_upload_url'] as String;
    print(scriptUrl);

    File file = File(path);

    // Read file as bytes and encode to Base64
    List<int> fileBytes = await file.readAsBytes();
    String base64File = base64Encode(fileBytes);

    try {
      final response = await http.post(
        Uri.parse(scriptUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'fileName': fileName,
          'mimeType': 'image/jpeg', // Change based on your file type
          'fileBase64': base64File,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 302) {
        // nothing to do
      } else {
        Toaster().error('Upload Failed');
        ret = false;
      }
    } catch (e) {
      Toaster().error("Failed to upload: ${e.toString()}");
      ret = false;
    }

    return ret;
  }

  String convertTimestampToDbKey(DateTime timestamp) {
    return timestamp.toIso8601String().replaceAll(".", "^");
  }

  bool isDateWeekend(DateTime date) {
    return date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
  }
}
