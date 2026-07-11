import 'dart:io';

import 'package:sase_server/src/enums/sase_enums.dart';

/// Gerencia as conexões de clientes TCP classificadas por tipo.
///
/// Mantém listas separadas de Sockets para cada tipo de terminal:
/// - TS (Terminal de Senhas)
/// - TA (Terminal de Atendimento)
/// - TV (Terminal de Visualização)
///
/// Isso permite ao servidor realizar unicast (para um TA específico)
/// e broadcast (para todas as TVs) de forma eficiente.
class ClienteManager {
  /// Sockets de Terminais de Senhas conectados.
  final List<Socket> _terminaisSenha = [];

  /// Sockets de Terminais de Atendimento conectados.
  final List<Socket> _terminaisAtendimento = [];

  /// Sockets de Terminais de Visualização (TV).
  final List<Socket> _terminaisVisualizacao = [];

  /// Sockets de Terminais de Comunicação (TC), indexados pela senha do usuário.
  /// Exemplo: {'N015': Socket, 'P003': Socket}
  final Map<String, Socket> _terminaisComunicacao = {};

  /// Registra um socket na lista correspondente ao [tipoCliente].
  void registrar(Socket socket, TipoCliente tipoCliente) {
    switch (tipoCliente) {
      case TipoCliente.ts:
        _terminaisSenha.add(socket);
        break;
      case TipoCliente.ta:
        _terminaisAtendimento.add(socket);
        break;
      case TipoCliente.tv:
        _terminaisVisualizacao.add(socket);
        break;
      case TipoCliente.tc:
        break;
    }
  }

  /// Registra um TC associando sua senha ao socket.
  void registrarTc(Socket socket, String senha) {
    _terminaisComunicacao[senha] = socket;
  }

  /// Remove o socket de qualquer lista que ele pertença.
  void remover(Socket socket) {
    _terminaisSenha.remove(socket);
    _terminaisAtendimento.remove(socket);
    _terminaisVisualizacao.remove(socket);
    _terminaisComunicacao.removeWhere((_, s) => s == socket);
  }

  /// Retorna a lista de Sockets do tipo TV (para broadcast).
  List<Socket> get terminaisVisualizacao =>
      List.unmodifiable(_terminaisVisualizacao);

  /// Retorna a lista de Sockets do tipo TA.
  List<Socket> get terminaisAtendimento =>
      List.unmodifiable(_terminaisAtendimento);

  /// Retorna a lista de Sockets do tipo TS.
  List<Socket> get terminaisSenha => List.unmodifiable(_terminaisSenha);

  /// Retorna o total de clientes conectados.
  int get totalConectados =>
      _terminaisSenha.length +
      _terminaisAtendimento.length +
      _terminaisVisualizacao.length +
      _terminaisComunicacao.length;

  /// Retorna o socket do TC dono da [senha], ou null se não conectado.
  Socket? socketDeTc(String senha) => _terminaisComunicacao[senha];

  /// Retorna todas as entradas de TCs conectados (senha → socket).
  Map<String, Socket> get terminaisComunicacao =>
      Map.unmodifiable(_terminaisComunicacao);

  /// Retorna um resumo textual da quantidade de conexões ativas por tipo.
  String get resumo => 'TS: ${_terminaisSenha.length} | '
      'TA: ${_terminaisAtendimento.length} | '
      'TV: ${_terminaisVisualizacao.length} | '
      'TC: ${_terminaisComunicacao.length}';
}
