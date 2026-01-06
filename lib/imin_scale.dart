import 'dart:async';

import 'imin_scale_platform_interface.dart';

class IminScale {
  Future<String?> getPlatformVersion() {
    return IminScalePlatform.instance.getPlatformVersion();
  }

  Future<ServiceStream?> connectService() {
    return IminScalePlatform.instance.connectService();
  }

  Future<ResultStream?> getData() {
    return IminScalePlatform.instance.getData();
  }

  Future<void> disconnectService() {
    return IminScalePlatform.instance.disconnectService();
  }

  Future<void> cancelGetData() {
    return IminScalePlatform.instance.cancelGetData();
  }
}
