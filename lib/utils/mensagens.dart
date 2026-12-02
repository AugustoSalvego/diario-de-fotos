import 'package:flutter/material.dart';

import '../services/permissoes_service.dart';

/// Mostra uma mensagem rápida (SnackBar) na parte de baixo da tela.
void mostrarMensagem(BuildContext context, String texto) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto)));
}

/// Explica que a permissão foi bloqueada ("não perguntar novamente") e
/// oferece abrir as configurações do app para o usuário liberar.
Future<void> mostrarDialogoPermissaoBloqueada(
  BuildContext context, {
  required String recurso,
  required String motivo,
}) {
  return showDialog<void>(
    context: context,
    builder: (contextoDialogo) => AlertDialog(
      icon: const Icon(Icons.block),
      title: Text('Permissão de $recurso bloqueada'),
      content: Text(
        '$motivo\n\n'
        'Para liberar, abra as configurações do app e ative a permissão de $recurso.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(contextoDialogo).pop(),
          child: const Text('Agora não'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(contextoDialogo).pop();
            PermissoesService().abrirConfiguracoes();
          },
          child: const Text('Abrir configurações'),
        ),
      ],
    ),
  );
}
