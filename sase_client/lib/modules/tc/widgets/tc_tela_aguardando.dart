import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../tc_controller.dart';

class TcTelaAguardando extends GetView<TcController> {
  final bool isSmallWatch;
  final bool isMobile;

  const TcTelaAguardando({
    super.key,
    required this.isSmallWatch,
    required this.isMobile,
  });

  String _textoStatus(int posicao) {
    if (posicao == 1) return 'Você é o próximo!\nPrepare-se.';
    return 'Você é o Nº $posicao da fila.';
  }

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
              const Icon(Icons.access_time, size: 80, color: Color(0xFFF9A825)),
              const SizedBox(height: 24),
              Text(
                'Senha: ${controller.senha.value}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),
            ],
            
            Obx(() {
              final pos = controller.posicao.value;
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: pos.toDouble(), end: pos.toDouble()),
                duration: const Duration(milliseconds: 500),
                builder: (context, value, child) {
                  return Text(
                    _textoStatus(value.toInt()),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: pos == 1 ? Colors.greenAccent : const Color(0xFFF9A825),
                      fontSize: isSmallWatch ? 24 : 36,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              );
            }),
            
            if (!isSmallWatch) ...[
              const SizedBox(height: 48),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF9A825)),
              ),
              const SizedBox(height: 24),
              const Text(
                'Aguarde ser chamado',
                style: TextStyle(color: Colors.white54, fontSize: 16),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
