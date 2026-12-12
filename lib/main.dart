import 'package:flutter/material.dart';

// CuisineBook - Flutter
// Diseño moderno gris mate, sin naranja.
// --color-1 #FFFFFF | --color-2 #F2F2F2 | --color-3 #C4C4C4
// --color-4 #333333 | --color-5 #0F0F0F
const Color kColor1 = Color(0xFFFFFFFF);
const Color kColor2 = Color(0xFFF2F2F2);
const Color kColor3 = Color(0xFFC4C4C4);
const Color kColor4 = Color(0xFF333333);
const Color kColor5 = Color(0xFF0F0F0F);
const Color kGrafito = Color(0xFF454545);

void main() {
  runApp(const CuisineBookApp());
}

String formatoOracion(String texto) {
  final t = texto.trim();
  if (t.isEmpty) return t;
  // Preserva códigos SUB-G y NV en mayúsculas.
  if (t.startsWith('SUB-G') || t.startsWith('NV-')) return t;
  final bajo = t.toLowerCase();
  return bajo[0].toUpperCase() + bajo.substring(1);
}

String dinero(double v) => '\$${v.toStringAsFixed(2)}';

class Insumo {
  Insumo({
    required this.id,
    required this.nombre,
    required this.unidad,
    required this.precio,
    required this.proveedor,
    required this.stock,
    required this.stockMinimo,
    this.categoria = 'General',
  });

  final String id;
  String nombre;
  String unidad;
  double precio;
  String proveedor;
  double stock;
  double stockMinimo;
  String categoria;
}

class IngredienteReceta {
  IngredienteReceta({required this.insumoId, required this.cantidad});
  final String insumoId;
  double cantidad;
}

class Receta {
  Receta({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.ingredientes,
    this.preparacion = '',
    this.favorita = false,
  });

  final String id;
  String nombre;
  String categoria;
  List<IngredienteReceta> ingredientes;
  String preparacion;
  bool favorita;
}

class CompraItem {
  CompraItem({
    required this.nombre,
    required this.cantidad,
    required this.unidad,
    this.comprado = false,
  });

  String nombre;
  double cantidad;
  String unidad;
  bool comprado;
}

class Evento {
  Evento({
    required this.nombre,
    required this.fecha,
    required this.pax,
    required this.lugar,
  });

  String nombre;
  String fecha;
  int pax;
  String lugar;
}

class CuisineBookApp extends StatelessWidget {
  const CuisineBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CuisineBook',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: kColor2,
        colorScheme: const ColorScheme.light(
          primary: kColor5,
          onPrimary: kColor1,
          secondary: kGrafito,
          surface: kColor1,
          onSurface: kColor5,
          outline: kColor3,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: kColor1,
          foregroundColor: kColor5,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: kColor5,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        cardTheme: CardThemeData(
          color: kColor1,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: kColor3, width: 0.7),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: kGrafito,
            foregroundColor: kColor1,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: kColor5,
            side: const BorderSide(color: kColor3),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: kColor1,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: kColor3),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: kColor3),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: kGrafito, width: 1.4),
          ),
        ),
        chipTheme: ChipThemeData(
          shape: const StadiumBorder(side: BorderSide(color: kColor3)),
          backgroundColor: kColor1,
          selectedColor: kColor5,
          labelStyle: const TextStyle(color: kColor5),
          secondaryLabelStyle: const TextStyle(color: kColor1),
        ),
      ),
      home: const InicioPage(),
    );
  }
}

class InicioPage extends StatefulWidget {
  const InicioPage({super.key});

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  int seccion = 0;
  String buscarInsumo = '';
  String buscarReceta = '';
  bool soloCero = false;

  final List<Insumo> insumos = [
    Insumo(id: 'i1', nombre: 'Aceite de olivo', unidad: 'litro', precio: 145, proveedor: 'Grupo Paola', stock: 8, stockMinimo: 3, categoria: 'Aceites'),
    Insumo(id: 'i2', nombre: 'Huevos', unidad: 'pieza', precio: 3.5, proveedor: 'Grupo Paola', stock: 60, stockMinimo: 24, categoria: 'Proteínas'),
    Insumo(id: 'i3', nombre: 'Jitomate', unidad: 'kg', precio: 38, proveedor: 'Grupo Paola', stock: 12, stockMinimo: 5, categoria: 'Verduras'),
    Insumo(id: 'i4', nombre: 'Tortilla de maíz', unidad: 'kg', precio: 24, proveedor: 'Grupo Paola', stock: 4, stockMinimo: 5, categoria: 'Tortillas'),
    Insumo(id: 'i5', nombre: 'Queso mascarpone', unidad: 'kg', precio: 0, proveedor: '', stock: 0, stockMinimo: 1, categoria: 'Lácteos'),
    Insumo(id: 'i6', nombre: 'Café espresso', unidad: 'kg', precio: 0, proveedor: '', stock: 1, stockMinimo: 1, categoria: 'Despensa'),
  ];

