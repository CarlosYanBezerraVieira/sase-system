import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../tc_controller.dart';

class TcTelaErro extends GetView<TcController> {
  final bool isSmallWatch;
  final bool isMobile;

  const TcTelaErro({
    super.key,
    required this.isSmallWatch,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: isMobile ? null : const BoxConstraints(maxWidth: 480),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline,
                size: isSmallWatch ? 60 : 80, color: const Color(0xFFC62828)),
            SizedBox(height: isSmallWatch ? 12 : 24),
            if (!isSmallWatch) ...[
              const Text(
                'Ops!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
            ],
            Obx(() => Text(
                  controller.mensagemErro.value,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: isSmallWatch ? 16 : 18,
                  ),
                )),
            SizedBox(height: isSmallWatch ? 12 : 32),
            SizedBox(
              width: double.infinity,
              height: isSmallWatch ? 45 : 56,
              child: ElevatedButton(
                onPressed: controller.reiniciar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC62828),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Tentar novamente',
                  style: TextStyle(
                    fontSize: isSmallWatch ? 16 : 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
