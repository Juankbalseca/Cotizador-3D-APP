import 'package:flutter/material.dart';
import 'models/material_record.dart';
import 'models/cotizacion_record.dart';
import 'services/storage.dart';
import 'utils/helpers.dart';

void main() {
  runApp(const Cotizador3DApp());
}

class Cotizador3DApp extends StatelessWidget {
  const Cotizador3DApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cotizador 3D',
      theme: ThemeData.dark(),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    Widget page;

    if (selectedIndex == 0) {
      page = const CalculadoraPage();
    } else if (selectedIndex == 1) {
      page = const MaterialesPage();
    } else {
      page = const HistorialPage();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cotizador 3D'),
        centerTitle: true,
      ),
      body: page,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calculate),
            label: 'Cotizar',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory),
            label: 'Inventario',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Historial',
          ),
        ],
      ),
    );
  }
}

class CalculadoraPage extends StatefulWidget {
  const CalculadoraPage({super.key});

  @override
  State<CalculadoraPage> createState() => _CalculadoraPageState();
}

class _CalculadoraPageState extends State<CalculadoraPage> {
  final TextEditingController cantidadController = TextEditingController();
  final TextEditingController precioController = TextEditingController();
  final TextEditingController horasController = TextEditingController();
  final TextEditingController consumoController = TextEditingController();
  final TextEditingController precioKwhController = TextEditingController();
  final TextEditingController valorMaquinaController = TextEditingController();
  final TextEditingController vidaUtilController = TextEditingController();
  final TextEditingController repuestosController = TextEditingController();
  final TextEditingController margenController = TextEditingController();
  final TextEditingController tasaCambioController = TextEditingController();
  final TextEditingController monedaPersonalizadaController =
      TextEditingController();
  final TextEditingController tipoController = TextEditingController();
  final TextEditingController colorController = TextEditingController();

  List<MaterialRecord> materiales = [];
  MaterialRecord? materialSeleccionado;

  String unidadSeleccionada = 'kg';
  String monedaSeleccionada = 'USD';

  double costoMaterial = 0;
  double costoElectricidad = 0;
  double costoMaquina = 0;
  double subtotal = 0;
  double ganancia = 0;
  double precioFinalUsd = 0;
  double costoTotal = 0;

  String mensajeError = '';

  final List<String> monedas = [
    'USD',
    'EUR',
    'COP',
    'MXN',
    'ARS',
    'PEN',
    'CLP',
    'BRL',
    'Otra moneda',
  ];

  @override
  void initState() {
    super.initState();
    cargarMateriales();
    tasaCambioController.text = '1';
  }

  Future<void> cargarMateriales() async {
    final loadedMateriales = await StorageService.cargarMateriales();
    setState(() {
      materiales = loadedMateriales;
    });
  }

  void seleccionarMaterial(MaterialRecord? material) {
    setState(() {
      materialSeleccionado = material;

      if (material != null) {
        tipoController.text = material.tipo;
        colorController.text = material.colorNombre;
        precioController.text = material.precio.toStringAsFixed(2);
        unidadSeleccionada = material.unidad;
      } else {
        tipoController.clear();
        colorController.clear();
        precioController.clear();
        unidadSeleccionada = 'kg';
      }
    });
  }

  String codigoMonedaFinal() {
    if (monedaSeleccionada == 'Otra moneda') {
      final codigo = monedaPersonalizadaController.text.trim().toUpperCase();
      return codigo.isEmpty ? 'MONEDA' : codigo;
    }

    return monedaSeleccionada;
  }

  String formatoNumero(double valor) {
    return valor.toStringAsFixed(2);
  }