  final List<Receta> recetas = [
    Receta(
      id: 'r1',
      nombre: 'Huevos rancheros',
      categoria: 'Desayunos',
      preparacion: 'Freír tortillas, montar huevos estrellados y bañar con salsa de jitomate.',
      ingredientes: [
        IngredienteReceta(insumoId: 'i2', cantidad: 2),
        IngredienteReceta(insumoId: 'i4', cantidad: 0.08),
        IngredienteReceta(insumoId: 'i3', cantidad: 0.15),
        IngredienteReceta(insumoId: 'i1', cantidad: 0.02),
      ],
    ),
    Receta(
      id: 'r2',
      nombre: 'Tiramisú',
      categoria: 'Postres',
      preparacion: 'Capas de soletas con café y crema de mascarpone. Refrigerar.',
      ingredientes: [
        IngredienteReceta(insumoId: 'i5', cantidad: 0.12),
        IngredienteReceta(insumoId: 'i6', cantidad: 0.03),
      ],
    ),
  ];

  final List<CompraItem> compras = [];
  final List<Evento> eventos = [
    Evento(nombre: 'Finger food', fecha: '2026-12-16', pax: 100, lugar: 'Por confirmar'),
    Evento(nombre: 'Cena de empresa', fecha: '2026-12-18', pax: 400, lugar: 'Por confirmar'),
  ];

  Insumo? insumoPorId(String id) {
    for (final i in insumos) {
      if (i.id == id) return i;
    }
    return null;
  }

  double costoReceta(Receta r) {
    double total = 0;
    for (final ing in r.ingredientes) {
      final ins = insumoPorId(ing.insumoId);
      if (ins != null) total += ing.cantidad * ins.precio;
    }
    return total;
  }

