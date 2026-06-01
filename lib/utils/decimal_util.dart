

class DecimalUtil {
  static String getDecimalPart(double value) {
    return value.toStringAsFixed(2).split('.').last;
  }
}