import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Cuida das fotos: abrir a câmera (ou a galeria), copiar a foto para a
/// pasta permanente do app e apagar a foto quando o registro é excluído.
class FotoService {
  final ImagePicker _seletorDeImagem = ImagePicker();

  /// Abre a câmera do aparelho.
  /// Retorna o caminho temporário da foto, ou null se o usuário cancelar.
  Future<String?> tirarFoto() {
    return _selecionarImagem(ImageSource.camera);
  }

  /// Abre a galeria (usado como alternativa quando a câmera é negada).
  Future<String?> escolherDaGaleria() {
    return _selecionarImagem(ImageSource.gallery);
  }

  Future<String?> _selecionarImagem(ImageSource origem) async {
    final XFile? imagem = await _seletorDeImagem.pickImage(
      source: origem,
      maxWidth: 1600, // reduz a foto para não ocupar muito espaço
      imageQuality: 85,
    );
    return imagem?.path;
  }

  /// O image_picker coloca a foto numa pasta temporária (cache), que o
  /// Android pode limpar a qualquer momento. Por isso, ao salvar o
  /// registro, a foto é copiada para a pasta de documentos do app.
  Future<String> salvarFotoNoApp(String caminhoTemporario) async {
    final pastaDoApp = await getApplicationDocumentsDirectory();
    final nomeArquivo = 'foto_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final copia = await File(caminhoTemporario).copy('${pastaDoApp.path}/$nomeArquivo');
    return copia.path;
  }

  /// Apaga o arquivo da foto (se ele ainda existir).
  Future<void> apagarFoto(String caminho) async {
    final arquivo = File(caminho);
    if (await arquivo.exists()) {
      await arquivo.delete();
    }
  }
}
