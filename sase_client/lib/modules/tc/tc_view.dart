import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'tc_controller.dart';
import 'widgets/tc_tela_entrada.dart';
import 'widgets/tc_tela_aguardando.dart';
import 'widgets/tc_tela_chamado.dart';
import 'widgets/tc_tela_erro.dart';

class TcView extends GetView<TcController> {
  const TcView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Breakpoints de layout
          final isSmallWatch = constraints.maxWidth < 200;
          final isMobile = constraints.maxWidth < 600;

          return Obx(
            () => AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: switch (controller.estado.value) {
                TcEstado.entrada => TcTelaEntrada(
                    key: const ValueKey('entrada'),
                    isSmallWatch: isSmallWatch,
                    isMobile: isMobile,
                  ),
                TcEstado.aguardando => TcTelaAguardando(
                    key: const ValueKey('aguardando'),
                    isSmallWatch: isSmallWatch,
                    isMobile: isMobile,
                  ),
                TcEstado.chamado => TcTelaChamado(
                    key: const ValueKey('chamado'),
                    isSmallWatch: isSmallWatch,
                    isMobile: isMobile,
                  ),
                TcEstado.erro => TcTelaErro(
                    key: const ValueKey('erro'),
                    isSmallWatch: isSmallWatch,
                    isMobile: isMobile,
                  ),
              },
            ),
          );
        },
      ),
    );
  }
}
