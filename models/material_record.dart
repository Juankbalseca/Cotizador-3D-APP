class MaterialRecord {
  final String tipo;
  final String colorNombre;
  final String marca;
  final int numeroRollo;
  final double precio;
  final String unidad;
  final double cantidadInicial;
  final double cantidadDisponible;

  const MaterialRecord({
    required this.tipo,
    required this.colorNombre,
    required this.marca,
    required this.numeroRollo,
    required this.precio,
    required this.unidad,
    required this.cantidadInicial,
    required this.cantidadDisponible,
  });

  Map<String, dynamic> toMap() {
    return {
      'tipo': tipo,
      'colorNombre': colorNombre,
      'marca': marca,
      'numeroRollo': numeroRollo,
      'precio': precio,
      'unidad': unidad,
      'cantidadInicial': cantidadInicial,
      'cantidadDisponible': cantidadDisponible,
    };
  }

  factory MaterialRecord.fromMap(Map<String, dynamic> map) {
    return MaterialRecord(
      tipo: map['tipo'] ?? '',
      colorNombre: map['colorNombre'] ?? '',
      marca: map['marca'] ?? 'Genérico',
      numeroRollo: map['numeroRollo'] ?? 1,
      precio: (map['precio'] as num?)?.toDouble() ?? 0,
      unidad: map['unidad'] ?? 'kg',
      cantidadInicial: (map['cantidadInicial'] as num?)?.toDouble() ?? 0,
      cantidadDisponible: (map['cantidadDisponible'] as num?)?.toDouble() ?? 0,
    );
  }

  MaterialRecord copyWith({
    String? tipo,
    String? colorNombre,
    String? marca,
    int? numeroRollo,
    double? precio,
    String? unidad,
    double? cantidadInicial,
    double? cantidadDisponible,
  }) {
    return MaterialRecord(
      tipo: tipo ?? this.tipo,
      colorNombre: colorNombre ?? this.colorNombre,
      marca: marca ?? this.marca,
      numeroRollo: numeroRollo ?? this.numeroRollo,
      precio: precio ?? this.precio,
      unidad: unidad ?? this.unidad,
      cantidadInicial: cantidadInicial ?? this.cantidadInicial,
      cantidadDisponible: cantidadDisponible ?? this.cantidadDisponible,
    );
  }

  double get porcentajeDisponible {
    if (cantidadInicial <= 0) return 0;
    return cantidadDisponible / cantidadInicial;
  }

  bool get stockBajo {
    return porcentajeDisponible > 0 && porcentajeDisponible < 0.15;
  }

  bool get sinStock {
    return cantidadDisponible <= 0;
  }

  String get nombreCompleto {
    return '$tipo $colorNombre — $marca #$numeroRollo';
  }
}
