String unidadPorTipo(String tipo) {
  return tipo.toLowerCase() == 'resina' ? 'litro' : 'kg';
}

String simboloMoneda(String moneda) {
  switch (moneda) {
    case 'USD':
      return '\$';
    case 'EUR':
      return '€';
    default:
      return '\$';
  }
}

/// Calcula el costo del material considerando la unidad
/// Para kg: convierte de gramos a kg
/// Para litro: usa la cantidad tal cual
double calcularCostoMaterial(
  double precioUnitario,
  double cantidad,
  String unidad,
) {
  if (unidad == 'litro') {
    return precioUnitario * cantidad;
  }
  // Para kg: cantidad viene en gramos, convertir a kg
  return (precioUnitario / 1000) * cantidad;
}

/// Valida que el valor sea positivo
bool esValorValido(double valor, {bool permitirCero = false}) {
  if (permitirCero) {
    return valor >= 0;
  }
  return valor > 0;
}

/// Obtiene mensajes de error detallados
String obtenerMensajeError(Map<String, bool> errores) {
  final erroresActivos = errores.entries
      .where((e) => e.value)
      .map((e) => e.key)
      .toList();

  if (erroresActivos.isEmpty) {
    return '';
  }

  if (erroresActivos.length == 1) {
    return erroresActivos.first;
  }

  return 'Errores: ${erroresActivos.join(', ')}';
}
