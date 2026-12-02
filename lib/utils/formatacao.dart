// Funções para mostrar datas e coordenadas de forma legível.

String _doisDigitos(int numero) => numero.toString().padLeft(2, '0');

/// Ex.: 02/12/2026 às 18:54
String formatarDataHora(DateTime data) {
  return '${_doisDigitos(data.day)}/${_doisDigitos(data.month)}/${data.year} '
      'às ${_doisDigitos(data.hour)}:${_doisDigitos(data.minute)}';
}

/// Ex.: -23.55052, -46.63331
String formatarCoordenadas(double latitude, double longitude) {
  return '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
}
