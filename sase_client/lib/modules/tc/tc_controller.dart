import 'package:get/get.dart';
import 'package:sase_client/core/enums/sase_enums.dart';
import 'package:sase_client/core/services/socket_service.dart';

/// Estados possíveis da sessão do Terminal de Comunicação.
enum TcEstado { entrada, aguardando, chamado, erro }

/// Controlador do Terminal de Comunicação (TC).
///
/// Gerencia o ciclo de vida da sessão: do input da senha
/// até a notificação de atendimento.
class TcController extends GetxController {
  final SocketService _socketService = Get.find<SocketService>();

  // --- Estado reativo ---
  final Rx<TcEstado> estado = TcEstado.entrada.obs;
  final RxString senha = ''.obs;
  final RxInt posicao = 0.obs;
  final RxInt mesa = 0.obs;
  final RxString mensagemErro = ''.obs;

  /// Inicia o acompanhamento: valida o input, conecta e aguarda respostas.
  Future<void> iniciarAcompanhamento(String senhaDigitada) async {
    if (senhaDigitada.trim().isEmpty) return;

    senha.value = senhaDigitada.trim().toUpperCase();

    await _socketService.conectarComoTc(senha.value);
    _escutarMensagens();
  }

  void _escutarMensagens() {
    _socketService.messages.listen((mensagem) {
      switch (mensagem.acao) {
        case AcaoSase.posicaoFila:
          posicao.value = mensagem.posicao ?? 0;
          estado.value = TcEstado.aguardando;
          break;

        case AcaoSase.suaVez:
          mesa.value = mensagem.mesa ?? 0;
          estado.value = TcEstado.chamado;
          // Desconecta automaticamente após 30s — sessão encerrada
          Future.delayed(const Duration(seconds: 30), _socketService.desconectar);
          break;

        case AcaoSase.senhaInvalida:
          mensagemErro.value =
              'Senha "${senha.value}" não encontrada na fila.\n'
              'Verifique o número e tente novamente.';
          estado.value = TcEstado.erro;
          _socketService.desconectar();
          break;

        default:
          break;
      }
    });
  }

  /// Reseta o estado para permitir nova tentativa.
  void reiniciar() {
    senha.value = '';
    posicao.value = 0;
    mesa.value = 0;
    mensagemErro.value = '';
    estado.value = TcEstado.entrada;
    _socketService.desconectar();
  }
}
