import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:sase_client/core/constants/app_constants.dart';
import 'package:sase_client/core/enums/sase_enums.dart';
import 'package:sase_client/core/model/sase_mensagem.dart';

/// Serviço responsável por gerenciar a conexão TCP nativa com o Servidor SASE.
///
/// Lida com a conexão, envio de handshake, parsing de pacotes JSON
/// e expõe um Stream para que a UI (Controllers) reaja aos eventos.
class SocketService extends GetxService {
  Socket? _socket;

  /// Indica se o cliente está atualmente conectado ao servidor.
  final RxBool isConnected = false.obs;

  /// Stream que expõe as mensagens recebidas já convertidas em JSON.
  final _messageStream = StreamController<SaseMensagem>.broadcast();
  Stream<SaseMensagem> get messages => _messageStream.stream;

  /// Estabelece a conexão TCP e registra o listener de mensagens.
  ///
  /// [handshake] - payload JSON completo a enviar imediatamente após conectar.
  /// Método privado: nunca chamado diretamente pelos módulos.
  Future<void> _conectarBase(Map<String, dynamic> handshake) async {
    if (isConnected.value) return;

    try {
      _socket = await Socket.connect(
        AppConstants.serverHost,
        AppConstants.serverPort,
        timeout: const Duration(seconds: 5),
      );

      isConnected.value = true;
      debugPrint('[SOCKET] Conectado em ${AppConstants.serverHost}:${AppConstants.serverPort}');

      // Envia o handshake logo após conectar
      _enviarJson(handshake);

      // Pipeline de recebimento com buffer para pacotes TCP quebrados
      String buffer = '';
      _socket!.listen(
        (data) {
          buffer += utf8.decode(data);
          while (buffer.contains('\n')) {
            final idx = buffer.indexOf('\n');
            final msg = buffer.substring(0, idx).trim();
            buffer = buffer.substring(idx + 1);
            if (msg.isNotEmpty) _processarMensagem(msg);
          }
        },
        onError: (error) {
          debugPrint('[ERRO SOCKET] $error');
          desconectar();
        },
        onDone: () {
          debugPrint('[SOCKET] Servidor encerrou a conexão.');
          desconectar();
        },
      );
    } catch (e) {
      debugPrint('[ERRO SOCKET] Falha ao conectar: $e');
      isConnected.value = false;
    }
  }

  /// Conecta como um terminal padrão (TS, TA ou TV).
  ///
  /// Fachada sobre [_conectarBase] para os módulos existentes.
  Future<void> conectar(TipoCliente tipoCliente) async {
    await _conectarBase({
      'acao': AcaoSase.registrar.comando,
      'tipo_cliente': tipoCliente.sigla,
    });
  }

  /// Conecta como Terminal de Comunicação (TC).
  ///
  /// Fachada sobre [_conectarBase] com handshake estendido que inclui [senha].
  Future<void> conectarComoTc(String senha) async {
    await _conectarBase({
      'acao': AcaoSase.registrar.comando,
      'tipo_cliente': TipoCliente.tc.sigla,
      'senha': senha,
    });
  }

  /// Converte a string JSON e propaga pelo Stream para os ouvintes (Controllers).
  void _processarMensagem(String rawMsg) {
    try {
      final Map<String, dynamic> msgDecodificada =
          Map<String, dynamic>.from(jsonDecode(rawMsg) as Map);
      _messageStream.add(SaseMensagem.fromJson(msgDecodificada));
    } catch (e) {
      debugPrint('[ERRO JSON] Falha ao decodificar mensagem do servidor: $rawMsg');
    }
  }

  /// Converte uma mensagem tipada em JSON e envia via Socket.
  void enviar(SaseMensagem mensagem) {
    _enviarJson(mensagem.toJson());
  }

  /// Converte um payload Map em JSON e envia via Socket.
  void _enviarJson(Map<String, dynamic> payload) {
    if (_socket != null && isConnected.value) {
      final stringJson = jsonEncode(payload);
      _socket!.writeln(stringJson);
      debugPrint('[SOCKET TX] $stringJson');
    } else {
      debugPrint('[AVISO] Tentativa de envio de mensagem sem conexão ativa: $payload');
    }
  }

  /// Encerra a conexão e reseta os estados.
  void desconectar() {
    _socket?.destroy();
    _socket = null;
    isConnected.value = false;
    debugPrint('[SOCKET] Desconectado.');
  }

  @override
  void onClose() {
    desconectar();
    _messageStream.close();
    super.onClose();
  }
}
