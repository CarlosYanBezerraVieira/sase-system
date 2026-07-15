import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../tc_controller.dart';

class TcTelaChamado extends GetView<TcController> {
  final bool isSmallWatch;
  final bool isMobile;

  const TcTelaChamado({
    super.key,
    required this.isSmallWatch,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: isMobile ? null : const BoxConstraints(maxWidth: 560),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isSmallWatch) ...[
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.5, end: 1.0),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (context, scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: child,
                  );
                },
                child: const Icon(Icons.check_circle_outline,
                    size: 100, color: Color(0xFF2E7D32)),
              ),
              const SizedBox(height: 32),
            ],
            Text(
              'É SUA VEZ!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF2E7D32),
                fontSize: isSmallWatch ? 28 : 48,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: isSmallWatch ? 12 : 24),
            Text(
              'Dirija-se ao',
              style: TextStyle(
                  color: Colors.white70, fontSize: isSmallWatch ? 18 : 24),
            ),
            Obx(() => Text(
                  'Guichê ${controller.mesa.value}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isSmallWatch ? 32 : 56,
                    fontWeight: FontWeight.bold,
                  ),
                )),
            SizedBox(height: isSmallWatch ? 12 : 48),
            SizedBox(
              width: double.infinity,
              height: isSmallWatch ? 40 : 56,
              child: OutlinedButton(
                onPressed: controller.reiniciar,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Encerrar',
                  style: TextStyle(
                    fontSize: isSmallWatch ? 16 : 20,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
