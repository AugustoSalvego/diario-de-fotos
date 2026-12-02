import 'package:url_launcher/url_launcher.dart';

/// Abre uma coordenada no mapa usando o pacote url_launcher.
class MapaService {
  /// Abre o ponto no Google Maps (app ou navegador).
  /// Retorna false se nenhum app conseguir abrir o link.
  Future<bool> abrirNoMapa(double latitude, double longitude) async {
    final link = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
    );
    try {
      return await launchUrl(link, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
