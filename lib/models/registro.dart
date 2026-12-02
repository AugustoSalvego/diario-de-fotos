/// Um registro do diário: uma foto, a data e hora, uma descrição opcional,
/// o nome do local digitado pelo usuário (opcional) e, se o usuário
/// permitiu, as coordenadas do GPS.
class Registro {
  final String id;
  final String caminhoFoto;
  final String descricao;
  final String nomeLocal;
  final DateTime dataHora;
  final double? latitude;
  final double? longitude;

  const Registro({
    required this.id,
    required this.caminhoFoto,
    required this.descricao,
    required this.dataHora,
    this.nomeLocal = '',
    this.latitude,
    this.longitude,
  });

  /// Verdadeiro quando o registro tem coordenadas do GPS salvas.
  bool get temLocalizacao => latitude != null && longitude != null;

  /// Verdadeiro quando há algum local para abrir no mapa
  /// (coordenadas do GPS ou o nome digitado).
  bool get temLocal => temLocalizacao || nomeLocal.isNotEmpty;

  /// Converte o registro em um Map, para ser salvo como JSON.
  Map<String, dynamic> paraMapa() {
    return {
      'id': id,
      'caminhoFoto': caminhoFoto,
      'descricao': descricao,
      'nomeLocal': nomeLocal,
      'dataHora': dataHora.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  /// Cria um registro a partir do Map lido do JSON salvo.
  factory Registro.deMapa(Map<String, dynamic> mapa) {
    return Registro(
      id: mapa['id'] as String,
      caminhoFoto: mapa['caminhoFoto'] as String,
      descricao: (mapa['descricao'] as String?) ?? '',
      nomeLocal: (mapa['nomeLocal'] as String?) ?? '',
      dataHora: DateTime.parse(mapa['dataHora'] as String),
      latitude: (mapa['latitude'] as num?)?.toDouble(),
      longitude: (mapa['longitude'] as num?)?.toDouble(),
    );
  }
}
