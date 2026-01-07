import 'package:flutter/material.dart';
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:imin_scale/imin_scale.dart';
import 'package:imin_scale/scale_result.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _platformVersion = 'Unknown';
  bool _serviceConnected = false;
  int _weight = 0;
  final _iminScalePlugin = IminScale();

  void _init() async {
    (await _iminScalePlugin.connectService())?.listen((event) async {
      print(event);
      _serviceConnected = event;
      if (event) {
        (await _iminScalePlugin.getData())?.listen((event) {
          print(event);
          switch (event) {
            case WeightScaleResult():
              print("${event.net} ${event.tare} ${event.isStable}");
              _weight = event.net;
              if (mounted) setState(() {});
              break;
            case WeightStatusScaleResult():
              print("${event.isLightWeight} ${event.overload} ${event.clearZeroErr} ${event.calibrationErr}");
              break;
            case WeightPriceScaleResult():
              print(
                "${event.net} ${event.tare} ${event.unit} ${event.unitPrice} ${event.totalPrice} ${event.isStable} ${event.isLightWeight}",
              );
              break;
          }
        });
      }
    });

    Future.delayed(Duration(seconds: 5), () async {
      await _iminScalePlugin.cancelGetData();
      await Future.delayed(Duration(seconds: 3));
      await _iminScalePlugin.disconnectService();
    });
  }

  @override
  void initState() {
    super.initState();
    initPlatformState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      _init();
    });
  }

  // Platform messages are asynchronous, so we initialize in an async method.
  Future<void> initPlatformState() async {
    String platformVersion;
    // Platform messages may fail, so we use a try/catch PlatformException.
    // We also handle the message potentially returning null.
    try {
      platformVersion = await _iminScalePlugin.getPlatformVersion() ?? 'Unknown platform version';
    } on PlatformException {
      platformVersion = 'Failed to get platform version.';
    }

    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
    if (!mounted) return;

    setState(() {
      _platformVersion = platformVersion;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Plugin example app')),
        body: Center(child: Column(children: [Text('Running on: $_platformVersion\n'), Text(_weight.toString())])),
      ),
    );
  }
}
