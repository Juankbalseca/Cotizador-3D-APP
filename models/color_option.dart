import 'package:flutter/material.dart';

class ColorOption {
  final String nombre;
  final Color color;
  final bool transparente;

  const ColorOption({
    required this.nombre,
    required this.color,
    this.transparente = false,
  });
}

const List<ColorOption> coloresBase = [
  ColorOption(nombre: 'Negro', color: Colors.black),
  ColorOption(nombre: 'Blanco', color: Colors.white),
  ColorOption(nombre: 'Rojo', color: Colors.red),
  ColorOption(nombre: 'Azul', color: Colors.blue),
  ColorOption(nombre: 'Verde', color: Colors.green),
  ColorOption(nombre: 'Amarillo', color: Colors.yellow),
  ColorOption(nombre: 'Gris', color: Colors.grey),
  ColorOption(nombre: 'Naranja', color: Colors.orange),
  ColorOption(nombre: 'Morado', color: Colors.purple),
  ColorOption(
    nombre: 'Transparente',
    color: Color(0x66FFFFFF),
    transparente: true,
  ),
];
