import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sase_client/core/ui/widgets/sase_button.dart';
import 'package:sase_client/core/ui/widgets/sase_header.dart';
import 'package:sase_client/modules/ta/ta_controller.dart';
import 'package:sase_client/modules/ta/widgets/ta_painel_central.dart';

/// Tela principal do Terminal de Atendimento (TA).
///
/// Exibe o painel de senha ou o widget de fila vazia dependendo do estado
/// gerenciado pelo `TaController`. Nenhuma regra de negócio aqui.
class TaView extends GetView<TaController> {
  const TaView({super.key});

  @override
  Widget build(BuildContext context) {
    final sizeScreen = MediaQuery.sizeOf(context);
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    final title = 'Guichê N° ${controller.numeroMesa.value}';

    final centerPaniel = AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: animation, child: child),
      ),
      child: Obx(() {
        return TaPainelCentral(
          key: const ValueKey('centerPaniel'),
          estado: controller.estado.value,
          senhaAtual: controller.senhaAtual.value,
          isPrioritaria: controller.isPrioritaria,
        );
      }),
    );

    final botaoChamarProxima = SizedBox(
      height: isLandscape ? 220 : sizeScreen.height * 0.20,
      child: SaseButton(
        label: 'Chamar Próxima',
        icon: Icons.notifications_active,
        color: Colors.blue[700]!,
        onTap: controller.chamarProxima,
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: SaseHeader(title: title),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            vertical: isLandscape ? 8 : 16,
            horizontal: 32,
          ),
          child: isLandscape
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: centerPaniel),
                    const SizedBox(width: 24),
                    botaoChamarProxima,
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    centerPaniel,
                    const SizedBox(height: 32),
                    botaoChamarProxima,
                  ],
                ),
        ),
      ),
    );
  }
}
