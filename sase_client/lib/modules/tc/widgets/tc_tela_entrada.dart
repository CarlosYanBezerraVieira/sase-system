import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../tc_controller.dart';

class TcTelaEntrada extends StatefulWidget {
  final bool isSmallWatch;
  final bool isMobile;

  const TcTelaEntrada({
    super.key,
    required this.isSmallWatch,
    required this.isMobile,
  });

  @override
  State<TcTelaEntrada> createState() => _TcTelaEntradaState();
}

class _TcTelaEntradaState extends State<TcTelaEntrada> {
  final TcController controller = Get.find<TcController>();
  final textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints:
            widget.isMobile ? null : const BoxConstraints(maxWidth: 480),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!widget.isSmallWatch) ...[
              const Icon(Icons.person_pin, size: 80, color: Color(0xFF1E88E5)),
              const SizedBox(height: 24),
              const Text(
                'Acompanhar Senha',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Digite sua senha para acompanhar sua posição na fila.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 32),
            ],
            TextField(
              controller: textController,
              style: const TextStyle(color: Colors.white, fontSize: 24),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: 'Ex: N015',
                hintStyle: const TextStyle(color: Colors.white30),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: widget.isSmallWatch ? 40 : 56,
              child: ElevatedButton(
                onPressed: () =>
                    controller.iniciarAcompanhamento(textController.text),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E88E5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Acompanhar',
                  style: TextStyle(
                    fontSize: widget.isSmallWatch ? 16 : 20,
                    fontWeight: FontWeight.bold,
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
