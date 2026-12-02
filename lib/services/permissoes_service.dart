import 'package:permission_handler/permission_handler.dart';

/// Resultado simplificado de um pedido de permissão.
enum ResultadoPermissao {
  /// O usuário liberou a permissão.
  concedida,

  /// O usuário negou, mas o app ainda pode pedir de novo.
  negada,

  /// O usuário negou e marcou "não perguntar novamente" (ou negou duas
  /// vezes). Agora só dá para liberar pelas configurações do aparelho.
  negadaPermanentemente,
}

/// Centraliza os pedidos de permissão do app.
///
/// As permissões são pedidas só no momento em que o recurso vai ser
/// usado (ao tocar em "Tirar foto" e logo depois da foto, para a
/// localização), e não quando o app abre.
class PermissoesService {
  /// Pede a permissão da câmera.
  Future<ResultadoPermissao> pedirCamera() {
    return _pedir(Permission.camera);
  }

  /// Pede a permissão de localização (apenas enquanto o app está em uso).
  Future<ResultadoPermissao> pedirLocalizacao() {
    return _pedir(Permission.locationWhenInUse);
  }

  /// Abre a tela de configurações do app, para o usuário liberar uma
  /// permissão que foi negada permanentemente.
  Future<bool> abrirConfiguracoes() {
    return openAppSettings();
  }

  Future<ResultadoPermissao> _pedir(Permission permissao) async {
    final status = await permissao.request();

    if (status.isGranted || status.isLimited) {
      return ResultadoPermissao.concedida;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return ResultadoPermissao.negadaPermanentemente;
    }
    return ResultadoPermissao.negada;
  }
}
