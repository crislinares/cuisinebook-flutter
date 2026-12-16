import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

// CuisineBook Flutter — datos reales del espacio CuisineBook de Muse.
// Paleta gris mate moderna, sin naranja:
// --color-1 #FFFFFF, --color-2 #F2F2F2, --color-3 #C4C4C4,
// --color-4 #333333, --color-5 #0F0F0F.
const Color c1 = Color(0xFFFFFFFF);
const Color c2 = Color(0xFFF2F2F2);
const Color c3 = Color(0xFFC4C4C4);
const Color c4 = Color(0xFF333333);
const Color c5 = Color(0xFF0F0F0F);

void main() => runApp(const CuisineBookApp());

double asDouble(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v.replaceAll(',', '.')) ?? 0;
  return 0;
}

int asInt(Object? v) {
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? 0;
  return 0;
}

String asText(Object? v) => v == null ? '' : v.toString();

double? asNullableDouble(Object? v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  if (v is String && v.trim().isNotEmpty) {
    return double.tryParse(v.replaceAll(',', '.'));
  }
  return null;
}
String money(double v) => '\$${v.toStringAsFixed(2)}';

String qtyText(double v) {
  if (v == v.roundToDouble()) return v.toInt().toString();
  var s = v.toStringAsFixed(3);
  while (s.endsWith('0')) {
    s = s.substring(0, s.length - 1);
  }
  if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  return s;
}

class Nutrition {
  const Nutrition({
    this.hasNutrition = false,
    this.calories,
    this.protein,
    this.carbs,
    this.sugars,
    this.fiber,
    this.fat,
    this.saturatedFat,
    this.sodiumMg,
    this.cholesterolMg,
    this.servingQty,
    this.servingUnit = '',
    this.pieceG,
    this.vitamins = '',
    this.source = '',
  });
  final bool hasNutrition;
  final double? calories;
  final double? protein;
  final double? carbs;
  final double? sugars;
  final double? fiber;
  final double? fat;
  final double? saturatedFat;
  final double? sodiumMg;
  final double? cholesterolMg;
  final double? servingQty;
  final String servingUnit;
  final double? pieceG;
  final String vitamins;
  final String source;

  bool get hasData =>
      hasNutrition ||
      calories != null ||
      protein != null ||
      carbs != null ||
      sugars != null ||
      fiber != null ||
      fat != null ||
      saturatedFat != null ||
      sodiumMg != null ||
      cholesterolMg != null;

  String get summary {
    if (!hasData) return 'Nutrición pendiente';
    final parts = <String>[
      if (calories != null) '${qtyText(calories!)} kcal',
      if (protein != null) 'proteína ${qtyText(protein!)} g',
      if (carbs != null) 'carbohidratos ${qtyText(carbs!)} g',
      if (fat != null) 'grasa ${qtyText(fat!)} g',
    ];
    return parts.isEmpty ? 'Nutrición pendiente' : '${parts.join(' · ')} / 100 g';
  }

  factory Nutrition.fromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) return const Nutrition();
    return Nutrition(
      hasNutrition: raw['hasNutrition'] == true,
      calories: asNullableDouble(raw['nutrCalories']),
      protein: asNullableDouble(raw['nutrProtein']),
      carbs: asNullableDouble(raw['nutrCarbs']),
      sugars: asNullableDouble(raw['nutrSugars']),
      fiber: asNullableDouble(raw['nutrFiber']),
      fat: asNullableDouble(raw['nutrFat']),
      saturatedFat: asNullableDouble(raw['nutrSaturatedFat']),
      sodiumMg: asNullableDouble(raw['nutrSodiumMg']),
      cholesterolMg: asNullableDouble(raw['nutrCholesterolMg']),
      servingQty: asNullableDouble(raw['nutrServingQty']),
      servingUnit: asText(raw['nutrServingUnit']),
      pieceG: asNullableDouble(raw['nutrPieceG']),
      vitamins: asText(raw['nutrVitamins']),
      source: asText(raw['nutrSource']),
    );
  }
}

