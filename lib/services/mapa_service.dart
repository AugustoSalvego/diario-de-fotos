import 'package:url_launcher/url_launcher.dart';

import '../models/registro.dart';

/// Abre o local de um registro no mapa usando o pacote url_launcher.
class MapaService {
  /// Abre o registro no Google Maps (app ou navegador). Usa as
  /// coordenadas do GPS quando existem; se não, pesquisa o nome do local.
  /// Retorna false se nenhum app conseguir abrir o link.
  Future<bool> abrirRegistroNoMapa(Registro registro) {
    final pesquisa = registro.temLocalizacao
        ? '${registro.latitude},${registro.longitude}'
        : registro.nomeLocal;
    return _abrirPesquisa(pesquisa);
  }

  Future<bool> _abrirPesquisa(String pesquisa) async {
    final link = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': pesquisa,
    });
    try {
      return await launchUrl(link, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
