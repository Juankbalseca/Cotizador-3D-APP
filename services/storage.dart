import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/material_record.dart';
import '../models/cotizacion_record.dart';

class StorageService {
  static const String materialesKey = 'materiales';
  static const String cotizacionesKey = 'cotizaciones';

  static Future<List<MaterialRecord>> cargarMateriales() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(materialesKey);

    if (data == null || data.isEmpty) {
      return [];
    }

    final List decoded = jsonDecode(data);

    return decoded.map((item) {
      return MaterialRecord.fromMap(Map<String, dynamic>.from(item));
    }).toList();
  }

  static Future<void> guardarMateriales(List<MaterialRecord> materiales) async {
    final prefs = await SharedPreferences.getInstance();

    final data = jsonEncode(
      materiales.map((material) => material.toMap()).toList(),
    );

    await prefs.setString(materialesKey, data);
  }

  static Future<List<CotizacionRecord>> cargarCotizaciones() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(cotizacionesKey);

    if (data == null || data.isEmpty) {
      return [];
    }

    final List decoded = jsonDecode(data);

    return decoded.map((item) {
      return CotizacionRecord.fromMap(Map<String, dynamic>.from(item));
    }).toList();
  }

  static Future<void> guardarCotizaciones(
    List<CotizacionRecord> cotizaciones,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final data = jsonEncode(
      cotizaciones.map((cotizacion) => cotizacion.toMap()).toList(),
    );

    await prefs.setString(cotizacionesKey, data);
  }
}