class Insumo {
  Insumo({
    required this.name,
    required this.unit,
    required this.price,
    required this.supplier,
    required this.category,
    required this.brand,
    required this.stock,
    required this.minStock,
    required this.origin,
    this.nutrition = const Nutrition(),
  });
  String name;
  String unit;
  double price;
  String supplier;
  String category;
  String brand;
  double stock;
  double minStock;
  String origin;
  Nutrition nutrition;
  bool get lowStock => minStock > 0 && stock <= minStock;
  factory Insumo.fromJson(Map<String, dynamic> j) => Insumo(
        name: asText(j['name']),
        unit: asText(j['unit']),
        price: asDouble(j['price']),
        supplier: asText(j['supplier']),
        category: asText(j['category']),
        brand: asText(j['brand']),
        stock: asDouble(j['stock']),
        minStock: asDouble(j['minStock']),
        origin: asText(j['origin']),
        nutrition: Nutrition.fromJson(j['nutrition']),
      );
}

class RecipeItem {
  const RecipeItem({required this.insumo, required this.qty, required this.unit});
  final String insumo;
  final double qty;
  final String unit;
}

class Recipe {
  Recipe({
    required this.name,
    required this.code,
    required this.collection,
    required this.items,
  });
  final String name;
  final String code;
  final String collection;
  final List<RecipeItem> items;
  bool favorite = false;
  double cost(Map<String, double> prices) {
    var total = 0.0;
    for (final item in items) {
      total += item.qty * (prices[item.insumo] ?? 0);
    }
    return total;
  }
}

class EventItem {
  const EventItem({
    required this.name,
    required this.client,
    required this.date,
    required this.pax,
    required this.status,
  });
  final String name;
  final String client;
  final String date;
  final int pax;
  final String status;
  factory EventItem.fromJson(Map<String, dynamic> j) => EventItem(
        name: asText(j['name']),
        client: asText(j['client']),
        date: asText(j['date']),
        pax: asInt(j['pax']),
        status: asText(j['status']),
      );
}

class ShoppingItem {
  ShoppingItem({required this.name, required this.qty, required this.unit});
  final String name;
  double qty;
  final String unit;
  bool done = false;
}

class AppData {
  const AppData({
    required this.insumos,
    required this.recipes,
    required this.events,
    required this.rowCount,
  });
  final List<Insumo> insumos;
  final List<Recipe> recipes;
  final List<EventItem> events;
  final int rowCount;
}

