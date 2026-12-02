import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import '../models/registro.dart';
import '../services/armazenamento_service.dart';
import '../services/foto_service.dart';
import '../services/localizacao_service.dart';
import '../services/permissoes_service.dart';
import '../utils/formatacao.dart';
import '../utils/mensagens.dart';

/// Tela 2 — Novo registro: tira a foto, busca a localização e salva.
class TelaNovoRegistro extends StatefulWidget {
  const TelaNovoRegistro({super.key});

  @override
  State<TelaNovoRegistro> createState() => _TelaNovoRegistroState();
}

class _TelaNovoRegistroState extends State<TelaNovoRegistro> {
  final PermissoesService _permissoes = PermissoesService();
  final FotoService _fotoService = FotoService();
  final LocalizacaoService _localizacaoService = LocalizacaoService();
  final ArmazenamentoService _armazenamento = ArmazenamentoService();
  final TextEditingController _descricaoController = TextEditingController();
  final TextEditingController _localController = TextEditingController();

  String? _caminhoFotoTemporaria; // foto tirada, ainda não salva
  DateTime? _momentoDaFoto;
  bool _fotoDaGaleria = false; // foto antiga: o local é digitado pelo usuário

  Position? _posicao; // localização obtida (null se não houver)
  bool _buscandoLocalizacao = false;
  String? _avisoLocalizacao; // mensagem de erro ou de permissão negada
  bool _localizacaoBloqueada = false; // negada permanentemente

  bool _salvando = false;

  @override
  void dispose() {
    _descricaoController.dispose();
    _localController.dispose();
    super.dispose();
  }

  // ============================== CÂMERA ==============================

  /// Pede a permissão da câmera no momento do uso e, se liberada,
  /// abre a câmera. Se for negada, explica e o app continua funcionando.
  Future<void> _tirarFoto() async {
    final resultado = await _permissoes.pedirCamera();
    if (!mounted) return;

    switch (resultado) {
      case ResultadoPermissao.concedida:
        await _obterFoto(_fotoService.tirarFoto, daCamera: true);
      case ResultadoPermissao.negada:
        mostrarMensagem(
          context,
          'Permissão da câmera negada. Sem ela não dá para tirar a foto, '
          'mas você ainda pode escolher uma imagem da galeria.',
        );
      case ResultadoPermissao.negadaPermanentemente:
        await mostrarDialogoPermissaoBloqueada(
          context,
          recurso: 'câmera',
          motivo: 'A câmera é usada para tirar a foto do registro. '
              'Enquanto ela estiver bloqueada, você pode usar uma imagem da galeria.',
        );
    }
  }

  /// Adiciona uma foto que já está no aparelho. Também serve de
  /// alternativa quando a câmera é negada.
  Future<void> _escolherDaGaleria() async {
    await _obterFoto(_fotoService.escolherDaGaleria, daCamera: false);
  }

  /// Executa a câmera ou a galeria e trata cancelamento e erros.
  Future<void> _obterFoto(
    Future<String?> Function() abrirSeletor, {
    required bool daCamera,
  }) async {
    try {
      final caminho = await abrirSeletor();
      if (!mounted || caminho == null) return; // usuário cancelou

      setState(() {
        _caminhoFotoTemporaria = caminho;
        _momentoDaFoto = DateTime.now();
        _fotoDaGaleria = !daCamera;
      });

      // Foto tirada agora: registra o local em que ela foi tirada.
      // Foto da galeria: pode ter sido tirada em outro lugar, então o
      // usuário digita o local ou toca em "Usar minha localização".
      if (daCamera && _posicao == null) {
        await _buscarLocalizacao();
      }
    } on PlatformException catch (erro) {
      if (!mounted) return;
      mostrarMensagem(context, 'Não foi possível abrir a câmera/galeria: ${erro.message ?? erro.code}');
    }
  }

  // ============================ LOCALIZAÇÃO ============================

  /// Pede a permissão de localização e busca a posição atual.
  /// Se for negada, o registro ainda pode ser salvo, só que sem coordenadas.
  Future<void> _buscarLocalizacao() async {
    final resultado = await _permissoes.pedirLocalizacao();
    if (!mounted) return;

    if (resultado != ResultadoPermissao.concedida) {
      setState(() {
        _posicao = null;
        _localizacaoBloqueada = resultado == ResultadoPermissao.negadaPermanentemente;
        _avisoLocalizacao = _localizacaoBloqueada
            ? 'A permissão de localização está bloqueada. O registro será salvo sem '
                'coordenadas, mas você pode digitar o local abaixo. Para liberar, '
                'toque em "Abrir configurações".'
            : 'Permissão de localização negada. O registro será salvo sem '
                'coordenadas, mas você pode digitar o local abaixo.';
      });
      return;
    }

    setState(() {
      _buscandoLocalizacao = true;
      _localizacaoBloqueada = false;
      _avisoLocalizacao = null;
    });

    try {
      final posicao = await _localizacaoService.obterPosicaoAtual();
      if (!mounted) return;
      setState(() => _posicao = posicao);
    } on LocalizacaoException catch (erro) {
      if (!mounted) return;
      setState(() => _avisoLocalizacao = erro.mensagem);
    } catch (erro) {
      if (!mounted) return;
      setState(() => _avisoLocalizacao = 'Erro ao buscar a localização. Tente de novo.');
    } finally {
      if (mounted) {
        setState(() => _buscandoLocalizacao = false);
      }
    }
  }

