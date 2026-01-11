import 'package:flutter/material.dart';
import 'dart:math' as math;

class OnboardingIllustration extends StatefulWidget {
  final int pageIndex;
  final Color primaryColor;
  final Color secondaryColor;

  const OnboardingIllustration({
    super.key,
    required this.pageIndex,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  State<OnboardingIllustration> createState() => _OnboardingIllustrationState();
}

class _OnboardingIllustrationState extends State<OnboardingIllustration>
    with TickerProviderStateMixin {
  late AnimationController _floatingController;
  late AnimationController _rotationController;
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    
    _floatingController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _rotationController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    _particleController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _floatingController.dispose();
    _rotationController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Animated particles
          ...List.generate(8, (index) => _buildParticle(index)),
          
          // Main illustration
          AnimatedBuilder(
            animation: _floatingController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(
                  0,
                  math.sin(_floatingController.value * math.pi * 2) * 10,
                ),
                child: child,
              );
            },
            child: _buildMainIllustration(),
          ),
        ],
      ),
    );
  }

  Widget _buildParticle(int index) {
    final angle = (index * math.pi * 2) / 8;
    final radius = 120.0;

    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        final progress = (_particleController.value + (index * 0.125)) % 1.0;
        final scale = math.sin(progress * math.pi);
        final opacity = scale * 0.6;
        
        return Positioned(
          left: 140 + math.cos(angle) * radius * progress,
          top: 140 + math.sin(angle) * radius * progress,
          child: Opacity(
            opacity: opacity,
            child: Container(
              width: 8 * scale,
              height: 8 * scale,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    widget.primaryColor.withOpacity(0.8),
                    widget.primaryColor.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMainIllustration() {
    switch (widget.pageIndex) {
      case 0:
        return _buildHealthIllustration();
      case 1:
        return _buildAnalyticsIllustration();
      case 2:
        return _buildPremiumIllustration();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildHealthIllustration() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer glow
        Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                widget.primaryColor.withOpacity(0.2),
                widget.primaryColor.withOpacity(0.0),
              ],
            ),
          ),
        ),
        
        // Main circle
        Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                widget.primaryColor,
                widget.secondaryColor,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: widget.primaryColor.withOpacity(0.4),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Heartbeat animation
              AnimatedBuilder(
                animation: _floatingController,
                builder: (context, child) {
                  final beat = math.sin(_floatingController.value * math.pi * 4);
                  return Transform.scale(
                    scale: 1.0 + (beat.abs() * 0.1),
                    child: child,
                  );
                },
                child: Icon(
                  Icons.favorite,
                  size: 80,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              
              // Pulse rings
              AnimatedBuilder(
                animation: _particleController,
                builder: (context, child) {
                  return CustomPaint(
                    size: const Size(180, 180),
                    painter: PulseRingPainter(
                      progress: _particleController.value,
                      color: Colors.white,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsIllustration() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer glow
        Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                widget.primaryColor.withOpacity(0.2),
                widget.primaryColor.withOpacity(0.0),
              ],
            ),
          ),
        ),
        
        // Main circle
        Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                widget.primaryColor,
                widget.secondaryColor,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: widget.primaryColor.withOpacity(0.4),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Animated chart bars
              AnimatedBuilder(
                animation: _floatingController,
                builder: (context, child) {
                  return CustomPaint(
                    size: const Size(100, 100),
                    painter: ChartBarsPainter(
                      progress: _floatingController.value,
                      color: Colors.white,
                    ),
                  );
                },
              ),
              
              // Rotating circle segments
              AnimatedBuilder(
                animation: _rotationController,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _rotationController.value * math.pi * 2,
                    child: CustomPaint(
                      size: const Size(140, 140),
                      painter: CircleSegmentsPainter(
                        color: Colors.white.withOpacity(0.3),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPremiumIllustration() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer glow
        Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                widget.primaryColor.withOpacity(0.2),
                widget.primaryColor.withOpacity(0.0),
              ],
            ),
          ),
        ),
        
        // Rotating background stars
        AnimatedBuilder(
          animation: _rotationController,
          builder: (context, child) {
            return Transform.rotate(
              angle: _rotationController.value * math.pi * 2,
              child: child,
            );
          },
          child: SizedBox(
            width: 200,
            height: 200,
            child: Stack(
              children: List.generate(6, (index) {
                final angle = (index * math.pi * 2) / 6;
                return Positioned(
                  left: 100 + math.cos(angle) * 70 - 10,
                  top: 100 + math.sin(angle) * 70 - 10,
                  child: Icon(
                    Icons.star,
                    size: 20,
                    color: widget.primaryColor.withOpacity(0.3),
                  ),
                );
              }),
            ),
          ),
        ),
        
        // Main circle
        Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                widget.primaryColor,
                widget.secondaryColor,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: widget.primaryColor.withOpacity(0.4),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Sparkle effect
              AnimatedBuilder(
                animation: _particleController,
                builder: (context, child) {
                  return CustomPaint(
                    size: const Size(180, 180),
                    painter: SparklePainter(
                      progress: _particleController.value,
                      color: Colors.white,
                    ),
                  );
                },
              ),
              
              // Main star with pulse
              AnimatedBuilder(
                animation: _floatingController,
                builder: (context, child) {
                  final scale = 1.0 + math.sin(_floatingController.value * math.pi * 2) * 0.15;
                  return Transform.scale(
                    scale: scale,
                    child: child,
                  );
                },
                child: Icon(
                  Icons.workspace_premium,
                  size: 90,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Custom painters for visual effects

class PulseRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  PulseRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color.withOpacity(1.0 - progress);

    final radius = (size.width / 2) * progress;
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class ChartBarsPainter extends CustomPainter {
  final double progress;
  final Color color;

  ChartBarsPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final barWidth = size.width / 6;
    final heights = [0.4, 0.7, 0.5, 0.8, 0.6];
    
    for (int i = 0; i < heights.length; i++) {
      final animatedHeight = heights[i] * size.height * 
        math.sin((progress + i * 0.1) * math.pi).abs();
      
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            i * (barWidth + 5),
            size.height - animatedHeight,
            barWidth,
            animatedHeight,
          ),
          const Radius.circular(4),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class CircleSegmentsPainter extends CustomPainter {
  final Color color;

  CircleSegmentsPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = color;

    for (int i = 0; i < 12; i++) {
      final startAngle = (i * math.pi * 2) / 12;
      final sweepAngle = math.pi / 8;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SparklePainter extends CustomPainter {
  final double progress;
  final Color color;

  SparklePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 4; i++) {
      final angle = (i * math.pi / 2) + (progress * math.pi * 2);
      final distance = 60 + math.sin(progress * math.pi * 4) * 10;
      final opacity = math.sin(progress * math.pi).abs();
      
      paint.color = color.withOpacity(opacity * 0.8);
      
      final position = Offset(
        center.dx + math.cos(angle) * distance,
        center.dy + math.sin(angle) * distance,
      );
      
      // Draw sparkle
      _drawSparkle(canvas, position, paint, 8);
    }
  }

  void _drawSparkle(Canvas canvas, Offset center, Paint paint, double size) {
    final path = Path();
    for (int i = 0; i < 4; i++) {
      final angle = (i * math.pi / 2);
      final outerPoint = Offset(
        center.dx + math.cos(angle) * size,
        center.dy + math.sin(angle) * size,
      );
      if (i == 0) {
        path.moveTo(outerPoint.dx, outerPoint.dy);
      } else {
        path.lineTo(outerPoint.dx, outerPoint.dy);
      }
      
      final innerAngle = angle + math.pi / 4;
      final innerPoint = Offset(
        center.dx + math.cos(innerAngle) * (size / 3),
        center.dy + math.sin(innerAngle) * (size / 3),
      );
      path.lineTo(innerPoint.dx, innerPoint.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
