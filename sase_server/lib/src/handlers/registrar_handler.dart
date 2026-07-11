import 'dart:convert';
import 'dart:io';

import 'package:sase_server/src/enums/sase_enums.dart';
import 'package:sase_server/src/handlers/action_handler.dart';

/// Manipulador para a ação "registrar".
///
/// Trata o handshake de registro de um cliente.
/// Payload esperado:
/// ```json
/// {"acao": "registrar", "tipo_cliente": "TS|TA|TV"}
/// ```
class RegistrarHandler extends ActionHandler {
  RegistrarHandler({
    required super.clienteManager,
    required super.logger,
    required super.filaManager,
  });

  @override
  void handle(
      Socket socket, Map<String, dynamic> mensagem, String enderecoRemoto) {
    final tipoClienteRaw = mensagem['tipo_cliente'] as String?;

    if (tipoClienteRaw == null) {
      print('[AVISO] Handshake sem "tipo_cliente" de $enderecoRemoto');
      return;
    }

    final tipoCliente = TipoCliente.fromSigla(tipoClienteRaw);

    if (tipoCliente == null) {
      print(
          '[AVISO] tipo_cliente inválido "$tipoClienteRaw" de $enderecoRemoto');
      return;
    }

    // Dispatcher: delega para o método correto conforme o tipo de cliente
    if (tipoCliente == TipoCliente.tc) {
      _registrarTc(socket, mensagem, enderecoRemoto);
    } else {
      _registrarClientePadrao(socket, tipoCliente, enderecoRemoto);
    }
  }

  /// Registra terminais padrão: TS, TA e TV.
  ///
  /// Comportamento original — adiciona o socket à lista do tipo correspondente
  /// no ClienteManager sem nenhuma lógica adicional.
  void _registrarClientePadrao(
    Socket socket,
    TipoCliente tipoCliente,
    String enderecoRemoto,
  ) {
    clienteManager.registrar(socket, tipoCliente);
    print('[REGISTRO] $enderecoRemoto registrado como ${tipoCliente.sigla}');
    print('[STATUS] Conexões ativas — ${clienteManager.resumo}');

    logger.registrar(
      modulo: 'SRV',
      acao: AcaoSase.registrar.comando,
      dados: {
        'tipo_cliente': tipoCliente.sigla,
        'endereco': enderecoRemoto,
        'status': 'sucesso',
      },
    );
  }

  /// Registra um Terminal de Comunicação (TC).
  ///
  /// Difere do fluxo padrão porque:
  /// 1. Exige o campo extra `senha` no payload.
  /// 2. Valida se a senha existe em alguma das filas.
  /// 3. Responde imediatamente com a posição atual na fila.
  void _registrarTc(
    Socket socket,
    Map<String, dynamic> mensagem,
    String enderecoRemoto,
  ) {
    final senha = mensagem['senha'] as String?;

    if (senha == null || senha.isEmpty) {
      print('[AVISO] Registro TC sem campo "senha" de $enderecoRemoto');
      return;
    }

    // Senha não existe em nenhuma fila — rejeita e notifica o cliente
    if (!filaManager.contemSenha(senha)) {
      final payload = jsonEncode({
        'acao': AcaoSase.senhaInvalida.comando,
        'senha': senha,
      });
      socket.writeln(payload);
      print('[TC] Senha "$senha" não encontrada nas filas. $enderecoRemoto rejeitado.');
      return;
    }

    // Associa o socket à senha no ClienteManager
    clienteManager.registrarTc(socket, senha);

    // Calcula a posição inicial e responde imediatamente
    final posicao = filaManager.calcularPosicao(senha);
    final payload = jsonEncode({
      'acao': AcaoSase.posicaoFila.comando,
      'senha': senha,
      'posicao': posicao,
    });
    socket.writeln(payload);

    print('[TC] "$senha" registrado. Posição inicial: $posicao. ($enderecoRemoto)');

    logger.registrar(
      modulo: 'SRV',
      acao: AcaoSase.registrar.comando,
      dados: {
        'tipo_cliente': TipoCliente.tc.sigla,
        'senha': senha,
        'posicao_inicial': posicao,
        'endereco': enderecoRemoto,
        'status': 'sucesso',
      },
    );
  }
}
