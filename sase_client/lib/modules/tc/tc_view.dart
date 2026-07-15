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
    final isSmallWatch = MediaQuery.of(context).size.width < 300;
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Scaffold(
      appBar: isSmallWatch
          ? null
          : AppBar(
              title: const Text('Terminal de Chamados'),
            ),
      backgroundColor: const Color(0xFF0D1117),
      body: Obx(
        () => Center(
          child: SingleChildScrollView(
            child: AnimatedSwitcher(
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
          ),
        ),
      ),
    );
  }
}
