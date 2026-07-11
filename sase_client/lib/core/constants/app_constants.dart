import 'dart:io';

/// Constantes globais do projeto SASE Client.
class AppConstants {
  AppConstants._();

  // Configurações do servidor TCP
  // Para windows '127.0.0.1';
  // O emulador Android não compartilha o loopback da máquina host.
  // O IP 10.0.2.2 é reservado pelo AVD para apontar ao localhost do PC.
  static String get serverHost {
    if (Platform.isAndroid) return '10.0.2.2';
    return '127.0.0.1';
  }
  // Em dispositivos físicos, use o IP real da máquina na rede local.
  // Algo como 192.168.0.12

  static const int serverPort = 4040;

  // Rotas nomeadas do GetX
  static const String routeHome = '/';
  static const String routeTs = '/ts';
  static const String routeTa = '/ta';
  static const String routeTaAtendimento = '/ta/atendimento';
  static const String routeTv = '/tv';
  static const String routeTc = '/tc';

  //music
  static const String song = "sounds/ding.wav";
}