  void calcularCosto() {
    final cantidad = double.tryParse(cantidadController.text) ?? 0;
    final precioMaterial = double.tryParse(precioController.text) ?? 0;
    final horas = double.tryParse(horasController.text) ?? 0;
    final consumo = double.tryParse(consumoController.text) ?? 0;
    final precioKwh = double.tryParse(precioKwhController.text) ?? 0;
    final valorMaquina = double.tryParse(valorMaquinaController.text) ?? 0;
    final vidaUtil = double.tryParse(vidaUtilController.text) ?? 0;
    final repuestos = double.tryParse(repuestosController.text) ?? 0;
    final margen = double.tryParse(margenController.text) ?? 0;
    final tasaCambio = double.tryParse(tasaCambioController.text) ?? 1;

    if (tipoController.text.trim().isEmpty ||
        colorController.text.trim().isEmpty) {
      setState(() {
        mensajeError = 'Selecciona o ingresa un tipo y color de material.';
      });
      return;
    }

    if (cantidad <= 0 ||
        precioMaterial <= 0 ||
        horas <= 0 ||
        consumo <= 0 ||
        precioKwh <= 0 ||
        valorMaquina <= 0 ||
        vidaUtil <= 0 ||
        repuestos < 0 ||
        margen < 0) {
      setState(() {
        mensajeError = 'Completa correctamente todos los campos numéricos.';
      });
      return;
    }

    if (monedaSeleccionada != 'USD' && tasaCambio <= 0) {
      setState(() {
        mensajeError = 'Ingresa una tasa de conversión válida.';
      });
      return;
    }

    if (monedaSeleccionada == 'Otra moneda' &&
        monedaPersonalizadaController.text.trim().isEmpty) {
      setState(() {
        mensajeError = 'Ingresa el código de la moneda personalizada.';
      });
      return;
    }

    final nuevoCostoMaterial = unidadSeleccionada == 'litro'
        ? precioMaterial * cantidad
        : (precioMaterial / 1000) * cantidad;

    final nuevoCostoElectricidad = horas * consumo * precioKwh;
    final costoMaquinaPorHora = valorMaquina / vidaUtil;
    final nuevoCostoMaquina = horas * costoMaquinaPorHora;

    final nuevoSubtotal =
        nuevoCostoMaterial + nuevoCostoElectricidad + nuevoCostoMaquina + repuestos;

    final nuevaGanancia = nuevoSubtotal * (margen / 100);
    final nuevoPrecioFinalUsd = nuevoSubtotal + nuevaGanancia;

    double nuevoCostoTotal = nuevoPrecioFinalUsd;
    if (monedaSeleccionada != 'USD') {
      nuevoCostoTotal = nuevoPrecioFinalUsd * tasaCambio;
    }

    setState(() {
      costoMaterial = nuevoCostoMaterial;
      costoElectricidad = nuevoCostoElectricidad;
      costoMaquina = nuevoCostoMaquina;
      subtotal = nuevoSubtotal;
      ganancia = nuevaGanancia;
      precioFinalUsd = nuevoPrecioFinalUsd;
      costoTotal = nuevoCostoTotal;
      mensajeError = '';
    });
  }

  Future<void> guardarCotizacion() async {
    if (costoTotal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Calcula el costo antes de guardar')),
      );
      return;
    }

    final descripcionMaterial = materialSeleccionado != null
        ? materialSeleccionado!.nombreCompleto
        : '${tipoController.text.trim()} - ${colorController.text.trim()}';

    final registro = CotizacionRecord(
      fecha: DateTime.now().toIso8601String(),
      material: descripcionMaterial,
      precio: costoTotal,
      moneda: codigoMonedaFinal(),
    );

    final historial = await StorageService.cargarCotizaciones();
    await StorageService.guardarCotizaciones([...historial, registro]);

    String mensajeStock = '';

