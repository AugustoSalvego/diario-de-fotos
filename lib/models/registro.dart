/// Um registro do diário: uma foto, a data e hora em que foi tirada,
/// uma descrição opcional e, se o usuário permitiu, a localização.
class Registro {
  final String id;
  final String caminhoFoto;
  final String descricao;
  final DateTime dataHora;
  final double? latitude;
  final double? longitude;

  const Registro({
    required this.id,
    required this.caminhoFoto,
    required this.descricao,
    required this.dataHora,
    this.latitude,
    this.longitude,
  });

  /// Verdadeiro quando o registro tem coordenadas salvas.
  bool get temLocalizacao => latitude != null && longitude != null;

  /// Converte o registro em um Map, para ser salvo como JSON.
  Map<String, dynamic> paraMapa() {
    return {
      'id': id,
      'caminhoFoto': caminhoFoto,
      'descricao': descricao,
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
      dataHora: DateTime.parse(mapa['dataHora'] as String),
      latitude: (mapa['latitude'] as num?)?.toDouble(),
      longitude: (mapa['longitude'] as num?)?.toDouble(),
    );
  }
}
