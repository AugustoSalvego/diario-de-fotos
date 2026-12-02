import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// Erro de localização com uma mensagem pronta para mostrar ao usuário.
class LocalizacaoException implements Exception {
  final String mensagem;

  LocalizacaoException(this.mensagem);

  @override
  String toString() => mensagem;
}

/// Busca a localização atual do aparelho com o pacote geolocator.
///
/// Antes de chamar [obterPosicaoAtual], a permissão de localização já
/// deve ter sido concedida (ver PermissoesService).
class LocalizacaoService {
  /// Tempo máximo esperando o GPS responder.
  static const Duration _tempoLimite = Duration(seconds: 15);

  Future<Position> obterPosicaoAtual() async {
    // A permissão pode estar liberada e mesmo assim o GPS estar desligado.
    final gpsLigado = await Geolocator.isLocationServiceEnabled();
    if (!gpsLigado) {
      throw LocalizacaoException(
        'A localização do aparelho está desligada. '
        'Ative o GPS e toque em "Tentar de novo".',
      );
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: _tempoLimite,
        ),
      );
    } on TimeoutException {
      // O GPS demorou demais. Tenta usar a última posição conhecida.
      final ultimaPosicao = await Geolocator.getLastKnownPosition();
      if (ultimaPosicao != null) {
        return ultimaPosicao;
      }
      throw LocalizacaoException(
        'O GPS demorou demais para responder. '
        'Tente de novo, de preferência perto de uma janela ou ao ar livre.',
      );
    } on LocationServiceDisabledException {
      throw LocalizacaoException(
        'A localização do aparelho foi desligada. '
        'Ative o GPS e toque em "Tentar de novo".',
      );
    }
  }
}