Future<AppData> loadAppData() async {
  final raw = await rootBundle.loadString('assets/data.json');
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('assets/data.json no es un objeto JSON válido');
  }
  final data = decoded['data'] is Map<String, dynamic>
      ? decoded['data'] as Map<String, dynamic>
      : decoded;
  final insumos = <Insumo>[];
  final rawInsumos = data['insumos'];
  if (rawInsumos is List) {
    for (final entry in rawInsumos) {
      if (entry is Map<String, dynamic>) insumos.add(Insumo.fromJson(entry));
    }
  }
  final grouped = <String, Recipe>{};
  var rowCount = 0;
  final rawRows = data['recipeRows'];
  if (rawRows is List) {
    for (final entry in rawRows) {
      if (entry is! Map<String, dynamic>) continue;
      rowCount++;
      final name = asText(entry['recipe']);
      final code = asText(entry['code']);
      final collection = asText(entry['collection']);
      final key = '$name\u0000$code\u0000$collection';
      final recipe = grouped.putIfAbsent(
        key,
        () => Recipe(name: name, code: code, collection: collection, items: <RecipeItem>[]),
      );
      recipe.items.add(RecipeItem(
        insumo: asText(entry['insumo']),
        qty: asDouble(entry['qty']),
        unit: asText(entry['unit']),
      ));
    }
  }
  final recipes = grouped.values.toList()
    ..sort((a, b) {
      final byCollection = a.collection.compareTo(b.collection);
      if (byCollection != 0) return byCollection;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
  final events = <EventItem>[];
  final rawEvents = data['events'];
  if (rawEvents is List) {
    for (final entry in rawEvents) {
      if (entry is Map<String, dynamic>) events.add(EventItem.fromJson(entry));
    }
  }
  events.sort((a, b) => a.date.compareTo(b.date));
  return AppData(insumos: insumos, recipes: recipes, events: events, rowCount: rowCount);
}

class CuisineBookApp extends StatelessWidget {
  const CuisineBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: c4,
      brightness: Brightness.light,
      primary: c5,
      onPrimary: c1,
      surface: c1,
      onSurface: c5,
    );
    return MaterialApp(
      title: 'CuisineBook',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: c2,
        appBarTheme: const AppBarTheme(
          backgroundColor: c2,
          foregroundColor: c5,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(color: c5, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.5),
        ),
        cardTheme: CardThemeData(
          color: c1,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: c3, width: 0.7),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: c1,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: c3)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: c3)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: c4, width: 1.4)),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: c1,
          selectedColor: c5,
          side: const BorderSide(color: c3),
          labelStyle: const TextStyle(color: c5),
          secondaryLabelStyle: const TextStyle(color: c1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: c5,
            foregroundColor: c1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: c5,
            side: const BorderSide(color: c3),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: c1,
          indicatorColor: c5,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              color: states.contains(WidgetState.selected) ? c5 : c4,
              fontSize: 11,
              fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(color: states.contains(WidgetState.selected) ? c1 : c4),
          ),
        ),
        navigationRailTheme: const NavigationRailThemeData(
          backgroundColor: c1,
          indicatorColor: c5,
          selectedIconTheme: IconThemeData(color: c1),
          unselectedIconTheme: IconThemeData(color: c4),
          selectedLabelTextStyle: TextStyle(color: c5, fontWeight: FontWeight.w700),
          unselectedLabelTextStyle: TextStyle(color: c4),
        ),
      ),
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
  AppData? _data;
  Object? _error;
  int _index = 0;
  final List<ShoppingItem> _shopping = <ShoppingItem>[];
  String _insumoQuery = '';
  String _insumoFilter = 'Todos';
  String _recipeQuery = '';
  String _recipeCollection = 'Todas';
  String _inventoryQuery = '';

  static const List<String> _titles = <String>[
    'Dashboard', 'Insumos', 'Recetas', 'Compras', 'Inventario', 'Eventos', 'Reportes',
  ];
  static const List<(String, IconData, IconData)> _destinations = <(String, IconData, IconData)>[
    ('Inicio', Icons.dashboard_outlined, Icons.dashboard),
    ('Insumos', Icons.inventory_2_outlined, Icons.inventory_2),
    ('Recetas', Icons.menu_book_outlined, Icons.menu_book),
    ('Compras', Icons.shopping_cart_outlined, Icons.shopping_cart),
    ('Inventario', Icons.warehouse_outlined, Icons.warehouse),
    ('Eventos', Icons.event_outlined, Icons.event),
    ('Reportes', Icons.bar_chart_outlined, Icons.bar_chart),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _data = null;
      _error = null;
    });
    try {
      final data = await loadAppData();
      if (!mounted) return;
      setState(() => _data = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    }
  }

  Map<String, double> get _prices {
    final map = <String, double>{};
    for (final insumo in _data?.insumos ?? const <Insumo>[]) {
      final current = map[insumo.name];
      if (current == null || (current == 0 && insumo.price > 0)) {
        map[insumo.name] = insumo.price;
      }
    }
    return map;
  }

  void _addToShopping(Recipe recipe, double persons) {
    setState(() {
      for (final item in recipe.items) {
        final qty = item.qty * persons;
        final existing = _shopping.where((s) => s.name == item.insumo && s.unit == item.unit && !s.done);
        if (existing.isEmpty) {
          _shopping.add(ShoppingItem(name: item.insumo, qty: qty, unit: item.unit));
        } else {
          existing.first.qty += qty;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.error_outline, size: 48, color: c4),
                const SizedBox(height: 16),
                const Text('No se pudieron cargar los datos',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text('Revisa que assets/data.json exista y esté declarado en pubspec.yaml.\n\n$_error',
                    textAlign: TextAlign.center, style: const TextStyle(color: c4)),
                const SizedBox(height: 20),
                FilledButton(onPressed: _load, child: const Text('Reintentar')),
              ],
            ),
          ),
        ),
      );
    }
    if (data == null) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              CircularProgressIndicator(color: c5),
              SizedBox(height: 16),
              Text('Cargando CuisineBook…', style: TextStyle(color: c4)),
              SizedBox(height: 4),
              Text('648 recetas · 1,936 insumos', style: TextStyle(color: c4, fontSize: 12)),
            ],
          ),
        ),
      );
    }
    final pages = <Widget>[
      _dashboard(data), _insumos(data), _recipes(data), _shoppingPage(data),
      _inventory(data), _events(data), _reports(data),
    ];
    final wide = MediaQuery.sizeOf(context).width >= 760;
    return Scaffold(
      appBar: AppBar(
        title: Text('CuisineBook · ${_titles[_index]}'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Compras',
            onPressed: () => setState(() => _index = 3),
            icon: Badge(
              isLabelVisible: _shopping.where((s) => !s.done).isNotEmpty,
              label: Text('${_shopping.where((s) => !s.done).length}'),
              backgroundColor: c5,
              textColor: c1,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
        ],
      ),
      body: wide
          ? Row(children: <Widget>[
              NavigationRail(
                selectedIndex: _index,
                labelType: NavigationRailLabelType.all,
                onDestinationSelected: (i) => setState(() => _index = i),
                destinations: _destinations
                    .map((d) => NavigationRailDestination(icon: Icon(d.$2), selectedIcon: Icon(d.$3), label: Text(d.$1)))
                    .toList(),
              ),
              const VerticalDivider(width: 1, color: c3),
              Expanded(child: pages[_index]),
            ])
          : pages[_index],
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: _destinations
                  .map((d) => NavigationDestination(icon: Icon(d.$2), selectedIcon: Icon(d.$3), label: d.$1))
                  .toList(),
            ),
    );
  }

  Widget _searchField({required String hint, required ValueChanged<String> onChanged}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        onChanged: onChanged,
        decoration: InputDecoration(hintText: hint, prefixIcon: const Icon(Icons.search, color: c4), isDense: true),
      ),
    );
  }

  Widget _kpi(String label, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, color: c4, size: 22),
            const SizedBox(height: 10),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: c4, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _dashboard(AppData data) {
    final prices = _prices;
    final zero = data.insumos.where((i) => i.price == 0).length;
    final low = data.insumos.where((i) => i.lowStock).length;
    final sorted = List<Recipe>.of(data.recipes)..sort((a, b) => b.cost(prices).compareTo(a.cost(prices)));
    final top = sorted.take(5).toList();
    final maxCost = top.isEmpty ? 1.0 : top.first.cost(prices);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: <Widget>[
        const Text('Datos reales de tu espacio CuisineBook',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text('${data.recipes.length} recetas · ${data.rowCount} renglones de escandallo · ${data.events.length} eventos',
            style: const TextStyle(color: c4)),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: MediaQuery.sizeOf(context).width >= 760 ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.25,
          children: <Widget>[
            _kpi('Recetas', '${data.recipes.length}', Icons.menu_book_outlined),
            _kpi('Insumos', '${data.insumos.length}', Icons.inventory_2_outlined),
            _kpi(r'Insumos $0', '$zero', Icons.attach_money),
            _kpi('Eventos', '${data.events.length}', Icons.event_outlined),
            _kpi('Stock bajo', '$low', Icons.warning_amber_outlined),
            _kpi('En compras', '${_shopping.where((s) => !s.done).length}', Icons.shopping_cart_outlined),
          ],
        ),
        const SizedBox(height: 20),
        const Text('Recetas más caras', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: top.map((recipe) {
                final cost = recipe.cost(prices);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(children: <Widget>[
                        Expanded(child: Text(recipe.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                        Text(money(cost), style: const TextStyle(fontWeight: FontWeight.w700)),
                      ]),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: maxCost == 0 ? 0 : cost / maxCost,
                          minHeight: 7,
                          backgroundColor: c2,
                          color: c5,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Costo calculado cruzando el precio del insumo por nombre exacto. '
          'Sin precio o sin coincidencia exacta queda en \$0, sin inventar valores.',
          style: TextStyle(color: c4, fontSize: 12),
        ),
      ],
    );
  }

  Future<void> _editInsumo(Insumo insumo) async {
    final name = TextEditingController(text: insumo.name);
    final unit = TextEditingController(text: insumo.unit);
    final price = TextEditingController(text: qtyText(insumo.price));
    final supplier = TextEditingController(text: insumo.supplier);
    final category = TextEditingController(text: insumo.category);
    final stock = TextEditingController(text: qtyText(insumo.stock));
    final minStock = TextEditingController(text: qtyText(insumo.minStock));
    String nutrText(double? v) => v == null ? '' : qtyText(v);
    final nutrCalories = TextEditingController(text: nutrText(insumo.nutrition.calories));
    final nutrProtein = TextEditingController(text: nutrText(insumo.nutrition.protein));
    final nutrCarbs = TextEditingController(text: nutrText(insumo.nutrition.carbs));
    final nutrSugars = TextEditingController(text: nutrText(insumo.nutrition.sugars));
    final nutrFiber = TextEditingController(text: nutrText(insumo.nutrition.fiber));
    final nutrFat = TextEditingController(text: nutrText(insumo.nutrition.fat));
    final nutrSaturatedFat = TextEditingController(text: nutrText(insumo.nutrition.saturatedFat));
    final nutrSodium = TextEditingController(text: nutrText(insumo.nutrition.sodiumMg));

    Widget field(String label, TextEditingController controller, {TextInputType? keyboard}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: controller,
          keyboardType: keyboard,
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      );
    }

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: c1,
        title: const Text('Editar insumo'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                field('Nombre', name),
                field('Unidad', unit),
                field('Precio', price, keyboard: const TextInputType.numberWithOptions(decimal: true)),
                field('Proveedor', supplier),
                field('Categoría', category),
                field('Stock', stock, keyboard: const TextInputType.numberWithOptions(decimal: true)),
                field('Stock mínimo', minStock, keyboard: const TextInputType.numberWithOptions(decimal: true)),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(top: 8, bottom: 4),
                    child: Text('Información nutricional por 100 g/ml',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
                if (!insumo.nutrition.hasData)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text('Nutrición pendiente', style: TextStyle(color: c4)),
                    ),
                  ),
                field('Calorías (kcal)', nutrCalories, keyboard: const TextInputType.numberWithOptions(decimal: true)),
                field('Proteína (g)', nutrProtein, keyboard: const TextInputType.numberWithOptions(decimal: true)),
                field('Carbohidratos (g)', nutrCarbs, keyboard: const TextInputType.numberWithOptions(decimal: true)),
                field('Azúcares (g)', nutrSugars, keyboard: const TextInputType.numberWithOptions(decimal: true)),
                field('Fibra (g)', nutrFiber, keyboard: const TextInputType.numberWithOptions(decimal: true)),
                field('Grasa total (g)', nutrFat, keyboard: const TextInputType.numberWithOptions(decimal: true)),
                field('Grasa saturada (g)', nutrSaturatedFat, keyboard: const TextInputType.numberWithOptions(decimal: true)),
                field('Sodio (mg)', nutrSodium, keyboard: const TextInputType.numberWithOptions(decimal: true)),
                if (insumo.nutrition.source.isNotEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Fuente: ${insumo.nutrition.source}',
                        style: const TextStyle(color: c4, fontSize: 12)),
                  ),
              ],
            ),
          ),
        ),
        actions: <Widget>[
          OutlinedButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Guardar cambios')),
        ],
      ),
    );

    if (saved == true && mounted) {
      setState(() {
        insumo.name = name.text.trim().isEmpty ? insumo.name : name.text.trim();
        insumo.unit = unit.text.trim();
        insumo.price = asDouble(price.text);
        insumo.supplier = supplier.text.trim();
        insumo.category = category.text.trim();
        insumo.stock = asDouble(stock.text);
        insumo.minStock = asDouble(minStock.text);
        final calories = asNullableDouble(nutrCalories.text);
        final protein = asNullableDouble(nutrProtein.text);
        final carbs = asNullableDouble(nutrCarbs.text);
        final sugars = asNullableDouble(nutrSugars.text);
        final fiber = asNullableDouble(nutrFiber.text);
        final fat = asNullableDouble(nutrFat.text);
        final saturatedFat = asNullableDouble(nutrSaturatedFat.text);
        final sodiumMg = asNullableDouble(nutrSodium.text);
        insumo.nutrition = Nutrition(
          hasNutrition: calories != null || protein != null || carbs != null ||
              sugars != null || fiber != null || fat != null ||
              saturatedFat != null || sodiumMg != null,
          calories: calories,
          protein: protein,
          carbs: carbs,
          sugars: sugars,
          fiber: fiber,
          fat: fat,
          saturatedFat: saturatedFat,
          sodiumMg: sodiumMg,
          cholesterolMg: insumo.nutrition.cholesterolMg,
          servingQty: insumo.nutrition.servingQty,
          servingUnit: insumo.nutrition.servingUnit,
          pieceG: insumo.nutrition.pieceG,
          vitamins: insumo.nutrition.vitamins,
          source: insumo.nutrition.source,
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Insumo actualizado. Recetas recosteadas.'), backgroundColor: c5),
      );
    }
    name.dispose();
    unit.dispose();
    price.dispose();
    supplier.dispose();
    category.dispose();
    stock.dispose();
    minStock.dispose();
    nutrCalories.dispose();
    nutrProtein.dispose();
    nutrCarbs.dispose();
    nutrSugars.dispose();
    nutrFiber.dispose();
    nutrFat.dispose();
    nutrSaturatedFat.dispose();
    nutrSodium.dispose();
  }

  Widget _insumos(AppData data) {
    final q = _insumoQuery.trim().toLowerCase();
    final filtered = data.insumos.where((i) {
      final matchesQuery = q.isEmpty ||
          i.name.toLowerCase().contains(q) ||
          i.supplier.toLowerCase().contains(q) ||
          i.category.toLowerCase().contains(q);
      if (!matchesQuery) return false;
      switch (_insumoFilter) {
        case r'$0':
          return i.price == 0;
        case 'Con precio':
          return i.price > 0;
        case 'Stock bajo':
          return i.lowStock;
        case 'Con nutrición':
          return i.nutrition.hasData;
        case 'Sin nutrición':
          return !i.nutrition.hasData;
        default:
          return true;
      }
    }).toList();
    return Column(
      children: <Widget>[
        _searchField(hint: 'Buscar insumo, proveedor o categoría',
            onChanged: (v) => setState(() => _insumoQuery = v)),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: <String>['Todos', r'$0', 'Con precio', 'Stock bajo', 'Con nutrición', 'Sin nutrición']
                .map((filter) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(filter),
                        selected: _insumoFilter == filter,
                        showCheckmark: true,
                        checkmarkColor: c1,
                        onSelected: (_) => setState(() => _insumoFilter = filter),
                      ),
                    ))
                .toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('${filtered.length} de ${data.insumos.length} insumos',
                style: const TextStyle(color: c4, fontSize: 12)),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('Sin resultados'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final insumo = filtered[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(insumo.name),
                        subtitle: Text(
                          <String>[
                            if (insumo.unit.isNotEmpty) insumo.unit,
                            if (insumo.supplier.isNotEmpty) insumo.supplier,
                            if (insumo.category.isNotEmpty) insumo.category,
                            'Stock ${qtyText(insumo.stock)}',
                            insumo.nutrition.summary,
                          ].join(' · '),
                          style: const TextStyle(color: c4),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(insumo.price == 0 ? r'$0' : '${money(insumo.price)}/${insumo.unit}',
                                style: const TextStyle(fontWeight: FontWeight.w700)),
                            IconButton(
                              tooltip: 'Editar',
                              onPressed: () => _editInsumo(insumo),
                              icon: const Icon(Icons.edit_outlined, color: c4),
                            ),
                          ],
                        ),
                        onTap: () => _editInsumo(insumo),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _recipes(AppData data) {
    final collections = <String>{
      'Todas',
      ...data.recipes.map((r) => r.collection).where((c) => c.isNotEmpty),
    }.toList();
    final q = _recipeQuery.trim().toLowerCase();
    final prices = _prices;
    final filtered = data.recipes.where((r) {
      final matchesCollection = _recipeCollection == 'Todas' || r.collection == _recipeCollection;
      final matchesQuery = q.isEmpty ||
          r.name.toLowerCase().contains(q) ||
          r.code.toLowerCase().contains(q) ||
          r.collection.toLowerCase().contains(q);
      return matchesCollection && matchesQuery;
    }).toList();
    return Column(
      children: <Widget>[
        _searchField(hint: 'Buscar receta o código', onChanged: (v) => setState(() => _recipeQuery = v)),
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: collections.length,
            itemBuilder: (context, i) {
              final collection = collections[i];
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(collection),
                  selected: _recipeCollection == collection,
                  showCheckmark: true,
                  checkmarkColor: c1,
                  onSelected: (_) => setState(() => _recipeCollection = collection),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('${filtered.length} de ${data.recipes.length} recetas',
                style: const TextStyle(color: c4, fontSize: 12)),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('Sin resultados'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final recipe = filtered[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: IconButton(
                          tooltip: 'Favorita',
                          onPressed: () => setState(() => recipe.favorite = !recipe.favorite),
                          icon: Icon(recipe.favorite ? Icons.star : Icons.star_border, color: c4),
                        ),
                        title: Text(recipe.name),
                        subtitle: Text(
                          <String>[
                            if (recipe.collection.isNotEmpty) recipe.collection,
                            if (recipe.code.isNotEmpty) 'Código ${recipe.code}',
                            '${recipe.items.length} ingredientes',
                          ].join(' · '),
                          style: const TextStyle(color: c4),
                        ),
                        trailing: Text(money(recipe.cost(prices)),
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        onTap: () {
                          Navigator.push<void>(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => RecipeDetailPage(
                                recipe: recipe,
                                prices: _prices,
                                onUse: (persons) {
                                  _addToShopping(recipe, persons);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Ingredientes de ${recipe.name} agregados a Compras'),
                                      backgroundColor: c5,
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _shoppingPage(AppData data) {
    final prices = _prices;
    final pending = _shopping.where((s) => !s.done).toList();
    final total = pending.fold<double>(0, (sum, item) => sum + item.qty * (prices[item.name] ?? 0));
    if (_shopping.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Tu lista está vacía.\nAbre una receta y toca “Usar receta” para agregar sus ingredientes escalados.',
            textAlign: TextAlign.center,
            style: TextStyle(color: c4),
          ),
        ),
      );
    }
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text('${pending.length} pendientes · ${money(total)} estimado',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              OutlinedButton(
                onPressed: () => setState(() => _shopping.removeWhere((s) => s.done)),
                child: const Text('Quitar comprados'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            itemCount: _shopping.length,
            itemBuilder: (context, i) {
              final item = _shopping[i];
              final price = prices[item.name] ?? 0;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: CheckboxListTile(
                  value: item.done,
                  activeColor: c5,
                  checkColor: c1,
                  onChanged: (v) => setState(() => item.done = v ?? false),
                  title: Text(item.name,
                      style: TextStyle(decoration: item.done ? TextDecoration.lineThrough : null)),
                  subtitle: Text('${qtyText(item.qty)} ${item.unit} · ${money(item.qty * price)}',
                      style: const TextStyle(color: c4)),
                  secondary: IconButton(
                    tooltip: 'Quitar',
                    onPressed: () => setState(() => _shopping.removeAt(i)),
                    icon: const Icon(Icons.delete_outline, color: c4),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _inventory(AppData data) {
    final q = _inventoryQuery.trim().toLowerCase();
    final filtered = data.insumos.where((i) => q.isEmpty || i.name.toLowerCase().contains(q)).toList();
    return Column(
      children: <Widget>[
        _searchField(hint: 'Buscar en inventario', onChanged: (v) => setState(() => _inventoryQuery = v)),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            itemCount: filtered.length,
            itemBuilder: (context, i) {
              final insumo = filtered[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(insumo.name),
                  subtitle: Text(
                    'Stock ${qtyText(insumo.stock)} ${insumo.unit}'
                    '${insumo.minStock > 0 ? ' · Mínimo ${qtyText(insumo.minStock)}' : ''}'
                    '${insumo.lowStock ? ' · Stock bajo' : ''}',
                    style: const TextStyle(color: c4),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      IconButton(
                        tooltip: 'Restar',
                        onPressed: () => setState(() {
                          insumo.stock = (insumo.stock - 1).clamp(0, double.infinity).toDouble();
                        }),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      IconButton(
                        tooltip: 'Sumar',
                        onPressed: () => setState(() => insumo.stock += 1),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _events(AppData data) {
    if (data.events.isEmpty) return const Center(child: Text('Sin eventos'));
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: data.events.length,
      itemBuilder: (context, i) {
        final event = data.events[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: c2,
              foregroundColor: c5,
              child: Icon(Icons.event_outlined),
            ),
            title: Text(event.name),
            subtitle: Text(
              <String>[
                if (event.date.isNotEmpty) event.date,
                if (event.client.isNotEmpty) event.client,
                if (event.status.isNotEmpty) event.status,
              ].join(' · '),
              style: const TextStyle(color: c4),
            ),
            trailing: Chip(label: Text('${event.pax} pax')),
          ),
        );
      },
    );
  }

  Widget _reports(AppData data) {
    final prices = _prices;
    final zero = data.insumos.where((i) => i.price == 0).length;
    final inventoryValue = data.insumos.fold<double>(0, (sum, i) => sum + i.price * i.stock);
    final byCollection = <String, int>{};
    for (final recipe in data.recipes) {
      byCollection[recipe.collection] = (byCollection[recipe.collection] ?? 0) + 1;
    }
    final collections = byCollection.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('Resumen', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _reportRow('Recetas', '${data.recipes.length}'),
                _reportRow('Renglones de escandallo', '${data.rowCount}'),
                _reportRow('Insumos', '${data.insumos.length}'),
                _reportRow(r'Insumos $0', '$zero'),
                _reportRow('Eventos', '${data.events.length}'),
                _reportRow('Valor de inventario', money(inventoryValue)),
                _reportRow('Recetas con costo mayor a \$0',
                    '${data.recipes.where((r) => r.cost(prices) > 0).length}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('Recetas por colección',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                ...collections.map(
                  (entry) => _reportRow(entry.key.isEmpty ? 'Sin colección' : entry.key, '${entry.value}'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Datos reales exportados del espacio CuisineBook de Muse el 2026-12-12. '
          'En esta versión las ediciones viven en memoria y se reinician al cerrar la app.',
          style: TextStyle(color: c4, fontSize: 12),
        ),
      ],
    );
  }

  Widget _reportRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: const TextStyle(color: c4))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class RecipeDetailPage extends StatefulWidget {
  const RecipeDetailPage({
    super.key,
    required this.recipe,
    required this.prices,
    required this.onUse,
  });
  final Recipe recipe;
  final Map<String, double> prices;
  final ValueChanged<double> onUse;
  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  double _persons = 1;

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final baseCost = recipe.cost(widget.prices);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Atrás',
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Ficha de receta'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          Text(recipe.name,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.6)),
          const SizedBox(height: 6),
          Text(
            <String>[
              if (recipe.collection.isNotEmpty) recipe.collection,
              if (recipe.code.isNotEmpty) 'Código ${recipe.code}',
              '${recipe.items.length} ingredientes',
            ].join(' · '),
            style: const TextStyle(color: c4),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text('Calculadora de escalado',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      IconButton.filledTonal(
                        tooltip: 'Menos personas',
                        onPressed: _persons <= 1 ? null : () => setState(() => _persons -= 1),
                        icon: const Icon(Icons.remove),
                      ),
                      Expanded(
                        child: Text(
                          '${qtyText(_persons)} ${_persons == 1 ? 'persona' : 'personas'}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Más personas',
                        onPressed: () => setState(() => _persons += 1),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Costo base ${money(baseCost)} · Costo escalado ${money(baseCost * _persons)}',
                      style: const TextStyle(color: c4)),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => widget.onUse(_persons),
                      icon: const Icon(Icons.shopping_cart_outlined),
                      label: const Text('Usar receta'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Escandallo', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ...recipe.items.map((item) {
            final price = widget.prices[item.insumo] ?? 0;
            final scaledQty = item.qty * _persons;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(item.insumo),
                subtitle: Text(
                  '${qtyText(scaledQty)} ${item.unit}'
                  '${price == 0 ? r' · $0' : ' · ${money(price)}/${item.unit}'}',
                  style: const TextStyle(color: c4),
                ),
                trailing: Text(money(scaledQty * price),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            );
          }),
        ],
      ),
    );
  }
}
