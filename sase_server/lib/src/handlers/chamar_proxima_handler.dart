import 'dart:convert';
import 'dart:io';

import 'package:sase_server/src/cliente_manager.dart';
import 'package:sase_server/src/enums/sase_enums.dart';
import 'package:sase_server/src/fila_manager.dart';
import 'package:sase_server/src/handlers/action_handler.dart';
import 'package:sase_server/src/logger_service.dart';

/// Handler para a ação 'chamar_proxima'.
///
/// Executado quando um Terminal de Atendimento (TA) solicita a próxima senha.
/// Aplica as regras de negócio de intercalação (2 N : 1 P) através do [FilaManager],
/// e notifica as TVs e os TCs relevantes.
class ChamarProximaHandler implements ActionHandler {
  @override
  final ClienteManager clienteManager;
  @override
  final LoggerService logger;
  @override
  final FilaManager filaManager;

  ChamarProximaHandler({
    required this.clienteManager,
    required this.logger,
    required this.filaManager,
  });

  @override
  void handle(
      Socket socket, Map<String, dynamic> mensagem, String enderecoRemoto) {
    final mesa = mensagem['mesa'] as int?;

    if (mesa == null) {
      print('[AVISO] Chamada sem "mesa" de $enderecoRemoto');
      return;
    }

    final proximaSenha = filaManager.chamarProxima();

    if (proximaSenha == null) {
      _responderFilaVazia(socket, mesa);
    } else {
      _notificarTVs(proximaSenha, mesa);
      _notificarTCs(proximaSenha, mesa);
      _notificarTA(socket, proximaSenha);

      print('[CHAMADA] Senha $proximaSenha chamada para a Mesa $mesa');

      logger.registrar(
        modulo: 'SRV',
        acao: AcaoSase.chamarProxima.comando,
        dados: {'senha_chamada': proximaSenha, 'mesa': mesa},
      );
    }
  }

  /// Informa ao TA que não há senhas aguardando no momento.
  void _responderFilaVazia(Socket socket, int mesa) {
    final payload = jsonEncode({'acao': AcaoSase.filaVazia.comando});
    socket.writeln(payload);
    print('[FILA] Mesa $mesa chamou, mas a fila está vazia.');
  }

  /// Faz o broadcast da senha chamada para todas as TVs conectadas.
  void _notificarTVs(String proximaSenha, int mesa) {
    final tVs = clienteManager.terminaisVisualizacao;
    if (tVs.isEmpty) return;

    final payloadPainel = jsonEncode({
      'acao': AcaoSase.atualizarPainel.comando,
      'senha': proximaSenha,
      'mesa': mesa,
    });

    for (final tv in tVs) {
      try {
        tv.writeln(payloadPainel);
      } catch (e) {
        print('[ERRO] Falha ao enviar para TV: $e');
      }
    }
    print('[TV] Enviado para ${tVs.length} TVs conectadas.');
  }

  /// Notifica o Terminal de Atendimento (TA) que a senha está pronta para atendimento.
  void _notificarTA(Socket socket, String proximaSenha) {
    final payloadTa = jsonEncode({
      'acao': AcaoSase.suaVez.comando,
      'senha': proximaSenha,
    });
    socket.writeln(payloadTa);
    print('[TA] Notificado "$proximaSenha" para o TA solicitante.');
  }

  /// Gerencia as notificações específicas para os Terminais de Comunicação (TC).
  ///
  /// - Envia 'sua_vez' para o TC chamado.
  /// - Atualiza a posição na fila para os demais TCs aguardando.
  void _notificarTCs(String proximaSenha, int mesa) {
    final tcs = clienteManager.terminaisComunicacao;
    if (tcs.isEmpty) return;

    // 1. Unicast para o TC cuja senha foi chamada
    final tcChamado = clienteManager.socketDeTc(proximaSenha);
    if (tcChamado != null) {
      try {
        final payloadSuaVez = jsonEncode({
          'acao': AcaoSase.suaVez.comando,
          'senha': proximaSenha,
          'mesa': mesa,
        });
        tcChamado.writeln(payloadSuaVez);
        print('[TC] Notificado "$proximaSenha" -> Mesa $mesa');
      } catch (e) {
        print('[ERRO] Falha ao notificar TC "$proximaSenha": $e');
      }
    }

    // 2. Atualizar posição de todos os outros TCs conectados
    _atualizarPosicaoDemaisTCs(proximaSenha, tcs);
  }

  /// Recalcula e envia a nova 'posicao_fila' para todos os TCs,
  /// exceto para a [senhaChamada].
  void _atualizarPosicaoDemaisTCs(
      String senhaChamada, Map<String, Socket> tcs) {
    int atualizados = 0;

    for (final entry in tcs.entries) {
      final senha = entry.key;
      final tcSocket = entry.value;

      if (senha == senhaChamada) continue; // já notificado como 'sua_vez'

      final novaPosicao = filaManager.calcularPosicao(senha);
      if (novaPosicao == null) continue; // senha saiu da fila

      try {
        final payloadPosicao = jsonEncode({
          'acao': AcaoSase.posicaoFila.comando,
          'senha': senha,
          'posicao': novaPosicao,
        });
        tcSocket.writeln(payloadPosicao);
        atualizados++;
      } catch (e) {
        print('[ERRO] Falha ao atualizar posição do TC "$senha": $e');
      }
    }

    if (atualizados > 0) {
      print('[TC] Posição atualizada para $atualizados TCs aguardando.');
    }
  }
}
