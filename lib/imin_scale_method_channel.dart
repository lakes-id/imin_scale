import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:imin_scale/scale_result.dart';

import 'imin_scale_platform_interface.dart';

/// An implementation of [IminScalePlatform] that uses method channels.
class MethodChannelIminScale extends IminScalePlatform {
  static const int _timeoutSeconds = 5;

  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('imin_scale');
  @visibleForTesting
  final serviceMethodChannel = const MethodChannel('imin_scale_service');
  @visibleForTesting
  final resultMethodChannel = const MethodChannel('imin_scale_result');

  ServiceStreamController? serviceStreamController;
  ResultStreamController? resultStreamController;

  Duration get _timeoutDuration => Duration(seconds: _timeoutSeconds);

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }

  @override
  Future<ServiceStream?> connectService() async {
    serviceStreamController ??= ServiceStreamController.broadcast();
    var controller = serviceStreamController;
    serviceMethodChannel.setMethodCallHandler(null);
    serviceMethodChannel.setMethodCallHandler((call) async {
      if (controller == null) return;
      switch (call.method) {
        case "onServiceConnected":
          controller.sink.add(true);
          break;
        case "onServiceDisconnect":
          controller.sink.add(false);
          break;
        default:
      }
    });
    final result =
        await methodChannel.invokeMethod<bool>('connectService').timeout(_timeoutDuration, onTimeout: () => false) ?? false;
    return result && controller != null ? controller.stream : null;
  }

  @override
  Future<ResultStream?> getData() async {
    resultStreamController ??= ResultStreamController.broadcast();
    var controller = resultStreamController;
    resultMethodChannel.setMethodCallHandler(null);
    resultMethodChannel.setMethodCallHandler((call) async {
      if (controller == null) return;
      switch (call.method) {
        case "getResult":
          var r = await call.arguments;
          controller.sink.add(WeightScaleResult(net: r["net"], tare: r["tare"], isStable: r["isStable"]));
          break;
        case "getStatus":
          var r = await call.arguments;
          controller.sink.add(
            WeightStatusScaleResult(
              isLightWeight: r["isLightWeight"],
              overload: r["overload"],
              clearZeroErr: r["clearZeroErr"],
              calibrationErr: r["calibrationErr"],
            ),
          );
          break;
        case "getPrice":
          var r = await call.arguments;
          controller.sink.add(
            WeightPriceScaleResult(
              net: r["net"],
              tare: r["tare"],
              unit: r["unit"],
              unitPrice: r["unitPrice"],
              totalPrice: r["totalPrice"],
              isStable: r["isStable"],
              isLightWeight: r["isLightWeight"],
            ),
          );
          break;
        default:
      }
    });
    final result =
        await methodChannel.invokeMethod<bool>('getData').timeout(_timeoutDuration, onTimeout: () => false) ?? false;
    return result && controller != null ? controller.stream : null;
  }

  @override
  Future<void> disconnectService() async {
    serviceMethodChannel.setMethodCallHandler(null);
    serviceStreamController?.close();
    serviceStreamController = null;
    await methodChannel.invokeMethod<void>('disconnectService').timeout(_timeoutDuration, onTimeout: () => null);
  }

  @override
  Future<void> cancelGetData() async {
    resultMethodChannel.setMethodCallHandler(null);
    resultStreamController?.close();
    resultStreamController = null;
    await methodChannel.invokeMethod<void>('cancelGetData').timeout(_timeoutDuration, onTimeout: () => null);
  }
}
