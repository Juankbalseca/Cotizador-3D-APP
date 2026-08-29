class CotizacionRecord {
  final String fecha;
  final String material;
  final double precio;
  final String moneda;

  const CotizacionRecord({
    required this.fecha,
    required this.material,
    required this.precio,
    required this.moneda,
  });

  Map<String, dynamic> toMap() {
    return {
      'fecha': fecha,
      'material': material,
      'precio': precio,
      'moneda': moneda,
    };
  }

  factory CotizacionRecord.fromMap(Map<String, dynamic> map) {
    return CotizacionRecord(
      fecha: map['fecha'] ?? '',
      material: map['material'] ?? '',
      precio: (map['precio'] as num?)?.toDouble() ?? 0,
      moneda: map['moneda'] ?? 'USD',
    );
  }
}
