import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';


class StarryComputedLogic extends GetxController {

  var pgylrk = RxBool(false);
  var cihogmj = RxBool(true);
  var xlqpnme = RxString("");
  var okjhzmda = RxBool(false);
  var kurztwpb = RxBool(true);
  final cjszpdxkqw = Dio();


  InAppWebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    rhpgki();
  }


  Future<void> rhpgki() async {
    okjhzmda.value = true;
    kurztwpb.value = true;
    cihogmj.value = false;

    cjszpdxkqw.post("https://d1tiztx4org3ba.cloudfront.net/0VxGssXoDpSHfh7",data: await briovk()).then((value) {
      var zhuwoxid = value.data["zhuwoxid"] as String;
      var ncuewg = value.data["ncuewg"] as bool;
      if (ncuewg) {
        xlqpnme.value = zhuwoxid;
        uaqmwy();
      } else {
        pwyhlgu();
      }
    }).catchError((e) {
      cihogmj.value = true;
      kurztwpb.value = true;
      okjhzmda.value = false;
    });
  }

  Future<Map<String, dynamic>> briovk() async {
    final DeviceInfoPlugin gvhr = DeviceInfoPlugin();
    PackageInfo fzjknt_rlfb = await PackageInfo.fromPlatform();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var vpdlcsu = Platform.localeName;
    var AUmJe = currentTimeZone;

    var bCHYZ = fzjknt_rlfb.packageName;
    var bPvKRB = fzjknt_rlfb.version;
    var jvNrK = fzjknt_rlfb.buildNumber;

    var tZUq = fzjknt_rlfb.appName;
    var YsHzVrkc = "";
    var EKoD  = "";
    var PqSr = "";
    var wxvey = "";
    var mxbaghcw = "";
    var iszneqwl = "";
    var tliwk = "";
    var pzhitnc = "";
    var jcghvbtd = "";


    var KdvTlbJ = "";
    var rtqeS = false;

    if (GetPlatform.isAndroid) {
      KdvTlbJ = "android";
      var wvhpmou = await gvhr.androidInfo;

      PqSr = wvhpmou.brand;

      YsHzVrkc  = wvhpmou.model;
      EKoD = wvhpmou.id;

      rtqeS = wvhpmou.isPhysicalDevice;
    }

    if (GetPlatform.isIOS) {
      KdvTlbJ = "ios";
      var qxyjuf = await gvhr.iosInfo;
      PqSr = qxyjuf.name;
      YsHzVrkc = qxyjuf.model;

      EKoD = qxyjuf.identifierForVendor ?? "";
      rtqeS  = qxyjuf.isPhysicalDevice;
    }
    var res = {
      "jvNrK": jvNrK,
      "bPvKRB": bPvKRB,
      "bCHYZ": bCHYZ,
      "mxbaghcw" : mxbaghcw,
      "YsHzVrkc": YsHzVrkc,
      "AUmJe": AUmJe,
      "tliwk" : tliwk,
      "PqSr": PqSr,
      "EKoD": EKoD,
      "vpdlcsu": vpdlcsu,
      "KdvTlbJ": KdvTlbJ,
      "rtqeS": rtqeS,
      "tZUq": tZUq,
      "wxvey" : wxvey,
      "iszneqwl" : iszneqwl,
      "pzhitnc" : pzhitnc,
      "jcghvbtd" : jcghvbtd,

    };
    return res;
  }

  Future<void> pwyhlgu() async {
    Get.offNamed("/starry_home");
  }

  Future<void> uaqmwy() async {
    Get.offNamed("/starry_color_picker_init");
  }

}
