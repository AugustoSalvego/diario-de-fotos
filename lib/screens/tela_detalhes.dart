import 'dart:io';

import 'package:flutter/material.dart';

import '../models/registro.dart';
import '../services/armazenamento_service.dart';
import '../services/foto_service.dart';
import '../services/mapa_service.dart';
import '../utils/formatacao.dart';
import '../utils/mensagens.dart';

/// Tela 3 — Detalhes de um registro: foto grande, dados, abrir no mapa
/// e excluir.
class TelaDetalhes extends StatelessWidget {
  final Registro registro;

  const TelaDetalhes({super.key, required this.registro});

  /// Abre o local do registro no Google Maps (app ou navegador).
  Future<void> _abrirNoMapa(BuildContext context) async {
    final abriu = await MapaService().abrirRegistroNoMapa(registro);
    if (!abriu && context.mounted) {
      mostrarMensagem(
        context,
        'Não foi possível abrir o mapa. Verifique se há um navegador ou o Google Maps no aparelho.',
      );
    }
  }

  /// Pede confirmação, apaga o registro e a foto, e volta para a lista.
  Future<void> _excluir(BuildContext context) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (contextoDialogo) => AlertDialog(
        title: const Text('Excluir registro?'),
        content: const Text('A foto e os dados deste registro serão apagados do aparelho.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contextoDialogo).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contextoDialogo).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;

    try {
      await ArmazenamentoService().removerRegistro(registro.id);
      await FotoService().apagarFoto(registro.caminhoFoto);
      if (!context.mounted) return;
      Navigator.of(context).pop(true); // avisa a lista que excluiu
    } catch (erro) {
      if (!context.mounted) return;
      mostrarMensagem(context, 'Erro ao excluir o registro. Tente de novo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textoCoordenadas = registro.temLocalizacao
        ? formatarCoordenadas(registro.latitude!, registro.longitude!)
        : 'Coordenadas não registradas';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes'),
        actions: [
          IconButton(
            tooltip: 'Excluir',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _excluir(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(registro.caminhoFoto),
              fit: BoxFit.cover,
              errorBuilder: (context, erro, pilha) => const SizedBox(
                height: 200,
                child: Center(child: Text('Foto não encontrada no aparelho.')),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            registro.descricao.isEmpty ? '(sem descrição)' : registro.descricao,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          _linhaDeInformacao(Icons.schedule, formatarDataHora(registro.dataHora)),
          if (registro.nomeLocal.isNotEmpty)
            _linhaDeInformacao(Icons.place_outlined, registro.nomeLocal),
          _linhaDeInformacao(Icons.my_location, textoCoordenadas),
          const SizedBox(height: 24),
          if (registro.temLocal)
            FilledButton.icon(
              onPressed: () => _abrirNoMapa(context),
              icon: const Icon(Icons.map_outlined),
              label: const Text('Abrir no mapa'),
            )
          else
            const Text(
              'Este registro foi salvo sem local '
              '(permissão negada ou GPS indisponível, e nenhum local digitado).',
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }

  Widget _linhaDeInformacao(IconData icone, String texto) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icone, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(texto)),
        ],
      ),
    );
  }
}