  void aviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titulos = ['Dashboard', 'Insumos', 'Recetas', 'Compras', 'Inventario', 'Eventos', 'Reportes'];
    final paginas = [
      paginaDashboard(),
      paginaInsumos(),
      paginaRecetas(),
      paginaCompras(),
      paginaInventario(),
      paginaEventos(),
      paginaReportes(),
    ];
    final ancho = MediaQuery.of(context).size.width;
    final esAncho = ancho >= 820;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CuisineBook'),
        actions: [
          IconButton(
            tooltip: 'Mis redes',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => aviso('Configura WhatsApp, Facebook e Instagram en Reportes > Configuración.'),
          ),
          if (seccion != 0)
            TextButton.icon(
              onPressed: () => setState(() => seccion = 0),
              icon: const Icon(Icons.arrow_back, color: kColor5),
              label: const Text('Atrás', style: TextStyle(color: kColor5)),
            ),
        ],
      ),
      body: Row(
        children: [
          if (esAncho)
            NavigationRail(
              backgroundColor: kColor1,
              selectedIndex: seccion,
              onDestinationSelected: (i) => setState(() => seccion = i),
              labelType: NavigationRailLabelType.all,
              indicatorColor: kColor3,
              destinations: const [
                NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), label: Text('Dashboard')),
                NavigationRailDestination(icon: Icon(Icons.inventory_2_outlined), label: Text('Insumos')),
                NavigationRailDestination(icon: Icon(Icons.menu_book_outlined), label: Text('Recetas')),
                NavigationRailDestination(icon: Icon(Icons.shopping_cart_outlined), label: Text('Compras')),
                NavigationRailDestination(icon: Icon(Icons.warehouse_outlined), label: Text('Inventario')),
                NavigationRailDestination(icon: Icon(Icons.event_outlined), label: Text('Eventos')),
                NavigationRailDestination(icon: Icon(Icons.bar_chart_outlined), label: Text('Reportes')),
              ],
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                  child: Text(
                    titulos[seccion],
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.7),
                  ),
                ),
                Expanded(child: paginas[seccion]),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: esAncho
          ? null
          : NavigationBar(
              backgroundColor: kColor1,
              indicatorColor: kColor3,
              selectedIndex: seccion,
              onDestinationSelected: (i) => setState(() => seccion = i),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Inicio'),
                NavigationDestination(icon: Icon(Icons.inventory_2_outlined), label: 'Insumos'),
                NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Recetas'),
                NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), label: 'Compras'),
                NavigationDestination(icon: Icon(Icons.warehouse_outlined), label: 'Stock'),
                NavigationDestination(icon: Icon(Icons.event_outlined), label: 'Eventos'),
                NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: 'Reportes'),
              ],
            ),
    );
  }

  Widget kpi(String titulo, String valor, String detalle) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: const TextStyle(color: kColor4, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(valor, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.8)),
            const SizedBox(height: 4),
            Text(detalle, style: const TextStyle(color: kColor4)),
          ],
        ),
      ),
    );
  }

  Widget barra(String etiqueta, double valor, double maximo, String texto) {
    final fraccion = maximo <= 0 ? 0.0 : (valor / maximo).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Expanded(child: Text(etiqueta)), Text(texto, style: const TextStyle(fontWeight: FontWeight.w700))],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: fraccion,
              minHeight: 10,
              backgroundColor: kColor2,
              valueColor: const AlwaysStoppedAnimation<Color>(kGrafito),
            ),
          ),
        ],
      ),
    );
  }

  Widget paginaDashboard() {
    final enCero = insumos.where((i) => i.precio == 0).length;
    final stockBajo = insumos.where((i) => i.stock <= i.stockMinimo).length;
    final ordenadas = [...recetas]..sort((a, b) => costoReceta(b).compareTo(costoReceta(a)));
    final maxCosto = ordenadas.isEmpty ? 0.0 : costoReceta(ordenadas.first);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            SizedBox(width: 230, child: kpi('Insumos', '${insumos.length}', '$enCero en \$0')),
            SizedBox(width: 230, child: kpi('Recetas', '${recetas.length}', 'Costo por 1 persona')),
            SizedBox(width: 230, child: kpi('Stock bajo', '$stockBajo', 'Revisar inventario')),
            SizedBox(width: 230, child: kpi('Compras', '${compras.length}', 'Artículos en lista')),
            SizedBox(width: 230, child: kpi('Eventos', '${eventos.length}', 'Próximos eventos')),
          ],
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Recetas más caras', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                for (final r in ordenadas)
                  barra(r.nombre, costoReceta(r), maxCosto, dinero(costoReceta(r))),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Alertas', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text('Insumos en \$0: $enCero. Stock bajo: $stockBajo.'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  children: [
                    FilledButton(onPressed: () => setState(() { seccion = 1; soloCero = true; }), child: const Text('Buscar precios · \$0')),
                    OutlinedButton(onPressed: () => setState(() => seccion = 4), child: const Text('Ver inventario')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget paginaInsumos() {
    final lista = insumos.where((i) {
      final coincide = i.nombre.toLowerCase().contains(buscarInsumo.toLowerCase());
      final cero = !soloCero || i.precio == 0;
      return coincide && cero;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar insumo'),
          onChanged: (v) => setState(() => buscarInsumo = v),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ChoiceChip(label: const Text('Todos'), selected: !soloCero, onSelected: (_) => setState(() => soloCero = false)),
            ChoiceChip(label: const Text('\$0'), selected: soloCero, onSelected: (_) => setState(() => soloCero = true)),
            FilledButton.icon(onPressed: () => formularioInsumo(null), icon: const Icon(Icons.add), label: const Text('Nuevo insumo')),
            OutlinedButton.icon(
              onPressed: () => aviso('Busca el precio en la web y captúralo con Editar. No se inventan precios.'),
              icon: const Icon(Icons.travel_explore),
              label: const Text('Buscar precios · \$0'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (lista.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(20), child: Text('No hay insumos con ese criterio.'))),
        for (final ins in lista)
          Card(
            child: ListTile(
              title: Text(ins.nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${ins.categoria} · ${ins.proveedor.isEmpty ? 'Proveedor pendiente' : ins.proveedor} · Stock ${ins.stock} ${ins.unidad}'),
              trailing: Wrap(
                spacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(label: Text('${dinero(ins.precio)}/${ins.unidad}')),
                  IconButton(tooltip: 'Editar', icon: const Icon(Icons.edit_outlined), onPressed: () => formularioInsumo(ins)),
                  IconButton(
                    tooltip: 'Buscar precio',
                    icon: const Icon(Icons.travel_explore_outlined),
                    onPressed: () => aviso('Buscar precio en la web: ${ins.nombre}. Captura el precio encontrado con Editar.'),
                  ),
                ],
              ),
              onTap: () => formularioInsumo(ins),
            ),
          ),
      ],
    );
  }

  Future<void> formularioInsumo(Insumo? ins) async {
    final nombre = TextEditingController(text: ins?.nombre ?? '');
    final unidad = TextEditingController(text: ins?.unidad ?? 'kg');
    final precio = TextEditingController(text: ins == null ? '0' : ins.precio.toString());
    final proveedor = TextEditingController(text: ins?.proveedor ?? '');
    final stock = TextEditingController(text: ins == null ? '0' : ins.stock.toString());
    final minimo = TextEditingController(text: ins == null ? '0' : ins.stockMinimo.toString());
    final categoria = TextEditingController(text: ins?.categoria ?? 'General');

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(ins == null ? 'Nuevo insumo' : 'Editar insumo'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nombre, decoration: const InputDecoration(labelText: 'Nombre')),
                const SizedBox(height: 10),
                TextField(controller: categoria, decoration: const InputDecoration(labelText: 'Categoría')),
                const SizedBox(height: 10),
                TextField(controller: unidad, decoration: const InputDecoration(labelText: 'Unidad')),
                const SizedBox(height: 10),
                TextField(controller: precio, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Precio')),
                const SizedBox(height: 10),
                TextField(controller: proveedor, decoration: const InputDecoration(labelText: 'Proveedor')),
                const SizedBox(height: 10),
                TextField(controller: stock, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Stock actual')),
                const SizedBox(height: 10),
                TextField(controller: minimo, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Stock mínimo')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () {
                if (nombre.text.trim().isEmpty) return;
                setState(() {
                  if (ins == null) {
                    insumos.add(Insumo(
                      id: 'i${DateTime.now().millisecondsSinceEpoch}',
                      nombre: formatoOracion(nombre.text),
                      unidad: unidad.text.trim().isEmpty ? 'pieza' : unidad.text.trim(),
                      precio: double.tryParse(precio.text) ?? 0,
                      proveedor: proveedor.text.trim(),
                      stock: double.tryParse(stock.text) ?? 0,
                      stockMinimo: double.tryParse(minimo.text) ?? 0,
                      categoria: formatoOracion(categoria.text),
                    ));
                  } else {
                    ins.nombre = formatoOracion(nombre.text);
                    ins.unidad = unidad.text.trim().isEmpty ? ins.unidad : unidad.text.trim();
                    ins.precio = double.tryParse(precio.text) ?? 0;
                    ins.proveedor = proveedor.text.trim();
                    ins.stock = double.tryParse(stock.text) ?? 0;
                    ins.stockMinimo = double.tryParse(minimo.text) ?? 0;
                    ins.categoria = formatoOracion(categoria.text);
                  }
                });
                Navigator.pop(context);
                aviso('Insumo guardado. Las recetas que lo usan ya se recostearon.');
              },
              child: const Text('Guardar cambios'),
            ),
          ],
        );
      },
    );
  }

  Widget paginaRecetas() {
    final lista = recetas.where((r) => r.nombre.toLowerCase().contains(buscarReceta.toLowerCase())).toList();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar receta'),
          onChanged: (v) => setState(() => buscarReceta = v),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          children: [
            FilledButton.icon(onPressed: buscarRecetaWeb, icon: const Icon(Icons.travel_explore), label: const Text('Buscar receta')),
            OutlinedButton.icon(onPressed: nuevaReceta, icon: const Icon(Icons.add), label: const Text('Nueva receta')),
          ],
        ),
        const SizedBox(height: 14),
        for (final r in lista)
          Card(
            child: ListTile(
              title: Text(r.nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${r.categoria} · 1 persona · Costo ${dinero(costoReceta(r))}'),
              trailing: IconButton(
                icon: Icon(r.favorita ? Icons.star : Icons.star_border),
                onPressed: () => setState(() => r.favorita = !r.favorita),
              ),
              onTap: () => abrirFicha(r),
            ),
          ),
      ],
    );
  }

  Future<void> nuevaReceta() async {
    final nombre = TextEditingController();
    final categoria = TextEditingController(text: 'General');
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nueva receta'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nombre, decoration: const InputDecoration(labelText: 'Nombre')),
            const SizedBox(height: 10),
            TextField(controller: categoria, decoration: const InputDecoration(labelText: 'Categoría')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              if (nombre.text.trim().isEmpty) return;
              setState(() {
                recetas.add(Receta(
                  id: 'r${DateTime.now().millisecondsSinceEpoch}',
                  nombre: formatoOracion(nombre.text),
                  categoria: formatoOracion(categoria.text),
                  ingredientes: [],
                ));
              });
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> buscarRecetaWeb() async {
    final texto = TextEditingController();
    final sugerencias = ['Tiramisú', 'Huevos rancheros', 'Bacalao a la vizcaína', 'Crema de jitomate rostizado'];
    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setLocal) {
            final q = texto.text.toLowerCase();
            final visibles = sugerencias.where((s) => s.toLowerCase().contains(q)).toList();
            return AlertDialog(
              title: const Text('Buscar receta'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: texto,
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Ejemplo: tiramisú'),
                      onChanged: (_) => setLocal(() {}),
                    ),
                    const SizedBox(height: 8),
                    const Text('Búsqueda local de ejemplo. En la versión conectada aquí se consulta la web; no se inventan precios ni gramajes.'),
                    const SizedBox(height: 8),
                    for (final s in visibles)
                      ListTile(
                        title: Text(s),
                        trailing: const Icon(Icons.add_circle_outline),
                        onTap: () {
                          setState(() {
                            if (!recetas.any((r) => r.nombre.toLowerCase() == s.toLowerCase())) {
                              recetas.add(Receta(
                                id: 'r${DateTime.now().millisecondsSinceEpoch}',
                                nombre: formatoOracion(s),
                                categoria: 'Web',
                                ingredientes: [],
                                preparacion: 'Ficha agregada desde búsqueda. Completar ingredientes y preparación.',
                              ));
                            }
                          });
                          Navigator.pop(context);
                          aviso('Receta agregada como ficha: $s');
                        },
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Atrás')),
              ],
            );
          },
        );
      },
    );
  }

  void abrirFicha(Receta r) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FichaPage(
          receta: r,
          insumos: insumos,
          costoBase: costoReceta(r),
          onUsarReceta: (personas) {
            setState(() {
              for (final ing in r.ingredientes) {
                final ins = insumoPorId(ing.insumoId);
                if (ins == null) continue;
                final cantidad = ing.cantidad * personas;
                final existente = compras.where((c) => c.nombre == ins.nombre && c.unidad == ins.unidad).toList();
                if (existente.isEmpty) {
                  compras.add(CompraItem(nombre: ins.nombre, cantidad: cantidad, unidad: ins.unidad));
                } else {
                  existente.first.cantidad += cantidad;
                  existente.first.comprado = false;
                }
              }
              seccion = 3;
            });
            Navigator.pop(context);
            aviso('Ingredientes agregados a Compras para $personas persona(s).');
          },
        ),
      ),
    );
  }

  Widget paginaCompras() {
    if (compras.isEmpty) {
      return const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('Lista vacía. Abre una receta y toca Usar receta.')));
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          spacing: 10,
          children: [
            OutlinedButton.icon(
              onPressed: () => setState(() => compras.removeWhere((c) => c.comprado)),
              icon: const Icon(Icons.cleaning_services_outlined),
              label: const Text('Quitar comprados'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final c in compras)
          Card(
            child: CheckboxListTile(
              value: c.comprado,
              title: Text(c.nombre, style: TextStyle(decoration: c.comprado ? TextDecoration.lineThrough : null)),
              subtitle: Text('${c.cantidad.toStringAsFixed(3)} ${c.unidad}'),
              onChanged: (v) => setState(() => c.comprado = v ?? false),
            ),
          ),
      ],
    );
  }

  Widget paginaInventario() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        for (final ins in insumos)
          Card(
            child: ListTile(
              title: Text(ins.nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('Stock ${ins.stock} ${ins.unidad} · Mínimo ${ins.stockMinimo} ${ins.unidad}'),
              trailing: Wrap(
                spacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (ins.stock <= ins.stockMinimo) const Chip(label: Text('Stock bajo')),
                  IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () => setState(() => ins.stock = (ins.stock - 1).clamp(0, 999999))),
                  IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => setState(() => ins.stock += 1)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget paginaEventos() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        FilledButton.icon(onPressed: nuevoEvento, icon: const Icon(Icons.add), label: const Text('Nuevo evento')),
        const SizedBox(height: 14),
        for (final e in eventos)
          Card(
            child: ListTile(
              leading: const Icon(Icons.event_outlined),
              title: Text(e.nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${e.fecha} · ${e.pax} pax · ${e.lugar}'),
            ),
          ),
      ],
    );
  }

  Future<void> nuevoEvento() async {
    final nombre = TextEditingController();
    final fecha = TextEditingController(text: '2026-12-20');
    final pax = TextEditingController(text: '20');
    final lugar = TextEditingController(text: 'Por confirmar');
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nuevo evento'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nombre, decoration: const InputDecoration(labelText: 'Nombre')),
              const SizedBox(height: 10),
              TextField(controller: fecha, decoration: const InputDecoration(labelText: 'Fecha AAAA-MM-DD')),
              const SizedBox(height: 10),
              TextField(controller: pax, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Pax')),
              const SizedBox(height: 10),
              TextField(controller: lugar, decoration: const InputDecoration(labelText: 'Lugar')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              if (nombre.text.trim().isEmpty) return;
              setState(() {
                eventos.add(Evento(
                  nombre: formatoOracion(nombre.text),
                  fecha: fecha.text.trim(),
                  pax: int.tryParse(pax.text) ?? 0,
                  lugar: lugar.text.trim(),
                ));
              });
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Widget paginaReportes() {
    final valorInventario = insumos.fold<double>(0, (s, i) => s + i.stock * i.precio);
    final enCero = insumos.where((i) => i.precio == 0).length;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Reporte de costo', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Text('Valor de inventario: ${dinero(valorInventario)}'),
                Text('Insumos en \$0: $enCero'),
                Text('Recetas: ${recetas.length}'),
                const SizedBox(height: 14),
                for (final r in recetas) barra(r.nombre, costoReceta(r), 50, dinero(costoReceta(r))),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Configuración', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                SizedBox(height: 10),
                TextField(decoration: InputDecoration(labelText: 'Nombre del negocio')),
                SizedBox(height: 10),
                TextField(decoration: InputDecoration(labelText: 'WhatsApp')),
                SizedBox(height: 10),
                TextField(decoration: InputDecoration(labelText: 'Facebook')),
                SizedBox(height: 10),
                TextField(decoration: InputDecoration(labelText: 'Instagram')),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class FichaPage extends StatefulWidget {
  const FichaPage({
    super.key,
    required this.receta,
    required this.insumos,
    required this.costoBase,
    required this.onUsarReceta,
  });

  final Receta receta;
  final List<Insumo> insumos;
  final double costoBase;
  final void Function(int personas) onUsarReceta;

  @override
  State<FichaPage> createState() => _FichaPageState();
}

class _FichaPageState extends State<FichaPage> {
  int personas = 1;

  Insumo? insumoPorId(String id) {
    for (final i in widget.insumos) {
      if (i.id == id) return i;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.receta;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Regresar',
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(r.nombre),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.categoria, style: const TextStyle(color: kColor4, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text(r.nombre, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.7)),
                  const SizedBox(height: 8),
                  Text('Costo 1 persona: ${dinero(widget.costoBase)}'),
                  Text('Costo $personas persona(s): ${dinero(widget.costoBase * personas)}'),
                  if (r.preparacion.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(r.preparacion),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Calculadora de escalado', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: personas > 1 ? () => setState(() => personas--) : null,
                        icon: const Icon(Icons.remove),
                      ),
                      const SizedBox(width: 14),
                      Text('$personas persona(s)', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 14),
                      IconButton.filledTonal(
                        onPressed: () => setState(() => personas++),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Ingredientes', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  if (r.ingredientes.isEmpty) const Text('Sin ingredientes capturados.'),
                  for (final ing in r.ingredientes)
                    Builder(
                      builder: (context) {
                        final ins = insumoPorId(ing.insumoId);
                        if (ins == null) return const SizedBox.shrink();
                        final cantidad = ing.cantidad * personas;
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(ins.nombre),
                          subtitle: Text('${cantidad.toStringAsFixed(3)} ${ins.unidad}'),
                          trailing: Text(dinero(cantidad * ins.precio)),
                        );
                      },
                    ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: () => widget.onUsarReceta(personas),
                        icon: const Icon(Icons.shopping_cart_outlined),
                        label: const Text('Usar receta'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Regresar'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
