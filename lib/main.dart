import 'package:flutter/material.dart';

import 'screens/tela_inicial.dart';

/// Diário de Fotos com Localização
///
/// O usuário tira uma foto, o app registra a latitude e a longitude do
/// momento e guarda tudo no aparelho. Depois é possível ver a lista de
/// registros, abrir os detalhes de cada um e ver o local no mapa.
void main() {
  runApp(const DiarioFotosApp());
}

class DiarioFotosApp extends StatelessWidget {
  const DiarioFotosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Diário de Fotos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const TelaInicial(),
    );
  }
}
