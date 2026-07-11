import 'package:sase_server/src/enums/sase_enums.dart';

/// Gerencia o estado interno das filas de senhas.
///
/// Mantém as filas Normal ("N") e Prioritária ("P") e aplica
/// a regra de intercalação para garantir o balanceamento.
class FilaManager {
  final List<String> _filaNormal = [];
  final List<String> _filaPrioritaria = [];

  /// Controla a regra de intercalação.
  /// 
  /// Regra: a cada 2 senhas normais chamadas, a próxima
  /// obrigatoriamente deve ser prioritária (se houver).
  int _normaisChamadasConsecutivas = 0;

  /// Adiciona uma nova senha à fila correspondente.
  ///
  /// [senha] - Ex: "N1", "P1".
  /// [tipo] - Enum que define se é Normal ou Prioritária.
  void adicionarSenha(String senha, TipoSenha tipo) {
    if (tipo == TipoSenha.prioritaria) {
      _filaPrioritaria.add(senha);
    } else {
      _filaNormal.add(senha);
    }
  }

  /// Aplica a regra de intercalação sobre as listas e contador fornecidos.
  ///
  /// Opera sobre as listas passadas por referência (mutáveis).
  /// Retorna a senha escolhida e o novo valor do contador, ou null se vazio.
  ///
  /// *** ESTA É A ÚNICA FONTE DA REGRA DE NEGÓCIO DA FILA. ***
  /// Para alterar a proporção (ex: de 2:1 para 3:1), edite apenas aqui.
  ({String senha, int novoContador})? _selecionarProxima(
    List<String> normal,
    List<String> prioritaria,
    int consecutivas,
  ) {
    if (normal.isEmpty && prioritaria.isEmpty) return null;

    String? senhaEscolhida;
    int proximoContador = consecutivas;

    if (consecutivas >= 2 && prioritaria.isNotEmpty) {
      proximoContador = 0;
      senhaEscolhida = prioritaria.removeAt(0);
    } else if (normal.isNotEmpty && consecutivas < 2) {
      proximoContador = consecutivas + 1;
      senhaEscolhida = normal.removeAt(0);
    } else if (prioritaria.isNotEmpty) {
      proximoContador = 0;
      senhaEscolhida = prioritaria.removeAt(0);
    } else if (normal.isNotEmpty) {
      proximoContador = consecutivas + 1;
      senhaEscolhida = normal.removeAt(0);
    }

    if (senhaEscolhida == null) return null;
    return (senha: senhaEscolhida, novoContador: proximoContador);
  }

  /// Retorna a próxima senha da fila de acordo com as regras,
  /// removendo-a da respectiva lista e atualizando o contador global.
  ///
  /// Retorna `null` se ambas as filas estiverem vazias.
  String? chamarProxima() {
    final resultado = _selecionarProxima(_filaNormal, _filaPrioritaria, _normaisChamadasConsecutivas);
    if (resultado == null) return null;
    
    _normaisChamadasConsecutivas = resultado.novoContador;
    return resultado.senha;
  }

  /// Calcula a posição estimada de [senha] na ordem de chamadas,
  /// respeitando a regra de intercalação atual.
  ///
  /// Retorna null se a senha não estiver em nenhuma fila.
  /// Não modifica o estado interno das filas.
  int? calcularPosicao(String senha) {
    final normal = List<String>.from(_filaNormal);
    final prioritaria = List<String>.from(_filaPrioritaria);
    int consecutivas = _normaisChamadasConsecutivas;
    int posicao = 0;

    while (normal.isNotEmpty || prioritaria.isNotEmpty) {
      posicao++;
      final resultado = _selecionarProxima(normal, prioritaria, consecutivas);
      if (resultado == null) break;
      
      consecutivas = resultado.novoContador;
      if (resultado.senha == senha) return posicao;
    }

    return null;
  }

  /// Verifica se uma senha está em alguma das filas.
  bool contemSenha(String senha) =>
      _filaNormal.contains(senha) || _filaPrioritaria.contains(senha);

  /// Retorna o tamanho atual da fila Normal.
  int get tamanhoFilaNormal => _filaNormal.length;

  /// Retorna o tamanho atual da fila Prioritária.
  int get tamanhoFilaPrioritaria => _filaPrioritaria.length;
  
  /// Limpa todas as filas e reseta os contadores.
  void resetar() {
    _filaNormal.clear();
    _filaPrioritaria.clear();
    _normaisChamadasConsecutivas = 0;
  }
}
