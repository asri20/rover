import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/mqtt_service.dart';
import 'dart:math';

// Mendefinisikan antarmuka fungsional untuk callback
typedef OnMoveCallback = void Function(double steeringAxis, double throttleAxis);

class SteeringWheel extends StatefulWidget {
  final OnMoveCallback onMove;
  final VoidCallback onStop;

  const SteeringWheel({
    Key? key,
    required this.onMove,
    required this.onStop,
  }) : super(key: key);

  @override
  State<SteeringWheel> createState() => _SteeringWheelState();
}

class _SteeringWheelState extends State<SteeringWheel> {
  Offset _dragPosition = Offset.zero;
  double _maxRadius = 100.0;
  bool _isDragging = false;

  void _onPanStart(DragStartDetails details) {
    _isDragging = true;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;
    
    // Hitung posisi relatif dari pusat
    _dragPosition += details.delta;
    
    // Batasi dalam lingkaran radius maksimum
    if (_dragPosition.distance > _maxRadius) {
      _dragPosition = Offset.fromDirection(
        _dragPosition.direction,
        _maxRadius,
      );
    }
    
    // Normalisasi nilai: -1.0 hingga 1.0
    // X-axis (Steering): -1.0 (kiri) ke 1.0 (kanan)
    double steering = _dragPosition.dx / _maxRadius;
    
    // Y-axis (Throttle): -1.0 (mundur) ke 1.0 (maju). Catatan: Flutter Y ke bawah positif
    // Kita balik agar Y ke atas (Mundur) menjadi positif, Y ke bawah (Maju) menjadi negatif di layar, 
    // atau kita ikuti convention bahwa Y positif (ke bawah) adalah maju.
    // Mari kita asumsikan Y ke ATAS (negatif di Flutter) = Maju (Throttle +1.0)
    double throttle = -(_dragPosition.dy / _maxRadius); 

    // Panggil callback ke service
    widget.onMove(steering, throttle);

    setState(() {});
  }

  void _onPanEnd(DragEndDetails details) {
    _isDragging = false;
    _dragPosition = Offset.zero;
    widget.onStop();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Container(
        width: 2 * _maxRadius + 20,
        height: 2 * _maxRadius + 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade700, width: 4.0),
          color: Colors.grey.shade200,
        ),
        child: Center(
          child: CustomPaint(
            painter: _SteeringWheelPainter(
              dragPosition: _dragPosition,
              maxRadius: _maxRadius,
              isDragging: _isDragging,
            ),
          ),
        ),
      ),
    );
  }
}

// Custom Painter untuk menggambar "stick" kontrol
class _SteeringWheelPainter extends CustomPainter {
  final Offset dragPosition;
  final double maxRadius;
  final bool isDragging;

  _SteeringWheelPainter({required this.dragPosition, required this.maxRadius, required this.isDragging});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    // Painter untuk joystick
    final knobPainter = Paint()
      ..color = isDragging ? Colors.red.shade700 : Colors.blue.shade700
      ..style = PaintingStyle.fill;

    // Gambar lingkaran tengah/knob
    canvas.drawCircle(
      center + dragPosition,
      maxRadius * 0.2, // Ukuran knob
      knobPainter,
    );
  }

  @override
  bool shouldRepaint(covariant _SteeringWheelPainter oldDelegate) {
    return oldDelegate.dragPosition != dragPosition || oldDelegate.isDragging != isDragging;
  }
}