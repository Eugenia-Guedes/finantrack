import 'dart:math' as math;

class ChartScale {
  final double maxY;
  final double interval;

  const ChartScale({required this.maxY, required this.interval});
}

class ChartScaleCalculator {
  const ChartScaleCalculator._();

  static ChartScale calculate(Iterable<double> values) {
    var maximum = 0.0;

    for (final value in values) {
      if (value.isFinite && value > maximum) {
        maximum = value;
      }
    }

    if (maximum <= 0) {
      return const ChartScale(maxY: 100, interval: 25);
    }

    final rawInterval = maximum / 4;

    final magnitude = math
        .pow(10, (math.log(rawInterval) / math.ln10).floor())
        .toDouble();

    final normalized = rawInterval / magnitude;

    double interval;

    if (normalized <= 1) {
      interval = magnitude;
    } else if (normalized <= 2) {
      interval = 2 * magnitude;
    } else if (normalized <= 2.5) {
      interval = 2.5 * magnitude;
    } else if (normalized <= 5) {
      interval = 5 * magnitude;
    } else {
      interval = 10 * magnitude;
    }

    interval = math.max(interval, 0.01);

    final maxY = (maximum / interval).ceil() * interval;

    return ChartScale(maxY: maxY, interval: interval);
  }

  static String formatAxisValue(double value) {
    if (value == 0) {
      return '0';
    }

    if (value.abs() >= 1000000000) {
      return '${_formatNumber(value / 1000000000)} bi';
    }

    if (value.abs() >= 1000000) {
      return '${_formatNumber(value / 1000000)} mi';
    }

    if (value.abs() >= 1000) {
      return '${_formatNumber(value / 1000)} mil';
    }

    return _formatNumber(value);
  }

  static String _formatNumber(double value) {
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '')
        .replaceAll('.', ',');
  }
}