    if (materialSeleccionado != null) {
      final cantidadUsada = double.tryParse(cantidadController.text) ?? 0;
      final descuentoInventario =
          unidadSeleccionada == 'litro' ? cantidadUsada : cantidadUsada / 1000;

      final listaActual = await StorageService.cargarMateriales();

      final index = listaActual.indexWhere(
        (m) =>
            m.tipo == materialSeleccionado!.tipo &&
            m.colorNombre == materialSeleccionado!.colorNombre &&
            m.marca == materialSeleccionado!.marca &&
            m.numeroRollo == materialSeleccionado!.numeroRollo,
      );

      if (index != -1) {
        final materialActual = listaActual[index];
        final nuevoDisponible =
            materialActual.cantidadDisponible - descuentoInventario;

        final materialActualizado = materialActual.copyWith(
          cantidadDisponible: nuevoDisponible < 0 ? 0 : nuevoDisponible,
        );

        listaActual[index] = materialActualizado;
        await StorageService.guardarMateriales(listaActual);

        setState(() {
          materiales = listaActual;
          materialSeleccionado = materialActualizado;
        });

        if (nuevoDisponible < 0) {
          mensajeStock = ' Stock insuficiente: quedó en 0.';
        } else if (materialActualizado.stockBajo) {
          mensajeStock = ' Stock bajo.';
        }
      }
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Cotización guardada.$mensajeStock')),
    );
  }

  @override
  void dispose() {
    cantidadController.dispose();
    precioController.dispose();
    horasController.dispose();
    consumoController.dispose();
    precioKwhController.dispose();
    valorMaquinaController.dispose();
    vidaUtilController.dispose();
    repuestosController.dispose();
    margenController.dispose();
    tasaCambioController.dispose();
    monedaPersonalizadaController.dispose();
    tipoController.dispose();
    colorController.dispose();
    super.dispose();
  }

  Widget campoNumero({
    required TextEditingController controller,
    required String label,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  Widget tarjeta({
    required String titulo,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[800]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget filaResultado(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(titulo),
          Text(
            valor,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget bloqueTotal() {
    final codigoMoneda = codigoMonedaFinal();

    if (monedaSeleccionada == 'USD') {
      return Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white24),
          ),
          child: Text(
            'TOTAL: \$${precioFinalUsd.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          children: [
            Text(
              'TOTAL USD: \$${precioFinalUsd.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'TOTAL $codigoMoneda: ${costoTotal.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final simbolo = simboloMoneda('USD');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Cotizar',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          tarjeta(
            titulo: 'Material',
            children: [
              DropdownButtonFormField<MaterialRecord?>(
                initialValue: materialSeleccionado,
                decoration: const InputDecoration(labelText: 'Material guardado'),
                items: [
                  const DropdownMenuItem<MaterialRecord?>(
                    value: null,
                    child: Text('Ingresar manual'),
                  ),
                  ...materiales.map((material) {
                    return DropdownMenuItem<MaterialRecord?>(
                      value: material,
                      child: Text(
                        '${material.nombreCompleto} — ${material.cantidadDisponible.toStringAsFixed(2)} ${material.unidad}',
                      ),
                    );
                  }),
                ],
                onChanged: seleccionarMaterial,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tipoController,
                decoration: const InputDecoration(labelText: 'Tipo'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: colorController,
                decoration: const InputDecoration(labelText: 'Color'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: unidadSeleccionada,
                decoration: const InputDecoration(labelText: 'Unidad'),
                items: const [
                  DropdownMenuItem(value: 'kg', child: Text('Kg / gramos')),
                  DropdownMenuItem(value: 'litro', child: Text('Litro')),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    unidadSeleccionada = value;
                  });
                },
              ),
              const SizedBox(height: 12),
              campoNumero(
                controller: precioController,
                label: unidadSeleccionada == 'litro'
                    ? 'Precio por litro'
                    : 'Precio por kg',
              ),
            ],
          ),

          tarjeta(
            titulo: 'Datos de impresión',
            children: [
              campoNumero(
                controller: cantidadController,
                label: unidadSeleccionada == 'litro'
                    ? 'Cantidad usada (litros)'
                    : 'Peso de la pieza (gramos)',
              ),
              campoNumero(
                controller: horasController,
                label: 'Horas de impresión',
              ),
              campoNumero(
                controller: consumoController,
                label: 'Consumo real (kWh)',
              ),
              campoNumero(
                controller: precioKwhController,
                label: 'Precio del kWh',
              ),
            ],
          ),

          tarjeta(
            titulo: 'Costos comerciales',
            children: [
              campoNumero(
                controller: valorMaquinaController,
                label: 'Valor de la máquina (\$)',
              ),
              campoNumero(
                controller: vidaUtilController,
                label: 'Vida útil (horas)',
              ),
              campoNumero(
                controller: repuestosController,
                label: 'Valor de repuestos (\$)',
              ),
              campoNumero(
                controller: margenController,
                label: 'Margen (%)',
              ),
            ],
          ),

          tarjeta(
            titulo: 'Moneda',
            children: [
              DropdownButtonFormField<String>(
                initialValue: monedaSeleccionada,
                decoration: const InputDecoration(labelText: 'Moneda'),
                items: monedas.map((moneda) {
                  return DropdownMenuItem(
                    value: moneda,
                    child: Text(moneda),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    monedaSeleccionada = value;
                    if (value == 'USD') {
                      tasaCambioController.text = '1';
                    } else {
                      tasaCambioController.clear();
                    }
                  });
                },
              ),
              if (monedaSeleccionada == 'Otra moneda') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: monedaPersonalizadaController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Código de moneda (ej. BOB, GTQ, CRC)',
                  ),
                ),
              ],
              if (monedaSeleccionada != 'USD') ...[
                const SizedBox(height: 12),
                campoNumero(
                  controller: tasaCambioController,
                  label: 'Tasa de conversión: 1 USD = ?',
                ),
              ],
            ],
          ),

          ElevatedButton(
            onPressed: calcularCosto,
            child: const Text('Calcular'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: guardarCotizacion,
            child: const Text('Guardar en historial'),
          ),
          const SizedBox(height: 16),

          if (mensajeError.isNotEmpty)
            Text(
              mensajeError,
              style: const TextStyle(color: Colors.red),
            ),

          if (mensajeError.isEmpty && costoTotal > 0)
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: tarjeta(
                  titulo: 'Resultado',
                  children: [
                    filaResultado(
                      'Costo material',
                      '$simbolo${costoMaterial.toStringAsFixed(2)}',
                    ),
                    filaResultado(
                      'Costo electricidad',
                      '$simbolo${costoElectricidad.toStringAsFixed(2)}',
                    ),
                    filaResultado(
                      'Costo máquina',
                      '$simbolo${costoMaquina.toStringAsFixed(2)}',
                    ),
                    filaResultado(
                      'Subtotal',
                      '$simbolo${subtotal.toStringAsFixed(2)}',
                    ),
                    filaResultado(
                      'Ganancia',
                      '$simbolo${ganancia.toStringAsFixed(2)}',
                    ),
                    filaResultado(
                      'Precio final USD',
                      '\$${precioFinalUsd.toStringAsFixed(2)}',
                    ),
                    const SizedBox(height: 16),
                    bloqueTotal(),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class MaterialesPage extends StatefulWidget {
  const MaterialesPage({super.key});

  @override
  State<MaterialesPage> createState() => _MaterialesPageState();
}

class _MaterialesPageState extends State<MaterialesPage> {
  final TextEditingController tipoController = TextEditingController();
  final TextEditingController colorController = TextEditingController();
  final TextEditingController marcaController = TextEditingController();
  final TextEditingController precioController = TextEditingController();
  final TextEditingController cantidadInicialController =
      TextEditingController();

  List<MaterialRecord> materiales = [];

  final List<String> tiposBase = ['PLA', 'PETG', 'ABS', 'TPU', 'Resina'];

  final List<String> coloresBase = [
    'Negro',
    'Blanco',
    'Rojo',
    'Azul',
    'Verde',
    'Amarillo',
    'Gris',
    'Naranja',
    'Morado',
    'Transparente',
  ];

  String tipoSeleccionado = 'PLA';
  String colorSeleccionado = 'Negro';

  @override
  void initState() {
    super.initState();
    cargarMateriales();
    tipoController.text = tipoSeleccionado;
    colorController.text = colorSeleccionado;
  }

  Future<void> cargarMateriales() async {
    final loadedMateriales = await StorageService.cargarMateriales();
    setState(() {
      materiales = loadedMateriales;
    });
  }

  int calcularSiguienteNumeroRollo({
    required String tipo,
    required String color,
    required String marca,
  }) {
    final rollosIguales = materiales.where((m) {
      return m.tipo.toLowerCase() == tipo.toLowerCase() &&
          m.colorNombre.toLowerCase() == color.toLowerCase() &&
          m.marca.toLowerCase() == marca.toLowerCase();
    }).toList();

    if (rollosIguales.isEmpty) return 1;

    final numeros = rollosIguales.map((m) => m.numeroRollo).toList();
    numeros.sort();

    return numeros.last + 1;
  }

  Future<void> agregarMaterial() async {
    final tipo = tipoController.text.trim();
    final color = colorController.text.trim();
    final marcaTexto = marcaController.text.trim();
    final marca = marcaTexto.isEmpty ? 'Genérico' : marcaTexto;
    final precio = double.tryParse(precioController.text) ?? 0;
    final cantidadInicial =
        double.tryParse(cantidadInicialController.text) ?? 0;
    final unidad = unidadPorTipo(tipo);

    if (tipo.isEmpty || color.isEmpty || precio <= 0 || cantidadInicial <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Completa tipo, color, precio y cantidad inicial'),
        ),
      );
      return;
    }

    final numeroRollo = calcularSiguienteNumeroRollo(
      tipo: tipo,
      color: color,
      marca: marca,
    );

    final nuevoMaterial = MaterialRecord(
      tipo: tipo,
      colorNombre: color,
      marca: marca,
      numeroRollo: numeroRollo,
      precio: precio,
      unidad: unidad,
      cantidadInicial: cantidadInicial,
      cantidadDisponible: cantidadInicial,
    );

    setState(() {
      materiales.add(nuevoMaterial);
    });

    await StorageService.guardarMateriales(materiales);

    if (!mounted) return;

    marcaController.clear();
    precioController.clear();
    cantidadInicialController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Material agregado: ${nuevoMaterial.nombreCompleto}')),
    );
  }

  Future<void> eliminarMaterial(int index) async {
    setState(() {
      materiales.removeAt(index);
    });

    await StorageService.guardarMateriales(materiales);
  }

  Future<void> editarMaterial(int index) async {
    final material = materiales[index];

    final precioEditController =
        TextEditingController(text: material.precio.toStringAsFixed(2));
    final cantidadEditController = TextEditingController(
      text: material.cantidadDisponible.toStringAsFixed(2),
    );

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Editar ${material.nombreCompleto}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: precioEditController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Precio por ${material.unidad}',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: cantidadEditController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Cantidad disponible (${material.unidad})',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final nuevoPrecio =
                    double.tryParse(precioEditController.text) ?? 0;
                final nuevaCantidad =
                    double.tryParse(cantidadEditController.text) ?? -1;

                if (nuevoPrecio <= 0 || nuevaCantidad < 0) return;

                final materialEditado = material.copyWith(
                  precio: nuevoPrecio,
                  cantidadDisponible: nuevaCantidad,
                );

                setState(() {
                  materiales[index] = materialEditado;
                });

                await StorageService.guardarMateriales(materiales);

                if (!mounted) return;
                Navigator.pop(dialogContext);
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  Color colorVisual(String color) {
    switch (color.toLowerCase()) {
      case 'negro':
        return Colors.black;
      case 'blanco':
        return Colors.white;
      case 'rojo':
        return Colors.red;
      case 'azul':
        return Colors.blue;
      case 'verde':
        return Colors.green;
      case 'amarillo':
        return Colors.yellow;
      case 'gris':
        return Colors.grey;
      case 'naranja':
        return Colors.orange;
      case 'morado':
        return Colors.purple;
      case 'transparente':
        return Colors.white24;
      default:
        return Colors.grey;
    }
  }

  Widget selectorColorVisual(String color) {
    final esBlanco = color.toLowerCase() == 'blanco';
    final esTransparente = color.toLowerCase() == 'transparente';

    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: colorVisual(color),
        shape: BoxShape.circle,
        border: Border.all(
          color:
              esBlanco || esTransparente ? Colors.white70 : Colors.transparent,
          width: 1.5,
        ),
      ),
    );
  }

  Widget etiquetaStock(MaterialRecord material) {
    if (material.sinStock) {
      return const Text(
        'Sin stock',
        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
      );
    }

    if (material.stockBajo) {
      return const Text(
        'Stock bajo',
        style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
      );
    }

    return const Text(
      'Stock OK',
      style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
    );
  }

  Widget campoNumero({
    required TextEditingController controller,
    required String label,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  @override
  void dispose() {
    tipoController.dispose();
    colorController.dispose();
    marcaController.dispose();
    precioController.dispose();
    cantidadInicialController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unidadActual = unidadPorTipo(tipoSeleccionado);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Inventario',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: tipoSeleccionado,
            decoration: const InputDecoration(labelText: 'Tipo de material'),
            items: tiposBase.map((tipo) {
              return DropdownMenuItem(
                value: tipo,
                child: Text(tipo),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                tipoSeleccionado = value;
                tipoController.text = value;
              });
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: colorSeleccionado,
            decoration: const InputDecoration(labelText: 'Color'),
            items: coloresBase.map((color) {
              return DropdownMenuItem(
                value: color,
                child: Row(
                  children: [
                    selectorColorVisual(color),
                    const SizedBox(width: 10),
                    Text(color),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                colorSeleccionado = value;
                colorController.text = value;
              });
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: marcaController,
            decoration: const InputDecoration(
              labelText: 'Marca (si queda vacío será Genérico)',
            ),
          ),
          const SizedBox(height: 16),
          campoNumero(
            controller: precioController,
            label: 'Precio por $unidadActual',
          ),
          campoNumero(
            controller: cantidadInicialController,
            label: 'Cantidad inicial ($unidadActual)',
          ),
          ElevatedButton(
            onPressed: agregarMaterial,
            child: const Text('Agregar material'),
          ),
          const SizedBox(height: 24),
          const Text(
            'Inventario guardado',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (materiales.isEmpty)
            const Text('No hay materiales guardados aún'),
          if (materiales.isNotEmpty)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: materiales.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final material = materiales[index];

                return Card(
                  child: ListTile(
                    leading: selectorColorVisual(material.colorNombre),
                    title: Text(material.nombreCompleto),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Precio: \$${material.precio.toStringAsFixed(2)} / ${material.unidad}',
                        ),
                        Text(
                          'Inicial: ${material.cantidadInicial.toStringAsFixed(2)} ${material.unidad}',
                        ),
                        Text(
                          'Disponible: ${material.cantidadDisponible.toStringAsFixed(2)} ${material.unidad}',
                        ),
                        etiquetaStock(material),
                      ],
                    ),
                    trailing: Wrap(
                      spacing: 4,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => editarMaterial(index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => eliminarMaterial(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class HistorialPage extends StatefulWidget {
  const HistorialPage({super.key});

  @override
  State<HistorialPage> createState() => _HistorialPageState();
}

class _HistorialPageState extends State<HistorialPage> {
  List<CotizacionRecord> cotizaciones = [];

  @override
  void initState() {
    super.initState();
    cargarCotizaciones();
  }

  Future<void> cargarCotizaciones() async {
    final loadedCotizaciones = await StorageService.cargarCotizaciones();
    setState(() {
      cotizaciones = loadedCotizaciones;
    });
  }

  Future<void> eliminarCotizacion(int index) async {
    setState(() {
      cotizaciones.removeAt(index);
    });

    await StorageService.guardarCotizaciones(cotizaciones);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: cotizaciones.isEmpty
          ? const Center(
              child: Text('No hay cotizaciones guardadas'),
            )
          : ListView.builder(
              itemCount: cotizaciones.length,
              itemBuilder: (context, index) {
                final cotizacion = cotizaciones[index];

                return Card(
                  child: ListTile(
                    title: Text(cotizacion.material),
                    subtitle: Text(cotizacion.fecha),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${simboloMoneda(cotizacion.moneda)}${cotizacion.precio.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => eliminarCotizacion(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
