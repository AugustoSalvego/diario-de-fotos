import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/registro.dart';

/// Guarda e lê os registros do diário usando SharedPreferences.
///
/// A lista inteira é convertida em um texto JSON e salva em uma única
/// chave. Assim os registros continuam no aparelho mesmo depois que o
/// app é fechado e aberto de novo.
class ArmazenamentoService {
  static const String _chaveRegistros = 'registros_diario';

  /// Lê todos os registros salvos, do mais recente para o mais antigo.
  Future<List<Registro>> carregarRegistros() async {
    final prefs = await SharedPreferences.getInstance();
    final textoJson = prefs.getString(_chaveRegistros);

    // Primeira vez que o app abre: ainda não há nada salvo.
    if (textoJson == null || textoJson.isEmpty) {
      return [];
    }

    final listaJson = jsonDecode(textoJson) as List<dynamic>;
    final registros = listaJson
        .map((item) => Registro.deMapa(item as Map<String, dynamic>))
        .toList();

    registros.sort((a, b) => b.dataHora.compareTo(a.dataHora));
    return registros;
  }

  /// Salva a lista completa de registros (substitui o que havia antes).
  Future<void> salvarRegistros(List<Registro> registros) async {
    final prefs = await SharedPreferences.getInstance();
    final listaJson = registros.map((registro) => registro.paraMapa()).toList();
    await prefs.setString(_chaveRegistros, jsonEncode(listaJson));
  }

  /// Adiciona um novo registro no início da lista e salva.
  Future<void> adicionarRegistro(Registro novoRegistro) async {
    final registros = await carregarRegistros();
    registros.insert(0, novoRegistro);
    await salvarRegistros(registros);
  }

  /// Remove o registro com o id informado e salva.
  Future<void> removerRegistro(String id) async {
    final registros = await carregarRegistros();
    registros.removeWhere((registro) => registro.id == id);
    await salvarRegistros(registros);
  }
}
