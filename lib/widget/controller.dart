import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WatermarkController extends GetxController {
  Rx<File?> imageFile = Rx<File?>(null);
  Rx<Offset> position = Offset(120, 120).obs;
  Rx<double> rotation = 0.0.obs;
  Rx<double> scale = 1.0.obs;
  RxString text = 'Watermark'.obs;
  Rx<Color> color = Colors.black.obs;
  Rx<double> opacity = 1.0.obs;
  RxDouble fontSize = 24.0.obs;
  RxString fontFamily = 'Poppins'.obs;

  final List<String> fontFamilies = [
    'Poppins',
    'Roboto',
    'Lato',
    'Montserrat',
    'Raleway',
    'Ubuntu',
    'Nunito',
    'Merriweather',
    'Playfair Display',
    'Fira Code',
    'Pacifico',
    'Lobster',
  ];

  late Offset _center;
  late double _startAngle;
  late double _startDistance;
  late double _baseRotation;
  late double _baseScale;

  void setImage(File file) {
    imageFile.value = file;
  }

  void updateText(String newText) => text.value = newText;

  void updateColor(Color newColor) => color.value = newColor;

  void updateOpacity(double value) => opacity.value = value;

  void updateFontFamily(String value) => fontFamily.value = value;
  void updateFontSize(double value) => fontSize.value = value;

  void move(Offset delta) {
    position.value += delta;
  }

  void startTransform(Offset center, Offset pointer) {
    _center = center;
    _startAngle = _angle(pointer);
    _startDistance = _distance(pointer);
    _baseRotation = rotation.value;
    _baseScale = scale.value;
  }

  void updateTransform(Offset pointer) {
    final angle = _angle(pointer);
    final distance = _distance(pointer);

    rotation.value = _baseRotation + (angle - _startAngle);
    scale.value = (_baseScale * (distance / _startDistance)).clamp(0.3, 5.0);
  }

  void endTransform() {}

  double _angle(Offset p) => atan2(p.dy - _center.dy, p.dx - _center.dx);
  double _distance(Offset p) => (p - _center).distance;
}
