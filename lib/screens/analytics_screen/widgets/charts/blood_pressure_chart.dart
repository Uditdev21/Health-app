import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;
import 'package:health/models/blood_pressure_reading.dart';

class BloodPressureChart extends StatelessWidget {
  final List<BloodPressureReading> readings;

  const BloodPressureChart({super.key, required this.readings});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return CustomPaint(
          size: Size(constraints.maxWidth, constraints.maxHeight),
          painter: BloodPressureChartPainter(
            readings: readings,
            context: context,
          ),
        );
      },
    );
  }
}

class BloodPressureChartPainter extends CustomPainter {
  final List<BloodPressureReading> readings;
  final BuildContext context;

  BloodPressureChartPainter({required this.readings, required this.context});

  @override
  void paint(Canvas canvas, Size size) {
    if (readings.length < 2) return;

    final width = size.width;
    final height = size.height;
    final horizontalPadding = width * 0.05;
    final availableWidth = width - (horizontalPadding * 2);
    final verticalPadding = height * 0.1;
    final availableHeight = height - (verticalPadding * 2);

    int maxSystolic =
        readings.map((r) => r.systolic).reduce((a, b) => a > b ? a : b);
    int minDiastolic =
        readings.map((r) => r.diastolic).reduce((a, b) => a < b ? a : b);

    minDiastolic = math.max(30, minDiastolic - 10);
    maxSystolic = math.min(220, maxSystolic + 10);

    final textPainter = TextPainter(
      textAlign: TextAlign.right,
      textDirection: ui.TextDirection.ltr,
    );

    final labelPaint = Paint()
      ..color = Theme.of(context).colorScheme.onSurface.withOpacity(0.3)
      ..strokeWidth = 0.5;

    final pressureStep = ((maxSystolic - minDiastolic) / 5).ceil();
    for (int i = 0; i <= 5; i++) {
      final pressure = minDiastolic + (pressureStep * i);
      final y = verticalPadding +
          availableHeight *
              (1 - (pressure - minDiastolic) / (maxSystolic - minDiastolic));

      canvas.drawLine(
        Offset(horizontalPadding, y),
        Offset(width - horizontalPadding, y),
        labelPaint,
      );

      textPainter.text = TextSpan(
        text: pressure.toString(),
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          fontSize: 10,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(horizontalPadding - textPainter.width - 5,
            y - textPainter.height / 2),
      );
    }

    final timeFormat = DateFormat('HH:mm');
    final timeStep = readings.length > 1 ? (readings.length / 4).ceil() : 1;

    final sortedReadings = List<BloodPressureReading>.from(readings)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    for (int i = 0; i < sortedReadings.length; i += timeStep) {
      if (i >= sortedReadings.length) continue;

      final x = horizontalPadding +
          (i / (sortedReadings.length - 1)) * availableWidth;
      final time = timeFormat.format(sortedReadings[i].timestamp);

      textPainter.text = TextSpan(
        text: time,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          fontSize: 10,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, height - verticalPadding + 5),
      );
    }

    final systolicPoints = <Offset>[];
    final diastolicPoints = <Offset>[];

    for (int i = 0; i < sortedReadings.length; i++) {
      final reading = sortedReadings[i];
      final x = horizontalPadding +
          (i / (sortedReadings.length - 1)) * availableWidth;

      final ySystolic = verticalPadding +
          availableHeight *
              (1 -
                  (reading.systolic - minDiastolic) /
                      (maxSystolic - minDiastolic));
      final yDiastolic = verticalPadding +
          availableHeight *
              (1 -
                  (reading.diastolic - minDiastolic) /
                      (maxSystolic - minDiastolic));

      systolicPoints.add(Offset(x, ySystolic));
      diastolicPoints.add(Offset(x, yDiastolic));
    }

    final systolicPaint = Paint()
      ..color = Colors.red
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final diastolicPaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < systolicPoints.length - 1; i++) {
      canvas.drawLine(systolicPoints[i], systolicPoints[i + 1], systolicPaint);
      canvas.drawLine(
          diastolicPoints[i], diastolicPoints[i + 1], diastolicPaint);
    }

    final systolicDotPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    final diastolicDotPaint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;

    final dotOutlinePaint = Paint()
      ..color = Theme.of(context).colorScheme.surface
      ..style = PaintingStyle.fill;

    for (int i = 0; i < systolicPoints.length; i++) {
      canvas.drawCircle(systolicPoints[i], 5, dotOutlinePaint);
      canvas.drawCircle(systolicPoints[i], 4, systolicDotPaint);

      canvas.drawCircle(diastolicPoints[i], 5, dotOutlinePaint);
      canvas.drawCircle(diastolicPoints[i], 4, diastolicDotPaint);

      canvas.drawLine(
          systolicPoints[i],
          diastolicPoints[i],
          Paint()
            ..color = Colors.purple.withOpacity(0.3)
            ..strokeWidth = 1);

      textPainter.text = TextSpan(
        text: sortedReadings[i].systolic.toString(),
        style: const TextStyle(
          color: Colors.red,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(systolicPoints[i].dx - textPainter.width / 2,
            systolicPoints[i].dy - textPainter.height - 5),
      );

      textPainter.text = TextSpan(
        text: sortedReadings[i].diastolic.toString(),
        style: const TextStyle(
          color: Colors.blue,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(diastolicPoints[i].dx - textPainter.width / 2,
            diastolicPoints[i].dy + 5),
      );
    }

    final legendX = width - horizontalPadding - 80;
    final legendY = verticalPadding + 20.0;

    canvas.drawCircle(Offset(legendX, legendY), 4, systolicDotPaint);
    textPainter.text = const TextSpan(
      text: 'Systolic',
      style: TextStyle(
        color: Colors.red,
        fontSize: 10,
      ),
    );
    textPainter.layout();
    textPainter.paint(
        canvas, Offset(legendX + 8, legendY - textPainter.height / 2));

    canvas.drawCircle(Offset(legendX, legendY + 20), 4, diastolicDotPaint);
    textPainter.text = const TextSpan(
      text: 'Diastolic',
      style: TextStyle(
        color: Colors.blue,
        fontSize: 10,
      ),
    );
    textPainter.layout();
    textPainter.paint(
        canvas, Offset(legendX + 8, legendY + 20 - textPainter.height / 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