  Future<void> _abrirConfiguracoesDeLocalizacao() async {
    await _permissoes.abrirConfiguracoes();
    if (!mounted) return;
    // Ao voltar das configurações, o usuário pode tentar de novo.
    setState(() => _localizacaoBloqueada = false);
  }

  // =============================== SALVAR ===============================

  Future<void> _salvar() async {
    final caminhoTemporario = _caminhoFotoTemporaria;
    if (caminhoTemporario == null) return;

    setState(() => _salvando = true);
    try {
      final caminhoDefinitivo = await _fotoService.salvarFotoNoApp(caminhoTemporario);
      final agora = DateTime.now();

      final registro = Registro(
        id: agora.millisecondsSinceEpoch.toString(),
        caminhoFoto: caminhoDefinitivo,
        descricao: _descricaoController.text.trim(),
        nomeLocal: _localController.text.trim(),
        dataHora: _momentoDaFoto ?? agora,
        latitude: _posicao?.latitude,
        longitude: _posicao?.longitude,
      );

      await _armazenamento.adicionarRegistro(registro);
      if (!mounted) return;
      Navigator.of(context).pop(true); // avisa a tela inicial que salvou
    } catch (erro) {
      if (!mounted) return;
      setState(() => _salvando = false);
      mostrarMensagem(context, 'Erro ao salvar o registro. Tente de novo.');
    }
  }

  // ================================ TELA ================================

  @override
  Widget build(BuildContext context) {
    final temFoto = _caminhoFotoTemporaria != null;
    final podeSalvar = temFoto && !_buscandoLocalizacao && !_salvando;

    return Scaffold(
      appBar: AppBar(title: const Text('Novo registro')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _construirPreviaDaFoto(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _salvando ? null : _tirarFoto,
                  icon: const Icon(Icons.photo_camera),
                  label: Text(temFoto ? 'Tirar outra' : 'Tirar foto'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _salvando ? null : _escolherDaGaleria,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galeria'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _construirCartaoDeLocalizacao(),
          const SizedBox(height: 16),
          TextField(
            controller: _localController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Local (opcional)',
              hintText: 'Ex.: Praça da Matriz, Bandeirantes',
              prefixIcon: Icon(Icons.place_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descricaoController,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Descrição (opcional)',
              hintText: 'Ex.: Pôr do sol na praça',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: podeSalvar ? _salvar : null,
            icon: _salvando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: Text(_salvando ? 'Salvando...' : 'Salvar registro'),
          ),
          if (!temFoto)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Tire uma foto para poder salvar o registro.',
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }

  Widget _construirPreviaDaFoto() {
    final caminho = _caminhoFotoTemporaria;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: caminho == null
            ? Container(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined, size: 48),
                    SizedBox(height: 8),
                    Text('Nenhuma foto ainda'),
                  ],
                ),
              )
            : Image.file(File(caminho), fit: BoxFit.cover),
      ),
    );
  }

  String _textoBotaoLocalizacao() {
    if (_posicao != null) return 'Atualizar';
    if (_avisoLocalizacao != null) return 'Tentar de novo';
    return 'Usar minha localização';
  }

  Widget _construirCartaoDeLocalizacao() {
    final Widget conteudo;

    if (_buscandoLocalizacao) {
      // Mensagem de carregamento enquanto o GPS responde
      conteudo = const Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 12),
          Expanded(child: Text('Buscando localização...')),
        ],
      );
    } else if (_posicao != null) {
      conteudo = Text(
        '${formatarCoordenadas(_posicao!.latitude, _posicao!.longitude)}\n'
        'Precisão aproximada: ${_posicao!.accuracy.round()} m',
      );
    } else if (_avisoLocalizacao != null) {
      conteudo = Text(
        _avisoLocalizacao!,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      );
    } else if (_fotoDaGaleria) {
      conteudo = const Text(
        'Foto da galeria: digite o local abaixo ou toque em "Usar minha localização".',
      );
    } else {
      conteudo = const Text('A localização é registrada logo depois da foto.');
    }

    // O botão só aparece depois da foto e quando não está carregando.
    final mostrarBotao = _caminhoFotoTemporaria != null && !_buscandoLocalizacao;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on_outlined),
                const SizedBox(width: 8),
                Text('Localização', style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            conteudo,
            if (mostrarBotao)
              Align(
                alignment: Alignment.centerRight,
                child: _localizacaoBloqueada
                    ? TextButton.icon(
                        onPressed: _abrirConfiguracoesDeLocalizacao,
                        icon: const Icon(Icons.settings_outlined),
                        label: const Text('Abrir configurações'),
                      )
                    : TextButton.icon(
                        onPressed: _buscarLocalizacao,
                        icon: const Icon(Icons.my_location),
                        label: Text(_textoBotaoLocalizacao()),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
