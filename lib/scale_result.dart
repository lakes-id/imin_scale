sealed class BaseScaleResult {}

class WeightScaleResult extends BaseScaleResult {
  int net;
  int tare;
  bool isStable;

  WeightScaleResult({required this.net, required this.tare, required this.isStable});
}

class WeightStatusScaleResult extends BaseScaleResult {
  bool isLightWeight;
  bool overload;
  bool clearZeroErr;
  bool calibrationErr;

  WeightStatusScaleResult({
    required this.isLightWeight,
    required this.overload,
    required this.clearZeroErr,
    required this.calibrationErr,
  });
}

class WeightPriceScaleResult extends BaseScaleResult {
  int net;
  int tare;
  int unit;
  String? unitPrice;
  String? totalPrice;
  bool isStable;
  bool isLightWeight;

  WeightPriceScaleResult({
    required this.net,
    required this.tare,
    required this.unit,
    this.unitPrice,
    this.totalPrice,
    required this.isStable,
    required this.isLightWeight,
  });
}
