import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'controller.dart';

class WatermarkEditorScreen extends StatelessWidget {
  WatermarkEditorScreen({super.key});

  final WatermarkController controller = Get.put(WatermarkController());
  final GlobalKey watermarkKey = GlobalKey();

  Future<void> pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null) {
      controller.setImage(File(result.files.single.path!));
    }
  }

  Offset _center() {
    final box = watermarkKey.currentContext!.findRenderObject() as RenderBox;
    final pos = box.localToGlobal(Offset.zero);
    return pos + Offset(box.size.width / 2, box.size.height / 2);
  }

  void _editText() {
    final ctrl = TextEditingController(text: controller.text.value);

    Get.dialog(
      AlertDialog(
        title: const Text('Edit Watermark'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              controller.updateText(ctrl.text);
              Get.back();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Professional Watermark Editor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _editWatermarkSettings,
            tooltip: 'Watermark Settings',
          ),
        ],
      ),

      body: Column(
        children: [
          ElevatedButton(onPressed: pickImage, child: const Text('Pick Image')),
          Expanded(
            child: Obx(() {
              final image = controller.imageFile.value;
              if (image == null) {
                return const Center(child: Text('No Image Selected'));
              }

              return Stack(
                children: [
                  Positioned.fill(
                    child: Image.file(image, fit: BoxFit.contain),
                  ),
                  _watermark(),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _watermark() {
    return Obx(() {
      return Positioned(
        left: controller.position.value.dx,
        top: controller.position.value.dy,
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..rotateZ(controller.rotation.value)
            ..scale(controller.scale.value),
          child: _watermarkBody(),
        ),
      );
    });
  }

  void _editWatermarkSettings() {
    Get.bottomSheet(
      Obx(() {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Watermark Settings',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: TextEditingController(
                  text: controller.text.value,
                ),
                decoration: const InputDecoration(
                  labelText: 'Text',
                  border: OutlineInputBorder(),
                ),
                onChanged: controller.updateText,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Color:'),

                  GestureDetector(
                    onTap: () => controller.updateColor(Colors.red),
                    child: CircleAvatar(
                      backgroundColor: Colors.red,
                      radius: 15,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => controller.updateColor(Colors.blue),
                    child: CircleAvatar(
                      backgroundColor: Colors.blue,
                      radius: 15,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => controller.updateColor(Colors.green),
                    child: CircleAvatar(
                      backgroundColor: Colors.green,
                      radius: 15,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Font: '),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: controller.fontFamily.value,
                      items: controller.fontFamilies.map((f) {
                        return DropdownMenuItem(
                          value: f,
                          child: Text(f, style: GoogleFonts.getFont(f)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) controller.updateFontFamily(value);
                      },
                    ),
                  ),
                ],
              ),

              Row(
                children: [
                  const Text('Opacity:'),
                  Expanded(
                    child: Slider(
                      value: controller.opacity.value,
                      onChanged: controller.updateOpacity,
                      min: 0.0,
                      max: 1.0,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),


              Row(
                children: [
                  const Text('Font Size:'),
                  Expanded(
                    child: Slider(
                      value: controller.fontSize.value,
                      min: 12,
                      max: 60,
                      onChanged: controller.updateFontSize,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
      isScrollControlled: true,
    );
  }

  Widget _watermarkBody() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onPanUpdate: (d) => controller.move(d.delta),
          onTap: _editWatermarkSettings, // <-- changed here
          child: Container(
            key: watermarkKey,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.blue, width: 2),
              borderRadius: BorderRadius.circular(6),
            ),

            child: Obx(
              () => Text(
                controller.text.value,
                style: GoogleFonts.getFont(
                  controller.fontFamily.value,
                  fontSize: controller.fontSize.value,
                  color: controller.color.value.withOpacity(
                    controller.opacity.value,
                  ),
                ),
              ),
            ),
          ),
        ),

        _handle(left: -18, top: 18),
        _handle(right: -18, bottom: -18),
      ],
    );
  }

  Widget _handle({double? left, double? right, double? top, double? bottom}) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (e) {
          controller.startTransform(_center(), e.position);
        },
        onPointerMove: (e) {
          controller.updateTransform(e.position);
        },
        onPointerUp: (_) {
          controller.endTransform();
        },
        onPointerCancel: (_) {
          controller.endTransform();
        },
        child: const CircleAvatar(
          radius: 18,
          backgroundColor: Colors.blue,
          child: Icon(Icons.rotate_right, size: 18, color: Colors.white),
        ),
      ),
    );
  }
}
