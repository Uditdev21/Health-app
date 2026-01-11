import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:health/models/heart_rate_reading.dart';

class HeartRateArrowChart extends StatelessWidget {
  final List<HeartRateReading> readings;

  const HeartRateArrowChart({super.key, required this.readings});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return CustomPaint(
          size: Size(constraints.maxWidth, constraints.maxHeight),
          painter: HeartRateArrowPainter(
            readings: readings,
            minY: 40,
            maxY: 200,
            context: context,
          ),
        );
      },
    );
  }
}

class HeartRateArrowPainter extends CustomPainter {
  final List<HeartRateReading> readings;
  final double minY;
  final double maxY;
  final BuildContext context;

  HeartRateArrowPainter({
    required this.readings,
    required this.minY,
    required this.maxY,
    required this.context,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (readings.length < 2) return;

    final width = size.width;
    final height = size.height;
    final horizontalPadding = width * 0.05;
    final availableWidth = width - (horizontalPadding * 2);
    final verticalPadding = height * 0.1;
    final availableHeight = height - (verticalPadding * 2);

    final textPainter = TextPainter(
      textAlign: TextAlign.right,
      textDirection: ui.TextDirection.ltr,
    );

    final labelPaint = Paint()
      ..color = Theme.of(context).colorScheme.onSurface.withOpacity(0.3)
      ..strokeWidth = 0.5;

    const gridLineCount = 5;
    for (int i = 0; i <= gridLineCount; i++) {
      final y = verticalPadding + availableHeight * (1 - i / gridLineCount);
      final heartRate = minY + (maxY - minY) * i / gridLineCount;

      canvas.drawLine(
        Offset(horizontalPadding, y),
        Offset(width - horizontalPadding, y),
        labelPaint,
      );

      textPainter.text = TextSpan(
        text: heartRate.round().toString(),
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

    for (int i = 0; i < readings.length; i += timeStep) {
      if (i >= readings.length) continue;

      final x =
          horizontalPadding + (i / (readings.length - 1)) * availableWidth;
      final time = timeFormat.format(readings[i].timestamp);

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

    for (int i = 0; i < readings.length - 1; i++) {
      final startBpm = readings[i].bpm.toDouble();
      final endBpm = readings[i + 1].bpm.toDouble();

      final startX =
          horizontalPadding + (i / (readings.length - 1)) * availableWidth;
      final endX = horizontalPadding +
          ((i + 1) / (readings.length - 1)) * availableWidth;

      final startY = verticalPadding +
          availableHeight * (1 - (startBpm - minY) / (maxY - minY));
      final endY = verticalPadding +
          availableHeight * (1 - (endBpm - minY) / (maxY - minY));

      final arrowColor = endBpm > startBpm
          ? Colors.red
          : endBpm < startBpm
              ? Colors.green
              : Theme.of(context).colorScheme.primary;

      final arrowPaint = Paint()
        ..color = arrowColor
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;

      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        arrowPaint,
      );

      const arrowHeadSize = 6.0;
      const angleOffset = 2.5;
      final angle =
          (endBpm == startBpm) ? 0.0 : (endBpm > startBpm ? -0.3 : 0.3);

      final path = Path();
      path.moveTo(
        endX - arrowHeadSize * math.cos(angle),
        endY - arrowHeadSize * math.sin(angle),
      );
      path.lineTo(endX, endY);
      path.lineTo(
        endX - arrowHeadSize * math.cos(angle + angleOffset),
        endY - arrowHeadSize * math.sin(angle + angleOffset),
      );

      final arrowHeadPaint = Paint()
        ..color = arrowColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      canvas.drawPath(path, arrowHeadPaint);

      final pointPaint = Paint()
        ..color = Theme.of(context).colorScheme.surface
        ..style = PaintingStyle.fill;

      final circlePaint = Paint()
        ..color = arrowColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      canvas.drawCircle(Offset(startX, startY), 4, pointPaint);
      canvas.drawCircle(Offset(startX, startY), 4, circlePaint);

      if (i == readings.length - 2) {
        canvas.drawCircle(Offset(endX, endY), 4, pointPaint);
        canvas.drawCircle(Offset(endX, endY), 4, circlePaint);
      }

      textPainter.text = TextSpan(
        text: readings[i].bpm.toString(),
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(startX - textPainter.width / 2, startY - textPainter.height - 5),
      );

      if (i == readings.length - 2) {
        textPainter.text = TextSpan(
          text: readings[i + 1].bpm.toString(),
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(endX - textPainter.width / 2, endY - textPainter.height - 5),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
