import 'dart:io';

import 'package:flutter/material.dart';

import '../models/registro.dart';
import '../services/armazenamento_service.dart';
import '../utils/formatacao.dart';
import '../utils/mensagens.dart';
import 'tela_detalhes.dart';
import 'tela_novo_registro.dart';

/// Tela 1 — Lista de registros salvos no aparelho.
class TelaInicial extends StatefulWidget {
  const TelaInicial({super.key});

  @override
  State<TelaInicial> createState() => _TelaInicialState();
}

class _TelaInicialState extends State<TelaInicial> {
  final ArmazenamentoService _armazenamento = ArmazenamentoService();

  List<Registro> _registros = [];
  bool _carregando = true;
  String? _mensagemErro;

  @override
  void initState() {
    super.initState();
    _carregarRegistros();
  }

  /// Lê os registros guardados no SharedPreferences.
  Future<void> _carregarRegistros() async {
    try {
      final registros = await _armazenamento.carregarRegistros();
      if (!mounted) return;
      setState(() {
        _registros = registros;
        _carregando = false;
        _mensagemErro = null;
      });
    } catch (erro) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _mensagemErro = 'Não foi possível carregar os registros salvos.';
      });
    }
  }

  void _tentarCarregarDeNovo() {
    setState(() {
      _carregando = true;
      _mensagemErro = null;
    });
    _carregarRegistros();
  }

  /// Vai para a tela de novo registro. Se o usuário salvar, recarrega a lista.
  Future<void> _abrirNovoRegistro() async {
    final salvou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const TelaNovoRegistro()),
    );
    if (salvou == true) {
      await _carregarRegistros();
      if (!mounted) return;
      mostrarMensagem(context, 'Registro salvo no diário!');
    }
  }

  /// Vai para a tela de detalhes. Se o registro for excluído, recarrega a lista.
  Future<void> _abrirDetalhes(Registro registro) async {
    final excluiu = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => TelaDetalhes(registro: registro)),
    );
    if (excluiu == true) {
      await _carregarRegistros();
      if (!mounted) return;
      mostrarMensagem(context, 'Registro excluído.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diário de Fotos'),
      ),
      body: _construirCorpo(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirNovoRegistro,
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Novo registro'),
      ),
    );
  }

  Widget _construirCorpo() {
    // 1) Carregando
    if (_carregando) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Carregando registros...'),
          ],
        ),
      );
    }

    // 2) Erro ao ler os dados
    if (_mensagemErro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 12),
              Text(_mensagemErro!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _tentarCarregarDeNovo,
                child: const Text('Tentar de novo'),
              ),
            ],
          ),
        ),
      );
    }

    // 3) Lista vazia
    if (_registros.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.photo_album_outlined, size: 64),
              SizedBox(height: 12),
              Text(
                'Nenhum registro ainda.\n'
                'Toque em "Novo registro" para tirar a primeira foto.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // 4) Lista de registros
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 96), // espaço para o botão flutuante
      itemCount: _registros.length,
      itemBuilder: (context, indice) => _construirItem(_registros[indice]),
    );
  }

  Widget _construirItem(Registro registro) {
    // Mostra o nome digitado; se não houver, as coordenadas do GPS.
    final String textoLocalizacao;
    if (registro.nomeLocal.isNotEmpty) {
      textoLocalizacao = registro.nomeLocal;
    } else if (registro.temLocalizacao) {
      textoLocalizacao = formatarCoordenadas(registro.latitude!, registro.longitude!);
    } else {
      textoLocalizacao = 'Sem localização';
    }

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(registro.caminhoFoto),
            width: 64,
            height: 64,
            fit: BoxFit.cover,
            cacheWidth: 200, // carrega uma versão menor, só para a miniatura
            errorBuilder: (context, erro, pilha) => const SizedBox(
              width: 64,
              height: 64,
              child: Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
        title: Text(
          registro.descricao.isEmpty ? '(sem descrição)' : registro.descricao,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text('${formatarDataHora(registro.dataHora)}\n$textoLocalizacao'),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _abrirDetalhes(registro),
      ),
    );
  }
}
