import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData, rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// CuisineBook Flutter — PARIDAD con la app CuisineBook de Muse (slug nova).
// Datos reales en assets/data.json: 651 recetas, 1,942 insumos,
// 3,821 renglones de escandallo, 7 eventos. Colecciones separadas.
// Paleta gris mate: #FFFFFF / #F2F2F2 / #C4C4C4 / #333333 / #0F0F0F.
// $0 sin etiqueta. Pendientes sin inventar. Editar insumo recalcula.
// Persistencia local con shared_preferences: ediciones, favoritas, stock,
// compras y operación se guardan en el dispositivo y no se reinician.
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

double? asNullableDouble(Object? v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  if (v is String && v.trim().isNotEmpty) {
    return double.tryParse(v.replaceAll(',', '.'));
  }
  return null;
}

String asText(Object? v) => v == null ? '' : v.toString();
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

String norm(String s) => s.trim().toLowerCase();

Future<void> openWeb(BuildContext context, String query) async {
  final uri = Uri.parse(
      'https://www.google.com/search?q=${Uri.encodeQueryComponent(query)}');
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    await Clipboard.setData(ClipboardData(text: query));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Búsqueda copiada para pegarla en el navegador')),
    );
  }
}

Future<void> openLink(BuildContext context, String url, String label) async {
  if (url.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content:
              Text('Configura tu enlace de $label en Configuración > Negocio')),
    );
    return;
  }
  final uri = Uri.tryParse(url.trim());
  if (uri == null ||
      !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el enlace')),
      );
    }
  }
}

class Nutrition {
  Nutrition({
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
  double? calories;
  double? protein;
  double? carbs;
  double? sugars;
  double? fiber;
  double? fat;
  double? saturatedFat;
  double? sodiumMg;
  double? cholesterolMg;
  double? servingQty;
  String servingUnit;
  double? pieceG;
  String vitamins;
  String source;

  bool get hasData =>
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
    return parts.isEmpty
        ? 'Nutrición pendiente'
        : '${parts.join(' · ')} / 100 g';
  }

  factory Nutrition.fromJson(Object? raw) {
    if (raw is! Map) return Nutrition();
    return Nutrition(
      calories: asNullableDouble(raw['nutrCalories'] ?? raw['calories']),
      protein: asNullableDouble(raw['nutrProtein'] ?? raw['protein']),
      carbs: asNullableDouble(raw['nutrCarbs'] ?? raw['carbs']),
      sugars: asNullableDouble(raw['nutrSugars'] ?? raw['sugars']),
      fiber: asNullableDouble(raw['nutrFiber'] ?? raw['fiber']),
      fat: asNullableDouble(raw['nutrFat'] ?? raw['fat']),
      saturatedFat:
          asNullableDouble(raw['nutrSaturatedFat'] ?? raw['saturatedFat']),
      sodiumMg: asNullableDouble(raw['nutrSodiumMg'] ?? raw['sodiumMg']),
      cholesterolMg:
          asNullableDouble(raw['nutrCholesterolMg'] ?? raw['cholesterolMg']),
      servingQty: asNullableDouble(raw['nutrServingQty'] ?? raw['servingQty']),
      servingUnit: asText(raw['nutrServingUnit'] ?? raw['servingUnit']),
      pieceG: asNullableDouble(raw['nutrPieceG'] ?? raw['pieceG']),
      vitamins: asText(raw['nutrVitamins'] ?? raw['vitamins']),
      source: asText(raw['nutrSource'] ?? raw['source']),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'sugars': sugars,
        'fiber': fiber,
        'fat': fat,
        'saturatedFat': saturatedFat,
        'sodiumMg': sodiumMg,
        'cholesterolMg': cholesterolMg,
        'servingQty': servingQty,
        'servingUnit': servingUnit,
        'pieceG': pieceG,
        'vitamins': vitamins,
        'source': source,
      };
}

class Insumo {
  Insumo({
    required this.name,
    this.brand = '',
    this.category = '',
    this.unit = '',
    this.price = 0,
    this.supplier = '',
    this.stock = 0,
    this.minStock = 0,
    this.origin = '',
    Nutrition? nutrition,
  }) : nutrition = nutrition ?? Nutrition();
  String name;
  String brand;
  String category;
  String unit;
  double price;
  String supplier;
  double stock;
  double minStock;
  String origin;
  Nutrition nutrition;

  factory Insumo.fromJson(Map<String, dynamic> j) => Insumo(
        name: asText(j['name']),
        brand: asText(j['brand']),
        category: asText(j['category']),
        unit: asText(j['unit']),
        price: asDouble(j['price']),
        supplier: asText(j['supplier']),
        stock: asDouble(j['stock']),
        minStock: asDouble(j['minStock']),
        origin: asText(j['origin']),
        nutrition: Nutrition.fromJson(j['nutrition']),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'brand': brand,
        'category': category,
        'unit': unit,
        'price': price,
        'supplier': supplier,
        'stock': stock,
        'minStock': minStock,
        'origin': origin,
        'nutrition': nutrition.toJson(),
      };
}

class RecipeRow {
  RecipeRow({required this.insumo, required this.qty, required this.unit});
  final String insumo;
  final double qty;
  final String unit;
}

class Recipe {
  Recipe({
    required this.name,
    required this.code,
    required this.collection,
    required this.rows,
  });
  final String name;
  final String code;
  final String collection;
  final List<RecipeRow> rows;
  String get key => '$collection|$code|$name';
  bool get isSub => code.toUpperCase().startsWith('SUB');
}

class CBEvent {
  CBEvent({
    required this.name,
    this.client = '',
    this.date = '',
    this.pax = 0,
    this.status = 'cotizacion',
    this.time = '',
    this.place = '',
    this.menu = '',
    this.amount = 0,
  });
  String name;
  String client;
  String date;
  int pax;
  String status;
  String time;
  String place;
  String menu;
  double amount;

  factory CBEvent.fromJson(Map<String, dynamic> j) => CBEvent(
        name: asText(j['name']),
        client: asText(j['client']),
        date: asText(j['date']),
        pax: asDouble(j['pax']).toInt(),
        status:
            asText(j['status']).isEmpty ? 'cotizacion' : asText(j['status']),
        time: asText(j['time']),
        place: asText(j['place']),
        menu: asText(j['menu']),
        amount: asDouble(j['amount']),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'client': client,
        'date': date,
        'pax': pax,
        'status': status,
        'time': time,
        'place': place,
        'menu': menu,
        'amount': amount,
      };
}

class CBUser {
  const CBUser(this.name, this.role, this.icon);
  final String name;
  final String role;
  final IconData icon;
}

const List<CBUser> kUsers = <CBUser>[
  CBUser('Caja', 'Cajero', Icons.point_of_sale),
  CBUser('Cocina', 'Cocina', Icons.soup_kitchen),
  CBUser('Cristhian', 'Admin', Icons.admin_panel_settings),
  CBUser('Inventario', 'Inventario', Icons.inventory_2),
  CBUser('Mesero', 'Mesero', Icons.room_service),
];

class CuisineBookApp extends StatelessWidget {
  const CuisineBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CuisineBook',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: c2,
        colorScheme: const ColorScheme.light(
          primary: c5,
          onPrimary: c1,
          secondary: c4,
          surface: c1,
          onSurface: c5,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: c1,
          foregroundColor: c5,
          elevation: 0,
          surfaceTintColor: c1,
        ),
        cardTheme: CardThemeData(
          color: c1,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: c3),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: c1,
          selectedColor: c5,
          side: const BorderSide(color: c3),
          labelStyle: const TextStyle(color: c5),
          secondaryLabelStyle: const TextStyle(color: c1),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: c1,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: c3),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: c3),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: c5, width: 1.4),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: c5,
            foregroundColor: c1,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999)),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: c5,
            side: const BorderSide(color: c3),
            backgroundColor: c1,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          ),
        ),
      ),
      home: const RootPage(),
    );
  }
}

// ---------------------------------------------------------------------------
// Estado raíz: carga datos base + persistencia local (shared_preferences)
// ---------------------------------------------------------------------------
class RootPage extends StatefulWidget {
  const RootPage({super.key});
  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  bool loading = true;
  String error = '';
  CBUser? user;
  String module = 'dashboard';
  final List<String> history = <String>[];
  String? openGroup;
  Recipe? selectedRecipe;

  List<Insumo> insumos = <Insumo>[];
  List<Recipe> recipes = <Recipe>[];
  List<CBEvent> events = <CBEvent>[];
  Map<String, Insumo> insumoByName = <String, Insumo>{};

  // Persistido
  Set<String> favorites = <String>{};
  List<Map<String, dynamic>> compras = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> lotes = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> mermas = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> produccion = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> kds = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> cajaMovs = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> clientes = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> reservaciones = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> proveedores = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> personal = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> aromas = <Map<String, dynamic>>[];
  Map<String, dynamic> fichaExtras = <String, dynamic>{};
  Map<String, dynamic> settings = <String, dynamic>{};
  Map<int, List<Map<String, dynamic>>> mesas =
      <int, List<Map<String, dynamic>>>{};

  SharedPreferences? prefs;

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<Map<String, dynamic>> _readList(String key) {
    final raw = prefs?.getString(key);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}
    return <Map<String, dynamic>>[];
  }

  Map<String, dynamic> _readMap(String key) {
    final raw = prefs?.getString(key);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return <String, dynamic>{};
  }

  Future<void> _load() async {
    try {
      prefs = await SharedPreferences.getInstance();
      final raw = await rootBundle.loadString('assets/data.json');
      final data = jsonDecode(raw) as Map<String, dynamic>;

      insumos = ((data['insumos'] as List?) ?? <dynamic>[])
          .whereType<Map>()
          .map((e) => Insumo.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      // Insumos agregados localmente (manual / importación aditiva)
      final extraInsumos = _readList('cb_extra_insumos');
      final names = insumos.map((i) => norm(i.name)).toSet();
      for (final e in extraInsumos) {
        final ins = Insumo.fromJson(e);
        if (ins.name.isNotEmpty && !names.contains(norm(ins.name))) {
          insumos.add(ins);
          names.add(norm(ins.name));
        }
      }
      // Ediciones persistidas sobre insumos base
      final overrides = _readMap('cb_insumo_overrides');
      for (final ins in insumos) {
        final o = overrides[ins.name];
        if (o is Map) {
          final m = Map<String, dynamic>.from(o);
          ins.brand = asText(m['brand']);
          ins.category = asText(m['category']);
          ins.unit = asText(m['unit']);
          ins.price = asDouble(m['price']);
          ins.supplier = asText(m['supplier']);
          ins.stock = asDouble(m['stock']);
          ins.minStock = asDouble(m['minStock']);
          ins.nutrition = Nutrition.fromJson(m['nutrition']);
        }
      }
      insumos.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      insumoByName = <String, Insumo>{
        for (final i in insumos) norm(i.name): i
      };

      final grouped = <String, Recipe>{};
      for (final e in ((data['recipeRows'] as List?) ?? <dynamic>[])
          .whereType<Map>()) {
        final j = Map<String, dynamic>.from(e);
        final key = '${asText(j['collection'])}|${asText(j['code'])}|${asText(j['recipe'])}';
        final recipe = grouped.putIfAbsent(
          key,
          () => Recipe(
            name: asText(j['recipe']),
            code: asText(j['code']),
            collection: asText(j['collection']),
            rows: <RecipeRow>[],
          ),
        );
        recipe.rows.add(RecipeRow(
          insumo: asText(j['insumo']),
          qty: asDouble(j['qty']),
          unit: asText(j['unit']),
        ));
      }
      recipes = grouped.values.toList()
        ..sort((a, b) {
          final c = a.collection.compareTo(b.collection);
          return c != 0
              ? c
              : a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });

      events = ((data['events'] as List?) ?? <dynamic>[])
          .whereType<Map>()
          .map((e) => CBEvent.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      final extraEvents = _readList('cb_extra_events');
      for (final e in extraEvents) {
        events.add(CBEvent.fromJson(e));
      }

      favorites = (prefs?.getStringList('cb_favorites') ?? <String>[]).toSet();
      compras = _readList('cb_compras');
      lotes = _readList('cb_lotes');
      mermas = _readList('cb_mermas');
      produccion = _readList('cb_produccion');
      kds = _readList('cb_kds');
      cajaMovs = _readList('cb_caja');
      clientes = _readList('cb_clientes');
      reservaciones = _readList('cb_reservaciones');
      proveedores = _readList('cb_proveedores');
      personal = _readList('cb_personal');
      aromas = _readList('cb_aromas');
      fichaExtras = _readMap('cb_ficha_extras');
      settings = _readMap('cb_settings');
      final mesasRaw = _readMap('cb_mesas');
      mesas = <int, List<Map<String, dynamic>>>{};
      mesasRaw.forEach((k, v) {
        final n = int.tryParse(k);
        if (n != null && v is List) {
          mesas[n] = v
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      });

      if (mounted) setState(() => loading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudieron cargar los datos: $e';
        });
      }
    }
  }

  Future<void> save() async {
    final p = prefs;
    if (p == null) return;
    final overrides = <String, dynamic>{};
    // Solo se guardan insumos editados respecto a su estado en memoria actual:
    // se persiste el estado completo de cada insumo tocado vía markEdited.
    final edited = p.getStringList('cb_edited_insumos') ?? <String>[];
    for (final name in edited) {
      final ins = insumoByName[norm(name)];
      if (ins != null) overrides[ins.name] = ins.toJson();
    }
    await p.setString('cb_insumo_overrides', jsonEncode(overrides));
    await p.setStringList('cb_favorites', favorites.toList());
    await p.setString('cb_compras', jsonEncode(compras));
    await p.setString('cb_lotes', jsonEncode(lotes));
    await p.setString('cb_mermas', jsonEncode(mermas));
    await p.setString('cb_produccion', jsonEncode(produccion));
    await p.setString('cb_kds', jsonEncode(kds));
    await p.setString('cb_caja', jsonEncode(cajaMovs));
    await p.setString('cb_clientes', jsonEncode(clientes));
    await p.setString('cb_reservaciones', jsonEncode(reservaciones));
    await p.setString('cb_proveedores', jsonEncode(proveedores));
    await p.setString('cb_personal', jsonEncode(personal));
    await p.setString('cb_aromas', jsonEncode(aromas));
    await p.setString('cb_ficha_extras', jsonEncode(fichaExtras));
    await p.setString('cb_settings', jsonEncode(settings));
    await p.setString(
        'cb_mesas',
        jsonEncode(<String, dynamic>{
          for (final e in mesas.entries) '${e.key}': e.value
        }));
  }

  Future<void> markEdited(Insumo ins) async {
    final p = prefs;
    if (p != null) {
      final edited = p.getStringList('cb_edited_insumos') ?? <String>[];
      if (!edited.contains(ins.name)) {
        edited.add(ins.name);
        await p.setStringList('cb_edited_insumos', edited);
      }
    }
    await save();
  }

  void refresh([VoidCallback? fn]) {
    setState(() {
      if (fn != null) fn();
    });
    save();
  }

  // Costeo: precio del insumo por su unidad; sin precio o sin cruce = $0.
  double rowCost(RecipeRow r) {
    final ins = insumoByName[norm(r.insumo)];
    if (ins == null) return 0;
    return r.qty * ins.price;
  }

  double recipeCost(Recipe r) =>
      r.rows.fold<double>(0, (sum, row) => sum + rowCost(row));

  int recipePending(Recipe r) => r.rows.where((row) {
        final ins = insumoByName[norm(row.insumo)];
        return ins == null || ins.price == 0;
      }).length;

  void go(String next) {
    if (next == module) {
      setState(() => openGroup = null);
      return;
    }
    setState(() {
      history.add(module);
      module = next;
      openGroup = null;
    });
  }

  void back() {
    if (history.isEmpty) return;
    setState(() {
      module = history.removeLast();
      openGroup = null;
    });
  }

  String moduleTitle(String m) {
    const titles = <String, String>{
      'dashboard': 'Dashboard',
      'insumos': 'Insumos',
      'proveedores': 'Proveedores',
      'compras': 'Compras',
      'inventario': 'Inventario',
      'recetas': 'Recetas',
      'subrecetas': 'Subrecetas',
      'ficha': 'Ficha Técnica',
      'escandallo': 'Escandallo / Costeo',
      'reporteCosto': 'Reporte de costo',
      'produccion': 'Producción',
      'pos': 'POS',
      'cocina': 'Cocina · KDS',
      'caja': 'Caja',
      'mermas': 'Mermas',
      'eventos': 'Eventos y Banquetes',
      'reservaciones': 'Reservaciones',
      'clientes': 'Clientes',
      'calendario': 'Calendario',
      'personal': 'Personal',
      'reportes': 'Reportes',
      'configuracion': 'Configuración',
    };
    return titles[m] ?? m;
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              CircularProgressIndicator(color: c5),
              SizedBox(height: 16),
              Text('Cargando CuisineBook…'),
            ],
          ),
        ),
      );
    }
    if (error.isNotEmpty) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.error_outline, size: 44, color: c4),
                const SizedBox(height: 12),
                Text(error, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      loading = true;
                      error = '';
                    });
                    _load();
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (user == null) {
      return LoginPage(onEnter: (u) => setState(() => user = u));
    }
    return ShellPage(state: this);
  }
}

// ---------------------------------------------------------------------------
// Login: ¿Quién entra a turno? 5 usuarios/roles, PIN 1234 visible y tocable
// ---------------------------------------------------------------------------
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.onEnter});
  final void Function(CBUser) onEnter;
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  CBUser selected = kUsers[2]; // Cristhian / Admin
  final TextEditingController pin = TextEditingController();
  String error = '';

  void enter() {
    if (pin.text.trim() == '1234') {
      widget.onEnter(selected);
    } else {
      setState(() => error = 'PIN incorrecto. Usa 1234.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Text('CuisineBook',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                          color: c5)),
                  const SizedBox(height: 6),
                  const Text('Administración de cocina',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c4)),
                  const SizedBox(height: 28),
                  const Text('¿Quién entra a turno?',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: kUsers.map((u) {
                      final isSel = u.name == selected.name;
                      return InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => setState(() => selected = u),
                        child: Container(
                          width: 158,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isSel ? c5 : c1,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: isSel ? c5 : c3),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Icon(u.icon,
                                      color: isSel ? c1 : c5, size: 26),
                                  const Spacer(),
                                  if (isSel)
                                    const Icon(Icons.check_circle,
                                        color: c1, size: 20),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(u.name,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                      color: isSel ? c1 : c5)),
                              Text(u.role,
                                  style: TextStyle(
                                      color: isSel ? c3 : c4, fontSize: 13)),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),
                  TextField(
                    controller: pin,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'PIN',
                      hintText: 'PIN de turno',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    onSubmitted: (_) => enter(),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ActionChip(
                      avatar: const Icon(Icons.touch_app, size: 18),
                      label: const Text('PIN 1234 · tocar para usar'),
                      onPressed: () => setState(() {
                        pin.text = '1234';
                        error = '';
                      }),
                    ),
                  ),
                  if (error.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(error,
                        style: const TextStyle(
                            color: c5, fontWeight: FontWeight.w600)),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: enter,
                    child: Text('Entrar como ${selected.name} · ${selected.role}'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shell: menú superior + lateral de iconos con submenú desplegable,
// botón Atrás/Regresar visible y Mis redes.
// ---------------------------------------------------------------------------
class MenuGroup {
  const MenuGroup(this.id, this.label, this.icon, this.items);
  final String id;
  final String label;
  final IconData icon;
  final List<List<String>> items; // [module, label]
}

const List<MenuGroup> kGroups = <MenuGroup>[
  MenuGroup('inicio', 'Inicio', Icons.dashboard_outlined, <List<String>>[
    <String>['dashboard', 'Dashboard'],
  ]),
  MenuGroup('almacen', 'Almacén', Icons.inventory_2_outlined, <List<String>>[
    <String>['insumos', 'Insumos'],
    <String>['proveedores', 'Proveedores'],
    <String>['compras', 'Compras'],
    <String>['inventario', 'Inventario'],
  ]),
  MenuGroup('recetario', 'Recetario', Icons.menu_book_outlined, <List<String>>[
    <String>['recetas', 'Recetas'],
    <String>['subrecetas', 'Subrecetas'],
    <String>['ficha', 'Ficha Técnica'],
    <String>['escandallo', 'Escandallo / Costeo'],
    <String>['reporteCosto', 'Reporte de costo'],
  ]),
  MenuGroup('operacion', 'Operación', Icons.restaurant_outlined, <List<String>>[
    <String>['produccion', 'Producción'],
    <String>['pos', 'POS'],
    <String>['cocina', 'Cocina · KDS'],
    <String>['caja', 'Caja'],
    <String>['mermas', 'Mermas'],
  ]),
  MenuGroup('eventosG', 'Eventos', Icons.event_outlined, <List<String>>[
    <String>['eventos', 'Eventos y Banquetes'],
    <String>['reservaciones', 'Reservaciones'],
    <String>['clientes', 'Clientes'],
    <String>['calendario', 'Calendario'],
  ]),
  MenuGroup('admin', 'Admin', Icons.settings_outlined, <List<String>>[
    <String>['personal', 'Personal'],
    <String>['reportes', 'Reportes'],
    <String>['configuracion', 'Configuración'],
  ]),
];

class ShellPage extends StatelessWidget {
  const ShellPage({super.key, required this.state});
  final _RootPageState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    final group = kGroups.where((g) => g.id == s.openGroup).toList();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: Row(
          children: <Widget>[
            const Text('CuisineBook',
                style: TextStyle(
                    fontWeight: FontWeight.w800, letterSpacing: -0.5)),
            const SizedBox(width: 10),
            Flexible(
              child: Text(s.moduleTitle(s.module),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, color: c4)),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Buscar',
            icon: const Icon(Icons.search),
            onPressed: () => showGlobalSearch(context, s),
          ),
          IconButton(
            tooltip: 'Mis redes',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => showRedes(context, s),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Chip(
              avatar: Icon(s.user!.icon, size: 18),
              label: Text('${s.user!.name} · ${s.user!.role}'),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(46),
          child: Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
            child: OutlinedButton.icon(
              onPressed: s.history.isEmpty ? null : s.back,
              icon: const Icon(Icons.arrow_back, size: 18),
              label: Text(s.history.isEmpty
                  ? 'Atrás'
                  : 'Regresar a ${s.moduleTitle(s.history.last)}'),
            ),
          ),
        ),
      ),
      body: Stack(
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Menú lateral de iconos
              Container(
                width: 66,
                decoration: const BoxDecoration(
                  color: c1,
                  border: Border(right: BorderSide(color: c3)),
                ),
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  children: <Widget>[
                    for (final g in kGroups)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => s.setState(() {
                            s.openGroup =
                                s.openGroup == g.id ? null : g.id;
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                              color: s.openGroup == g.id ||
                                      g.items.any((i) => i[0] == s.module)
                                  ? c5
                                  : c1,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: c3),
                            ),
                            child: Column(
                              children: <Widget>[
                                Icon(g.icon,
                                    size: 23,
                                    color: s.openGroup == g.id ||
                                            g.items
                                                .any((i) => i[0] == s.module)
                                        ? c1
                                        : c5),
                                const SizedBox(height: 3),
                                Text(g.label,
                                    style: TextStyle(
                                        fontSize: 9.5,
                                        color: s.openGroup == g.id ||
                                                g.items.any(
                                                    (i) => i[0] == s.module)
                                            ? c1
                                            : c4)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    const Divider(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => showRedes(context, s),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 9),
                          child: Column(
                            children: <Widget>[
                              Icon(Icons.share_outlined, size: 23, color: c5),
                              SizedBox(height: 3),
                              Text('Mis redes',
                                  style: TextStyle(fontSize: 9.5, color: c4)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => s.setState(() {
                          s.user = null;
                          s.module = 'dashboard';
                          s.history.clear();
                          s.openGroup = null;
                        }),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 9),
                          child: Column(
                            children: <Widget>[
                              Icon(Icons.logout, size: 23, color: c5),
                              SizedBox(height: 3),
                              Text('Salir',
                                  style: TextStyle(fontSize: 9.5, color: c4)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: moduleBody(context, s)),
            ],
          ),
          // Submenú desplegable a la derecha del lateral
          if (group.isNotEmpty) ...<Widget>[
            Positioned.fill(
              left: 66,
              child: GestureDetector(
                onTap: () => s.setState(() => s.openGroup = null),
                child: Container(color: Colors.black.withValues(alpha: 0.18)),
              ),
            ),
            Positioned(
              left: 66,
              top: 0,
              bottom: 0,
              width: 228,
              child: Material(
                color: c1,
                elevation: 6,
                child: ListView(
                  padding: const EdgeInsets.all(14),
                  children: <Widget>[
                    Text(group.first.label,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    const Text('Elige una opción',
                        style: TextStyle(color: c4, fontSize: 13)),
                    const SizedBox(height: 14),
                    for (final item in group.first.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () => s.go(item[0]),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 13),
                            decoration: BoxDecoration(
                              color: s.module == item[0] ? c5 : c2,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: c3),
                            ),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(item[1],
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: s.module == item[0]
                                              ? c1
                                              : c5)),
                                ),
                                if (s.module == item[0])
                                  const Icon(Icons.check,
                                      color: c1, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

Widget moduleBody(BuildContext context, _RootPageState s) {
  switch (s.module) {
    case 'insumos':
      return InsumosPage(state: s);
    case 'proveedores':
      return ProveedoresPage(state: s);
    case 'compras':
      return ComprasPage(state: s);
    case 'inventario':
      return InventarioPage(state: s);
    case 'recetas':
      return RecetasPage(state: s, subOnly: false);
    case 'subrecetas':
      return RecetasPage(state: s, subOnly: true);
    case 'ficha':
      return FichaPage(state: s);
    case 'escandallo':
      return EscandalloPage(state: s);
    case 'reporteCosto':
      return ReporteCostoPage(state: s);
    case 'produccion':
      return ProduccionPage(state: s);
    case 'pos':
      return PosPage(state: s);
    case 'cocina':
      return CocinaPage(state: s);
    case 'caja':
      return CajaPage(state: s);
    case 'mermas':
      return MermasPage(state: s);
    case 'eventos':
      return EventosPage(state: s);
    case 'reservaciones':
      return GenericCrudPage(
        state: s,
        title: 'Reservaciones',
        store: () => s.reservaciones,
        fields: const <String>['Cliente', 'Fecha', 'Hora', 'Pax', 'Mesa', 'Notas'],
        emptyText: 'Sin reservaciones capturadas.',
      );
    case 'clientes':
      return GenericCrudPage(
        state: s,
        title: 'Clientes',
        store: () => s.clientes,
        fields: const <String>['Nombre', 'Teléfono', 'Correo', 'Notas'],
        emptyText: 'Sin clientes capturados.',
      );
    case 'calendario':
      return CalendarioPage(state: s);
    case 'personal':
      return PersonalPage(state: s);
    case 'reportes':
      return ReportesPage(state: s);
    case 'configuracion':
      return ConfiguracionPage(state: s);
    case 'dashboard':
    default:
      return DashboardPage(state: s);
  }
}

void showRedes(BuildContext context, _RootPageState s) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text('Mis redes',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('Enlaces guardados en Configuración > Negocio.',
                style: TextStyle(color: c4)),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () =>
                  openLink(ctx, asText(s.settings['whatsapp']), 'WhatsApp'),
              icon: const Icon(Icons.chat_outlined),
              label: const Text('WhatsApp'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () =>
                  openLink(ctx, asText(s.settings['facebook']), 'Facebook'),
              icon: const Icon(Icons.facebook_outlined),
              label: const Text('Facebook'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () =>
                  openLink(ctx, asText(s.settings['instagram']), 'Instagram'),
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Instagram'),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                s.go('configuracion');
              },
              child: const Text('Configurar enlaces'),
            ),
          ],
        ),
      ),
    ),
  );
}

void showGlobalSearch(BuildContext context, _RootPageState s) {
  final controller = TextEditingController();
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) {
        final q = norm(controller.text);
        final foundRecipes = q.isEmpty
            ? <Recipe>[]
            : s.recipes
                .where((r) => norm(r.name).contains(q) || norm(r.code).contains(q))
                .take(12)
                .toList();
        final foundInsumos = q.isEmpty
            ? <Insumo>[]
            : s.insumos.where((i) => norm(i.name).contains(q)).take(12).toList();
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                20, 4, 20, 24 + MediaQuery.of(ctx).viewInsets.bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text('Buscar en CuisineBook',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: const InputDecoration(
                      hintText: 'Receta, código o insumo…',
                      prefixIcon: Icon(Icons.search)),
                  onChanged: (_) => setSheet(() {}),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: <Widget>[
                      for (final r in foundRecipes)
                        ListTile(
                          leading: const Icon(Icons.menu_book_outlined),
                          title: Text(r.name),
                          subtitle: Text('${r.collection} · ${r.code}'),
                          onTap: () {
                            Navigator.pop(ctx);
                            s.selectedRecipe = r;
                            s.go('ficha');
                          },
                        ),
                      for (final i in foundInsumos)
                        ListTile(
                          leading: const Icon(Icons.inventory_2_outlined),
                          title: Text(i.name),
                          subtitle: Text(
                              '${money(i.price)}/${i.unit.isEmpty ? 'unidad' : i.unit}'),
                          onTap: () {
                            Navigator.pop(ctx);
                            s.go('insumos');
                          },
                        ),
                      if (q.isNotEmpty &&
                          foundRecipes.isEmpty &&
                          foundInsumos.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('Sin resultados.'),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

// ---------------------------------------------------------------------------
// Helpers de UI
// ---------------------------------------------------------------------------
Widget pagePad(List<Widget> children) => ListView(
      padding: const EdgeInsets.all(16),
      children: children,
    );

Widget pageTitle(String title, String subtitle) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title,
              style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6)),
          const SizedBox(height: 3),
          Text(subtitle, style: const TextStyle(color: c4)),
        ],
      ),
    );

Widget statCard(String label, String value, String detail) => Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(label, style: const TextStyle(color: c4, fontSize: 13)),
            const SizedBox(height: 6),
            Text(value,
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5)),
            const SizedBox(height: 4),
            Text(detail, style: const TextStyle(color: c4, fontSize: 13)),
          ],
        ),
      ),
    );

Widget pill(String text, {bool dark = false}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: dark ? c5 : c2,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c3),
      ),
      child: Text(text,
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: dark ? c1 : c5)),
    );

Widget emptyBox(String text) => Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: <Widget>[
            const Icon(Icons.inbox_outlined, size: 36, color: c4),
            const SizedBox(height: 10),
            Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(color: c4)),
          ],
        ),
      ),
    );

Widget barRow(String label, double value, double max, String valueText) {
  final frac = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(label)),
            Text(valueText,
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: frac,
            minHeight: 9,
            backgroundColor: c2,
            valueColor: const AlwaysStoppedAnimation<Color>(c5),
          ),
        ),
      ],
    ),
  );
}

Future<Map<String, String>?> formDialog(
  BuildContext context, {
  required String title,
  required List<String> fields,
  Map<String, String> initial = const <String, String>{},
  String saveLabel = 'Guardar',
}) {
  final controllers = <String, TextEditingController>{
    for (final f in fields)
      f: TextEditingController(text: initial[f] ?? ''),
  };
  return showDialog<Map<String, String>>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final f in fields) ...<Widget>[
              TextField(
                controller: controllers[f],
                maxLines: f.toLowerCase().contains('nota') ||
                        f.toLowerCase().contains('procedimiento') ||
                        f.toLowerCase().contains('menú') ||
                        f.toLowerCase().contains('menu')
                    ? 3
                    : 1,
                decoration: InputDecoration(labelText: f),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar')),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, <String, String>{
            for (final f in fields) f: controllers[f]!.text.trim(),
          }),
          child: Text(saveLabel),
        ),
      ],
    ),
  );
}

void snack(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

// ---------------------------------------------------------------------------
// Dashboard
// ---------------------------------------------------------------------------
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.state});
  final _RootPageState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    final sinPrecio = s.insumos.where((i) => i.price == 0).length;
    final sinNutricion =
        s.insumos.where((i) => !i.nutrition.hasData).length;
    final stockBajo =
        s.insumos.where((i) => i.minStock > 0 && i.stock < i.minStock).length;
    final byCollection = <String, int>{};
    for (final r in s.recipes) {
      byCollection[r.collection] = (byCollection[r.collection] ?? 0) + 1;
    }
    final collections = byCollection.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxCollection =
        collections.isEmpty ? 1 : collections.first.value.toDouble();
    final ventasCaja = s.cajaMovs
        .where((m) => asText(m['tipo']) == 'venta')
        .fold<double>(0, (sum, m) => sum + asDouble(m['monto']));
    final comprasPendientes =
        s.compras.where((c) => c['done'] != true).length;
    final topCost = List<Recipe>.from(s.recipes)
      ..sort((a, b) => s.recipeCost(b).compareTo(s.recipeCost(a)));

    return pagePad(<Widget>[
      pageTitle('Dashboard',
          'Hola, ${s.user!.name}. Todo tu recetario e insumos en un solo lugar.'),
      LayoutBuilder(
        builder: (ctx, constraints) {
          final cols = constraints.maxWidth > 720 ? 4 : 2;
          final w = (constraints.maxWidth - (cols - 1) * 12) / cols;
          final cards = <Widget>[
            statCard('Recetas', '${s.recipes.length}',
                '${s.recipes.where((r) => r.isSub).length} subrecetas SUB-G'),
            statCard('Insumos', '${s.insumos.length}',
                '$sinPrecio en \$0 · $sinNutricion sin nutrición'),
            statCard('Eventos', '${s.events.length}',
                '${s.events.where((e) => e.status == 'confirmado').length} confirmados'),
            statCard('Ventas en caja', money(ventasCaja),
                '$comprasPendientes compras pendientes'),
          ];
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: cards
                .map((c) => SizedBox(width: w, child: c))
                .toList(),
          );
        },
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Recetas por colección',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              for (final e in collections)
                barRow(e.key, e.value.toDouble(), maxCollection.toDouble(), '${e.value}'),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Alertas',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  pill('$sinPrecio insumos en \$0', dark: true),
                  pill('$sinNutricion sin nutrición'),
                  pill('$stockBajo con stock bajo'),
                  pill('${s.kds.where((k) => asText(k['estado']) != 'Listo').length} comandas en cocina'),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: () => s.go('insumos'),
                    icon: const Icon(Icons.search),
                    label: const Text('Buscar precios · \$0'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => s.go('recetas'),
                    icon: const Icon(Icons.menu_book_outlined),
                    label: const Text('Ver recetas'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => s.go('eventos'),
                    icon: const Icon(Icons.event_outlined),
                    label: const Text('Eventos'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => s.go('pos'),
                    icon: const Icon(Icons.point_of_sale),
                    label: const Text('Abrir POS'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Recetas de mayor costo directo',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              for (final r in topCost.take(6))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(r.name),
                  subtitle: Text('${r.collection} · ${r.code}'),
                  trailing: Text(money(s.recipeCost(r)),
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  onTap: () {
                    s.selectedRecipe = r;
                    s.go('ficha');
                  },
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Próximos eventos',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              if (s.events.isEmpty) const Text('Sin eventos capturados.'),
              for (final e in s.events.take(6))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_outlined),
                  title: Text(e.name),
                  subtitle: Text(
                      '${e.date} · ${e.pax} pax · ${e.status}${e.client.isEmpty ? '' : ' · ${e.client}'}'),
                  onTap: () => s.go('eventos'),
                ),
            ],
          ),
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Insumos con nutrición, filtros, buscar precio/nutrición, editar formulario
// ---------------------------------------------------------------------------
class InsumosPage extends StatefulWidget {
  const InsumosPage({super.key, required this.state});
  final _RootPageState state;
  @override
  State<InsumosPage> createState() => _InsumosPageState();
}

class _InsumosPageState extends State<InsumosPage> {
  String query = '';
  String filter = 'Todos';
  static const List<String> filters = <String>[
    'Todos',
    '\$0',
    'Con precio',
    'Sin nutrición',
    'Con nutrición',
    'Stock bajo',
  ];

  List<Insumo> get visible {
    final s = widget.state;
    return s.insumos.where((i) {
      if (query.isNotEmpty &&
          !norm(i.name).contains(norm(query)) &&
          !norm(i.brand).contains(norm(query)) &&
          !norm(i.supplier).contains(norm(query))) {
        return false;
      }
      switch (filter) {
        case '\$0':
          return i.price == 0;
        case 'Con precio':
          return i.price > 0;
        case 'Sin nutrición':
          return !i.nutrition.hasData;
        case 'Con nutrición':
          return i.nutrition.hasData;
        case 'Stock bajo':
          return i.minStock > 0 && i.stock < i.minStock;
        default:
          return true;
      }
    }).toList();
  }

  Future<void> editInsumo(Insumo ins, {bool isNew = false}) async {
    final s = widget.state;
    final result = await formDialog(
      context,
      title: isNew ? 'Nuevo insumo' : 'Editar insumo',
      fields: const <String>[
        'Nombre',
        'Marca',
        'Categoría',
        'Unidad',
        'Precio',
        'Proveedor',
        'Stock',
        'Stock mínimo',
        'Calorías /100g',
        'Proteína g /100g',
        'Carbohidratos g /100g',
        'Azúcares g /100g',
        'Fibra g /100g',
        'Grasa total g /100g',
        'Grasa saturada g /100g',
        'Sodio mg /100g',
        'Colesterol mg /100g',
        'Porción cantidad',
        'Porción unidad',
        'Peso pieza g',
        'Vitaminas y minerales',
        'Fuente nutrición',
      ],
      initial: <String, String>{
        'Nombre': ins.name,
        'Marca': ins.brand,
        'Categoría': ins.category,
        'Unidad': ins.unit,
        'Precio': qtyText(ins.price),
        'Proveedor': ins.supplier,
        'Stock': qtyText(ins.stock),
        'Stock mínimo': qtyText(ins.minStock),
        'Calorías /100g': ins.nutrition.calories == null
            ? ''
            : qtyText(ins.nutrition.calories!),
        'Proteína g /100g': ins.nutrition.protein == null
            ? ''
            : qtyText(ins.nutrition.protein!),
        'Carbohidratos g /100g': ins.nutrition.carbs == null
            ? ''
            : qtyText(ins.nutrition.carbs!),
        'Azúcares g /100g': ins.nutrition.sugars == null
            ? ''
            : qtyText(ins.nutrition.sugars!),
        'Fibra g /100g':
            ins.nutrition.fiber == null ? '' : qtyText(ins.nutrition.fiber!),
        'Grasa total g /100g':
            ins.nutrition.fat == null ? '' : qtyText(ins.nutrition.fat!),
        'Grasa saturada g /100g': ins.nutrition.saturatedFat == null
            ? ''
            : qtyText(ins.nutrition.saturatedFat!),
        'Sodio mg /100g': ins.nutrition.sodiumMg == null
            ? ''
            : qtyText(ins.nutrition.sodiumMg!),
        'Colesterol mg /100g': ins.nutrition.cholesterolMg == null
            ? ''
            : qtyText(ins.nutrition.cholesterolMg!),
        'Porción cantidad': ins.nutrition.servingQty == null
            ? ''
            : qtyText(ins.nutrition.servingQty!),
        'Porción unidad': ins.nutrition.servingUnit,
        'Peso pieza g':
            ins.nutrition.pieceG == null ? '' : qtyText(ins.nutrition.pieceG!),
        'Vitaminas y minerales': ins.nutrition.vitamins,
        'Fuente nutrición': ins.nutrition.source,
      },
      saveLabel: 'Guardar cambios',
    );
    if (result == null || !mounted) return;
    final name = result['Nombre']!.trim();
    if (name.isEmpty) {
      snack(context, 'El nombre es obligatorio.');
      return;
    }
    if (isNew && s.insumoByName.containsKey(norm(name))) {
      snack(context, 'Ese insumo ya existe; no se duplicó.');
      return;
    }
    s.refresh(() {
      ins.name = name;
      ins.brand = result['Marca']!;
      ins.category = result['Categoría']!;
      ins.unit = result['Unidad']!;
      ins.price = asDouble(result['Precio']);
      ins.supplier = result['Proveedor']!;
      ins.stock = asDouble(result['Stock']);
      ins.minStock = asDouble(result['Stock mínimo']);
      ins.nutrition = Nutrition(
        calories: asNullableDouble(result['Calorías /100g']),
        protein: asNullableDouble(result['Proteína g /100g']),
        carbs: asNullableDouble(result['Carbohidratos g /100g']),
        sugars: asNullableDouble(result['Azúcares g /100g']),
        fiber: asNullableDouble(result['Fibra g /100g']),
        fat: asNullableDouble(result['Grasa total g /100g']),
        saturatedFat: asNullableDouble(result['Grasa saturada g /100g']),
        sodiumMg: asNullableDouble(result['Sodio mg /100g']),
        cholesterolMg: asNullableDouble(result['Colesterol mg /100g']),
        servingQty: asNullableDouble(result['Porción cantidad']),
        servingUnit: result['Porción unidad']!,
        pieceG: asNullableDouble(result['Peso pieza g']),
        vitamins: result['Vitaminas y minerales']!,
        source: result['Fuente nutrición']!,
      );
      if (isNew) {
        s.insumos.add(ins);
        s.insumos
            .sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      }
      s.insumoByName = <String, Insumo>{
        for (final i in s.insumos) norm(i.name): i
      };
    });
    if (isNew) {
      final extra = s.prefs?.getString('cb_extra_insumos');
      final list = extra == null
          ? <dynamic>[]
          : (jsonDecode(extra) as List<dynamic>);
      list.add(ins.toJson());
      await s.prefs?.setString('cb_extra_insumos', jsonEncode(list));
    }
    await s.markEdited(ins);
    if (mounted) {
      snack(context,
          'Insumo guardado. Recetas y costos que lo usan se recalculan.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final list = visible;
    final sinPrecio = s.insumos.where((i) => i.price == 0).length;
    final sinNutricion = s.insumos.where((i) => !i.nutrition.hasData).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              pageTitle('Insumos',
                  '${s.insumos.length} insumos · $sinPrecio en \$0 · $sinNutricion sin nutrición'),
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Buscar insumo, marca o proveedor…',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => query = v),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    for (final f in filters) ...<Widget>[
                      ChoiceChip(
                        label: Text(f),
                        selected: filter == f,
                        showCheckmark: true,
                        onSelected: (_) => setState(() => filter = f),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: () => editInsumo(Insumo(name: ''), isNew: true),
                    icon: const Icon(Icons.add),
                    label: const Text('Nuevo insumo'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => openWeb(context,
                        'precio insumo cocina México ${list.isNotEmpty ? list.first.name : ''}'),
                    icon: const Icon(Icons.travel_explore),
                    label: const Text('Buscar precios · \$0'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => openWeb(context,
                        'información nutricional por 100 g ${list.isNotEmpty ? list.first.name : 'alimento'}'),
                    icon: const Icon(Icons.monitor_heart_outlined),
                    label: const Text('Buscar nutrición'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('${list.length} resultados',
                  style: const TextStyle(color: c4, fontSize: 13)),
              const SizedBox(height: 8),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: emptyBox('Sin insumos con ese filtro.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: list.length,
                  itemBuilder: (ctx, index) {
                    final ins = list[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(ins.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                          '${money(ins.price)}/${ins.unit.isEmpty ? 'unidad' : ins.unit}'
                          '${ins.supplier.isEmpty ? '' : ' · ${ins.supplier}'}'
                          '${ins.brand.isEmpty ? '' : ' · ${ins.brand}'}\n'
                          'Stock ${qtyText(ins.stock)}${ins.minStock > 0 ? ' / mínimo ${qtyText(ins.minStock)}' : ''} · ${ins.nutrition.summary}',
                        ),
                        isThreeLine: true,
                        trailing: Wrap(
                          spacing: 2,
                          children: <Widget>[
                            if (ins.price == 0)
                              IconButton(
                                tooltip: 'Buscar precio en web',
                                icon: const Icon(Icons.travel_explore),
                                onPressed: () => openWeb(context,
                                    'precio ${ins.name} México mayoreo cocina'),
                              ),
                            if (!ins.nutrition.hasData)
                              IconButton(
                                tooltip: 'Buscar nutrición en web',
                                icon: const Icon(Icons.monitor_heart_outlined),
                                onPressed: () => openWeb(context,
                                    'información nutricional ${ins.name} por 100 g calorías proteína'),
                              ),
                            IconButton(
                              tooltip: 'Editar insumo',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => editInsumo(ins),
                            ),
                          ],
                        ),
                        onTap: () => editInsumo(ins),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Proveedores
// ---------------------------------------------------------------------------
class ProveedoresPage extends StatelessWidget {
  const ProveedoresPage({super.key, required this.state});
  final _RootPageState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    final fromInsumos = <String, int>{};
    for (final i in s.insumos) {
      if (i.supplier.trim().isNotEmpty) {
        fromInsumos[i.supplier.trim()] =
            (fromInsumos[i.supplier.trim()] ?? 0) + 1;
      }
    }
    return pagePad(<Widget>[
      pageTitle('Proveedores',
          'Proveedores capturados y los asignados en insumos.'),
      FilledButton.icon(
        onPressed: () async {
          final r = await formDialog(
            context,
            title: 'Nuevo proveedor',
            fields: const <String>[
              'Nombre',
              'Contacto',
              'Teléfono',
              'Correo',
              'Notas'
            ],
          );
          if (r == null || r['Nombre']!.isEmpty) return;
          s.refresh(() => s.proveedores.add(<String, dynamic>{
                'nombre': r['Nombre'],
                'contacto': r['Contacto'],
                'telefono': r['Teléfono'],
                'correo': r['Correo'],
                'notas': r['Notas'],
              }));
        },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo proveedor'),
      ),
      const SizedBox(height: 16),
      if (s.proveedores.isEmpty && fromInsumos.isEmpty)
        emptyBox(
            'Sin proveedores capturados. Agrégalos aquí o asígnalos al editar un insumo.'),
      for (final p in s.proveedores)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: const Icon(Icons.local_shipping_outlined),
            title: Text(asText(p['nombre']),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(<String>[
              asText(p['contacto']),
              asText(p['telefono']),
              asText(p['correo']),
              asText(p['notas']),
            ].where((e) => e.isNotEmpty).join(' · ')),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => s.refresh(() => s.proveedores.remove(p)),
            ),
          ),
        ),
      if (fromInsumos.isNotEmpty) ...<Widget>[
        const SizedBox(height: 8),
        const Text('Desde insumos',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        for (final e in fromInsumos.entries)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: Text(e.key),
              subtitle: Text('${e.value} insumos asignados'),
            ),
          ),
      ],
    ]);
  }
}

// ---------------------------------------------------------------------------
// Compras
// ---------------------------------------------------------------------------
class ComprasPage extends StatelessWidget {
  const ComprasPage({super.key, required this.state});
  final _RootPageState state;

  double itemCost(Map<String, dynamic> c) {
    final ins = state.insumoByName[norm(asText(c['name']))];
    if (ins == null) return 0;
    return asDouble(c['qty']) * ins.price;
  }

  @override
  Widget build(BuildContext context) {
    final s = state;
    final total =
        s.compras.fold<double>(0, (sum, c) => sum + itemCost(c));
    final pendientes = s.compras.where((c) => c['done'] != true).length;
    return pagePad(<Widget>[
      pageTitle('Compras',
          '$pendientes pendientes · total estimado ${money(total)}'),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: <Widget>[
          FilledButton.icon(
            onPressed: () async {
              final r = await formDialog(
                context,
                title: 'Agregar a compras',
                fields: const <String>['Insumo', 'Cantidad', 'Unidad'],
              );
              if (r == null || r['Insumo']!.isEmpty) return;
              s.refresh(() => s.compras.add(<String, dynamic>{
                    'name': r['Insumo'],
                    'qty': asDouble(r['Cantidad']),
                    'unit': r['Unidad'],
                    'done': false,
                    'source': 'Manual',
                  }));
            },
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Agregar'),
          ),
          OutlinedButton.icon(
            onPressed: () {
              var added = 0;
              s.refresh(() {
                for (final ins in s.insumos.where(
                    (i) => i.minStock > 0 && i.stock < i.minStock)) {
                  final exists = s.compras.any((c) =>
                      norm(asText(c['name'])) == norm(ins.name) &&
                      c['done'] != true);
                  if (!exists) {
                    s.compras.add(<String, dynamic>{
                      'name': ins.name,
                      'qty': ins.minStock - ins.stock,
                      'unit': ins.unit,
                      'done': false,
                      'source': 'Stock bajo',
                    });
                    added++;
                  }
                }
              });
              snack(context,
                  added == 0 ? 'Nada por reponer.' : '$added insumos agregados por stock bajo.');
            },
            icon: const Icon(Icons.inventory_2_outlined),
            label: const Text('Generar por stock bajo'),
          ),
          OutlinedButton.icon(
            onPressed: s.compras.isEmpty
                ? null
                : () async {
                    final text = s.compras
                        .map((c) =>
                            '${c['done'] == true ? '✓' : '•'} ${asText(c['name'])} — ${qtyText(asDouble(c['qty']))} ${asText(c['unit'])}')
                        .join('\n');
                    await Clipboard.setData(ClipboardData(text: text));
                    if (context.mounted) {
                      snack(context, 'Lista de compras copiada.');
                    }
                  },
            icon: const Icon(Icons.copy_outlined),
            label: const Text('Copiar lista'),
          ),
          OutlinedButton.icon(
            onPressed: s.compras.isEmpty
                ? null
                : () => s.refresh(
                    () => s.compras.removeWhere((c) => c['done'] == true)),
            icon: const Icon(Icons.cleaning_services_outlined),
            label: const Text('Limpiar comprados'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      if (s.compras.isEmpty)
        emptyBox(
            'Lista vacía. Usa “Usar receta” en una receta o agrega insumos manualmente.'),
      for (final c in s.compras)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: CheckboxListTile(
            value: c['done'] == true,
            activeColor: c5,
            checkColor: c1,
            onChanged: (v) => s.refresh(() => c['done'] = v ?? false),
            title: Text(asText(c['name']),
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    decoration: c['done'] == true
                        ? TextDecoration.lineThrough
                        : null)),
            subtitle: Text(
                '${qtyText(asDouble(c['qty']))} ${asText(c['unit'])} · ${asText(c['source'])} · ${money(itemCost(c))}'),
            secondary: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => s.refresh(() => s.compras.remove(c)),
            ),
          ),
        ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Inventario: stock, lotes y acceso a mermas
// ---------------------------------------------------------------------------
class InventarioPage extends StatefulWidget {
  const InventarioPage({super.key, required this.state});
  final _RootPageState state;
  @override
  State<InventarioPage> createState() => _InventarioPageState();
}

class _InventarioPageState extends State<InventarioPage> {
  String query = '';
  bool soloBajo = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final list = s.insumos.where((i) {
      if (query.isNotEmpty && !norm(i.name).contains(norm(query))) {
        return false;
      }
      if (soloBajo && !(i.minStock > 0 && i.stock < i.minStock)) {
        return false;
      }
      return true;
    }).toList();
    final valor = s.insumos
        .fold<double>(0, (sum, i) => sum + i.stock * i.price);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              pageTitle('Inventario',
                  'Valor en stock ${money(valor)} · ${s.lotes.length} lotes · ${s.mermas.length} mermas'),
              TextField(
                decoration: const InputDecoration(
                    hintText: 'Buscar insumo…',
                    prefixIcon: Icon(Icons.search)),
                onChanged: (v) => setState(() => query = v),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  ChoiceChip(
                    label: const Text('Stock bajo'),
                    selected: soloBajo,
                    onSelected: (v) => setState(() => soloBajo = v),
                  ),
                  FilledButton.icon(
                    onPressed: () async {
                      final r = await formDialog(
                        context,
                        title: 'Nuevo lote',
                        fields: const <String>[
                          'Insumo',
                          'Lote',
                          'Cantidad',
                          'Unidad',
                          'Caducidad',
                          'Ubicación'
                        ],
                      );
                      if (r == null || r['Insumo']!.isEmpty) return;
                      s.refresh(() => s.lotes.add(<String, dynamic>{
                            'insumo': r['Insumo'],
                            'lote': r['Lote'],
                            'qty': asDouble(r['Cantidad']),
                            'unit': r['Unidad'],
                            'caducidad': r['Caducidad'],
                            'ubicacion': r['Ubicación'],
                          }));
                    },
                    icon: const Icon(Icons.add_box_outlined),
                    label: const Text('Nuevo lote'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => s.go('mermas'),
                    icon: const Icon(Icons.delete_sweep_outlined),
                    label: const Text('Registrar merma'),
                  ),
                ],
              ),
              if (s.lotes.isNotEmpty) ...<Widget>[
                const SizedBox(height: 14),
                const Text('Lotes',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                for (final lote in s.lotes)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.qr_code_2_outlined),
                      title: Text(
                          '${asText(lote['insumo'])} · lote ${asText(lote['lote'])}'),
                      subtitle: Text(
                          '${qtyText(asDouble(lote['qty']))} ${asText(lote['unit'])} · caduca ${asText(lote['caducidad'])} · ${asText(lote['ubicacion'])}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () =>
                            s.refresh(() => s.lotes.remove(lote)),
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 10),
              Text('${list.length} insumos',
                  style: const TextStyle(color: c4, fontSize: 13)),
              const SizedBox(height: 8),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: list.length,
            itemBuilder: (ctx, index) {
              final ins = list[index];
              final bajo = ins.minStock > 0 && ins.stock < ins.minStock;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(ins.name,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                      'Stock ${qtyText(ins.stock)} ${ins.unit} · mínimo ${qtyText(ins.minStock)}${bajo ? ' · STOCK BAJO' : ''} · ${money(ins.price)}/${ins.unit.isEmpty ? 'unidad' : ins.unit}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () async {
                          s.refresh(() {
                            ins.stock =
                                (ins.stock - 1).clamp(0, double.infinity);
                          });
                          await s.markEdited(ins);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () async {
                          s.refresh(() => ins.stock += 1);
                          await s.markEdited(ins);
                        },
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
}

// ---------------------------------------------------------------------------
// Recetas / Subrecetas: colecciones separadas, favoritas, buscar web,
// escalado y Usar receta -> Compras
// ---------------------------------------------------------------------------
class RecetasPage extends StatefulWidget {
  const RecetasPage({super.key, required this.state, required this.subOnly});
  final _RootPageState state;
  final bool subOnly;
  @override
  State<RecetasPage> createState() => _RecetasPageState();
}

class _RecetasPageState extends State<RecetasPage> {
  String query = '';
  String collection = 'Todas';
  bool soloFavoritas = false;

  Future<void> scaleDialog(Recipe r) async {
    final s = widget.state;
    final controller = TextEditingController(text: '1');
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) {
          final pax = asDouble(controller.text);
          final factor = pax <= 0 ? 0.0 : pax;
          return AlertDialog(
            title: Text('Escalar · ${r.name}'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                      'Cantidades base para 1 persona. Escribe cuántas personas vas a servir.'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                        labelText: 'Personas a servir',
                        prefixIcon: Icon(Icons.people_outline)),
                    onChanged: (_) => setDlg(() {}),
                  ),
                  const SizedBox(height: 14),
                  for (final row in r.rows)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: <Widget>[
                          Expanded(child: Text(row.insumo)),
                          Text(
                              '${qtyText(row.qty * factor)} ${row.unit} · ${money(s.rowCost(row) * factor)}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  const Divider(height: 24),
                  Text(
                      'Costo directo escalado: ${money(s.recipeCost(r) * factor)}',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cerrar')),
              FilledButton.icon(
                onPressed: factor <= 0
                    ? null
                    : () {
                        s.refresh(() {
                          for (final row in r.rows) {
                            final exists = s.compras.indexWhere((c) =>
                                norm(asText(c['name'])) == norm(row.insumo) &&
                                c['done'] != true);
                            if (exists >= 0) {
                              s.compras[exists]['qty'] =
                                  asDouble(s.compras[exists]['qty']) +
                                      row.qty * factor;
                            } else {
                              s.compras.add(<String, dynamic>{
                                'name': row.insumo,
                                'qty': row.qty * factor,
                                'unit': row.unit,
                                'done': false,
                                'source': r.name,
                              });
                            }
                          }
                        });
                        Navigator.pop(ctx);
                        snack(context,
                            'Ingredientes de ${r.name} agregados a Compras.');
                      },
                icon: const Icon(Icons.shopping_cart_outlined),
                label: const Text('Usar receta'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final base = widget.subOnly
        ? s.recipes.where((r) => r.isSub).toList()
        : s.recipes.where((r) => !r.isSub).toList();
    final collections = <String>[
      'Todas',
      ...base.map((r) => r.collection).toSet().toList()..sort(),
    ];
    final list = base.where((r) {
      if (collection != 'Todas' && r.collection != collection) return false;
      if (soloFavoritas && !s.favorites.contains(r.key)) return false;
      if (query.isNotEmpty &&
          !norm(r.name).contains(norm(query)) &&
          !norm(r.code).contains(norm(query))) {
        return false;
      }
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              pageTitle(
                widget.subOnly ? 'Subrecetas' : 'Recetas',
                widget.subOnly
                    ? '${base.length} subrecetas base SUB-G'
                    : '${base.length} recetas · colecciones separadas, sin mezclar',
              ),
              TextField(
                decoration: const InputDecoration(
                    hintText: 'Buscar receta o código…',
                    prefixIcon: Icon(Icons.search)),
                onChanged: (v) => setState(() => query = v),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    for (final c in collections) ...<Widget>[
                      ChoiceChip(
                        label: Text(c),
                        selected: collection == c,
                        showCheckmark: true,
                        onSelected: (_) => setState(() => collection = c),
                      ),
                      const SizedBox(width: 8),
                    ],
                    ChoiceChip(
                      label: const Text('★ Favoritas'),
                      selected: soloFavoritas,
                      showCheckmark: true,
                      onSelected: (v) => setState(() => soloFavoritas = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  OutlinedButton.icon(
                    onPressed: () => openWeb(context,
                        'receta ${query.isEmpty ? 'ficha técnica cocina profesional' : query} ingredientes preparación'),
                    icon: const Icon(Icons.travel_explore),
                    label: const Text('Buscar receta en web'),
                  ),
                  Text('${list.length} resultados',
                      style: const TextStyle(color: c4)),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: emptyBox('Sin recetas con ese filtro.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: list.length,
                  itemBuilder: (ctx, index) {
                    final r = list[index];
                    final fav = s.favorites.contains(r.key);
                    final pending = s.recipePending(r);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(r.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                            '${r.collection} · ${r.code} · ${r.rows.length} insumos · costo ${money(s.recipeCost(r))}'
                            '${pending > 0 ? ' · $pending en \$0' : ''}'),
                        isThreeLine: true,
                        trailing: Wrap(
                          spacing: 2,
                          children: <Widget>[
                            IconButton(
                              tooltip: fav ? 'Quitar favorita' : 'Favorita',
                              icon: Icon(
                                  fav ? Icons.star : Icons.star_border,
                                  color: c5),
                              onPressed: () => s.refresh(() {
                                if (fav) {
                                  s.favorites.remove(r.key);
                                } else {
                                  s.favorites.add(r.key);
                                }
                              }),
                            ),
                            IconButton(
                              tooltip: 'Buscar receta en web',
                              icon: const Icon(Icons.travel_explore),
                              onPressed: () => openWeb(context,
                                  'receta ${r.name} ingredientes preparación ficha técnica'),
                            ),
                            IconButton(
                              tooltip: 'Escalar / Usar receta',
                              icon: const Icon(Icons.scale_outlined),
                              onPressed: () => scaleDialog(r),
                            ),
                          ],
                        ),
                        onTap: () {
                          s.selectedRecipe = r;
                          s.go('ficha');
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Ficha Técnica completa
// ---------------------------------------------------------------------------
class FichaPage extends StatelessWidget {
  const FichaPage({super.key, required this.state});
  final _RootPageState state;

  Map<String, dynamic> extras(Recipe r) {
    final raw = state.fichaExtras[r.key];
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return <String, dynamic>{};
  }

  Future<void> editSection(
      BuildContext context, Recipe r, String label, String key) async {
    final s = state;
    final current = extras(r);
    final result = await formDialog(
      context,
      title: label,
      fields: <String>[label],
      initial: <String, String>{label: asText(current[key])},
    );
    if (result == null) return;
    s.refresh(() {
      final e = extras(r);
      e[key] = result[label];
      s.fichaExtras[r.key] = e;
    });
  }

  Future<void> editCosteo(BuildContext context, Recipe r) async {
    final s = state;
    final e = extras(r);
    final result = await formDialog(
      context,
      title: 'Costeo de la ficha',
      fields: const <String>[
        'Mano de obra minutos',
        'Mano de obra tarifa hora',
        'Overheads %',
        'Costos fijos por porción',
        'Vida útil',
        'PVP',
        'Porciones base',
      ],
      initial: <String, String>{
        'Mano de obra minutos': asText(e['moMinutos']),
        'Mano de obra tarifa hora': asText(e['moTarifa']),
        'Overheads %': asText(e['overheadPct']),
        'Costos fijos por porción': asText(e['fijos']),
        'Vida útil': asText(e['vidaUtil']),
        'PVP': asText(e['pvp']),
        'Porciones base':
            asText(e['porciones']).isEmpty ? '1' : asText(e['porciones']),
      },
    );
    if (result == null) return;
    s.refresh(() {
      final next = extras(r);
      next['moMinutos'] = result['Mano de obra minutos'];
      next['moTarifa'] = result['Mano de obra tarifa hora'];
      next['overheadPct'] = result['Overheads %'];
      next['fijos'] = result['Costos fijos por porción'];
      next['vidaUtil'] = result['Vida útil'];
      next['pvp'] = result['PVP'];
      next['porciones'] = result['Porciones base'];
      s.fichaExtras[r.key] = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = state;
    final r = s.selectedRecipe ??
        (s.recipes.isNotEmpty ? s.recipes.first : null);
    if (r == null) {
      return pagePad(<Widget>[emptyBox('Sin recetas cargadas.')]);
    }
    final e = extras(r);
    final direct = s.recipeCost(r);
    final pending = s.recipePending(r);
    final mo = asDouble(e['moMinutos']) / 60 * asDouble(e['moTarifa']);
    final overhead = direct * asDouble(e['overheadPct']) / 100;
    final fijos = asDouble(e['fijos']);
    final total = direct + mo + overhead + fijos;
    final pvp = asDouble(e['pvp']);
    final porciones = asDouble(e['porciones']) <= 0
        ? 1.0
        : asDouble(e['porciones']);

    // Nutrición por porción desde escandallo (qty kg/L -> x10 por 100 g/ml;
    // pieza usa peso de pieza si existe). Sin datos = pendiente, no inventado.
    var kcal = 0.0, protein = 0.0, carbs = 0.0, fat = 0.0;
    var sinNutricion = 0;
    for (final row in r.rows) {
      final ins = s.insumoByName[norm(row.insumo)];
      if (ins == null || !ins.nutrition.hasData) {
        sinNutricion++;
        continue;
      }
      final unit = norm(row.unit);
      double factor;
      if (unit.contains('pz') || unit.contains('pza') || unit == 'p') {
        factor = (ins.nutrition.pieceG ?? 0) * row.qty / 100;
      } else if (unit == 'g' || unit == 'gr' || unit == 'ml') {
        factor = row.qty / 100;
      } else {
        factor = row.qty * 10; // kg / lt
      }
      kcal += (ins.nutrition.calories ?? 0) * factor;
      protein += (ins.nutrition.protein ?? 0) * factor;
      carbs += (ins.nutrition.carbs ?? 0) * factor;
      fat += (ins.nutrition.fat ?? 0) * factor;
    }

    Widget section(String label, String key, IconData icon) {
      final value = asText(e[key]);
      return Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          leading: Icon(icon),
          title: Text(label,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(value.isEmpty ? 'Pendiente de captura' : value),
          isThreeLine: value.length > 60,
          trailing: const Icon(Icons.edit_outlined),
          onTap: () => editSection(context, r, label, key),
        ),
      );
    }

    return pagePad(<Widget>[
      pageTitle('Ficha Técnica', '${r.collection} · ${r.code}'),
      OutlinedButton.icon(
        onPressed: () => s.go(r.isSub ? 'subrecetas' : 'recetas'),
        icon: const Icon(Icons.swap_horiz),
        label: const Text('Cambiar receta'),
      ),
      const SizedBox(height: 14),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (asText(e['foto']).startsWith('http'))
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      asText(e['foto']),
                      height: 210,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => Container(
                        height: 120,
                        color: c2,
                        alignment: Alignment.center,
                        child: const Icon(Icons.image_not_supported_outlined,
                            size: 40, color: c4),
                      ),
                    ),
                  ),
                )
              else
                Container(
                  height: 130,
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                      color: c2, borderRadius: BorderRadius.circular(16)),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(Icons.restaurant_outlined, size: 42, color: c4),
                      SizedBox(height: 8),
                      Text('Foto del platillo pendiente',
                          style: TextStyle(color: c4)),
                    ],
                  ),
                ),
              Text(r.name,
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  pill(r.collection, dark: true),
                  pill(r.code),
                  pill('${qtyText(porciones)} porción base'),
                  pill('Costo directo ${money(direct)}'),
                  if (pending > 0) pill('$pending insumos en \$0'),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  OutlinedButton.icon(
                    onPressed: () =>
                        editSection(context, r, 'Foto del platillo (URL)', 'foto'),
                    icon: const Icon(Icons.photo_outlined),
                    label: const Text('Foto'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => openWeb(context,
                        'receta ${r.name} ingredientes preparación ficha técnica'),
                    icon: const Icon(Icons.travel_explore),
                    label: const Text('Buscar receta'),
                  ),
                  FilledButton.icon(
                    onPressed: () => s.go('escandallo'),
                    icon: const Icon(Icons.calculate_outlined),
                    label: const Text('Escandallo / Costeo'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      const Text('Escandallo',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: <Widget>[
              for (final row in r.rows)
                ListTile(
                  dense: true,
                  title: Text(row.insumo),
                  subtitle: Text(
                      '${qtyText(row.qty)} ${row.unit} · ${s.insumoByName[norm(row.insumo)] == null ? 'sin cruce en insumos' : '${money(s.insumoByName[norm(row.insumo)]!.price)}/${s.insumoByName[norm(row.insumo)]!.unit}'}'),
                  trailing: Text(money(s.rowCost(row)),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              const Divider(),
              ListTile(
                title: const Text('Costo directo de insumos',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                trailing: Text(money(direct),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      const Text('Costeo completo',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              barRow('Insumos', direct, total <= 0 ? 1 : total, money(direct)),
              barRow('Mano de obra', mo, total <= 0 ? 1 : total,
                  mo == 0 ? 'Pendiente' : money(mo)),
              barRow('Overheads', overhead, total <= 0 ? 1 : total,
                  overhead == 0 ? 'Pendiente' : money(overhead)),
              barRow('Costos fijos', fijos, total <= 0 ? 1 : total,
                  fijos == 0 ? 'Pendiente' : money(fijos)),
              const Divider(height: 26),
              Text('Costo total por porción: ${money(total / porciones)}',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(
                pvp <= 0
                    ? 'PVP pendiente de captura · Vida útil: ${asText(e['vidaUtil']).isEmpty ? 'pendiente' : asText(e['vidaUtil'])}'
                    : 'PVP ${money(pvp)} · Food cost ${(total / porciones / pvp * 100).toStringAsFixed(1)}% · Margen ${money(pvp - total / porciones)} · Vida útil: ${asText(e['vidaUtil']).isEmpty ? 'pendiente' : asText(e['vidaUtil'])}',
                style: const TextStyle(color: c4),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => editCosteo(context, r),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Capturar costeo / PVP'),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      const Text('Nutrición por porción',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: sinNutricion == r.rows.length
              ? const Text(
                  'Nutrición pendiente: ningún insumo de esta ficha tiene etiqueta capturada todavía.')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        pill('${qtyText(kcal / porciones)} kcal', dark: true),
                        pill('Proteína ${qtyText(protein / porciones)} g'),
                        pill('Carbohidratos ${qtyText(carbs / porciones)} g'),
                        pill('Grasa ${qtyText(fat / porciones)} g'),
                      ],
                    ),
                    if (sinNutricion > 0) ...<Widget>[
                      const SizedBox(height: 10),
                      Text(
                          '$sinNutricion insumos sin nutrición; el cálculo es parcial.',
                          style: const TextStyle(color: c4)),
                    ],
                  ],
                ),
        ),
      ),
      const SizedBox(height: 16),
      const Text('Procedimiento y servicio',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      section('Procedimiento', 'procedimiento', Icons.list_alt_outlined),
      section('Equipo y utensilios', 'equipo', Icons.kitchen_outlined),
      section('Puntos críticos de control', 'puntosCriticos',
          Icons.warning_amber_outlined),
      section('Conservación', 'conservacion', Icons.ac_unit_outlined),
      section('Alérgenos', 'alergenos', Icons.health_and_safety_outlined),
      section('Montaje y presentación', 'montaje', Icons.restaurant_outlined),
      section('Notas', 'notas', Icons.note_outlined),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Escandallo / Costeo
// ---------------------------------------------------------------------------
class EscandalloPage extends StatefulWidget {
  const EscandalloPage({super.key, required this.state});
  final _RootPageState state;
  @override
  State<EscandalloPage> createState() => _EscandalloPageState();
}

class _EscandalloPageState extends State<EscandalloPage> {
  String query = '';
  final TextEditingController foodCostTarget =
      TextEditingController(text: '30');

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final r = s.selectedRecipe ??
        (s.recipes.isNotEmpty ? s.recipes.first : null);
    final matches = query.isEmpty
        ? <Recipe>[]
        : s.recipes
            .where((x) =>
                norm(x.name).contains(norm(query)) ||
                norm(x.code).contains(norm(query)))
            .take(10)
            .toList();
    final direct = r == null ? 0.0 : s.recipeCost(r);
    final target = asDouble(foodCostTarget.text);
    final suggested = target > 0 ? direct / (target / 100) : 0.0;

    return pagePad(<Widget>[
      pageTitle('Escandallo / Costeo',
          'Costo directo por insumo; editar un insumo recalcula todas las recetas.'),
      TextField(
        decoration: const InputDecoration(
            hintText: 'Buscar receta para costear…',
            prefixIcon: Icon(Icons.search)),
        onChanged: (v) => setState(() => query = v),
      ),
      if (matches.isNotEmpty) ...<Widget>[
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: <Widget>[
              for (final m in matches)
                ListTile(
                  title: Text(m.name),
                  subtitle: Text('${m.collection} · ${m.code}'),
                  trailing: Text(money(s.recipeCost(m))),
                  onTap: () => setState(() {
                    s.selectedRecipe = m;
                    query = '';
                  }),
                ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 16),
      if (r != null) ...<Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(r.name,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800)),
                Text('${r.collection} · ${r.code}',
                    style: const TextStyle(color: c4)),
                const SizedBox(height: 12),
                for (final row in r.rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(row.insumo),
                              Text(
                                  '${qtyText(row.qty)} ${row.unit} · ${s.insumoByName[norm(row.insumo)] == null ? 'sin cruce' : money(s.insumoByName[norm(row.insumo)]!.price)}',
                                  style: const TextStyle(
                                      color: c4, fontSize: 13)),
                            ],
                          ),
                        ),
                        Text(money(s.rowCost(row)),
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                const Divider(height: 26),
                Row(
                  children: <Widget>[
                    const Expanded(
                        child: Text('Costo directo total',
                            style: TextStyle(fontWeight: FontWeight.w800))),
                    Text(money(direct),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                  ],
                ),
                if (s.recipePending(r) > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                        '${s.recipePending(r)} insumos en \$0 o sin cruce: el costo es parcial.',
                        style: const TextStyle(color: c4)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('Precio sugerido por food cost',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                TextField(
                  controller: foodCostTarget,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                      labelText: 'Food cost objetivo %',
                      suffixText: '%'),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Text(
                    target > 0
                        ? 'PVP sugerido: ${money(suggested)}'
                        : 'Escribe un porcentaje mayor a 0.',
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => s.go('ficha'),
                  icon: const Icon(Icons.description_outlined),
                  label: const Text('Abrir Ficha Técnica'),
                ),
              ],
            ),
          ),
        ),
      ],
    ]);
  }
}

// ---------------------------------------------------------------------------
// Reporte de costo Aromas Duraznos
// Memoria: 304 platillos, 2 ya guardadas, 302 no guardadas.
// La lista nominal no viene en data.json: se captura/pega aquí y se persiste.
// ---------------------------------------------------------------------------
class ReporteCostoPage extends StatelessWidget {
  const ReporteCostoPage({super.key, required this.state});
  final _RootPageState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    final guardadas =
        s.aromas.where((a) => a['guardada'] == true).length;
    final seleccionadas =
        s.aromas.where((a) => a['seleccionada'] == true).toList();
    return pagePad(<Widget>[
      pageTitle('Reporte de costo',
          'Formato mensual Aromas Duraznos · marca guardadas y busca las que faltan.'),
      LayoutBuilder(
        builder: (ctx, constraints) {
          final cols = constraints.maxWidth > 720 ? 3 : 1;
          final w = (constraints.maxWidth - (cols - 1) * 12) / cols;
          final cards = <Widget>[
            statCard('Platillos del reporte', '304',
                'Total del PDF Aromas Duraznos'),
            statCard('Ya guardadas', '2',
                '${guardadas > 0 ? '+$guardadas marcadas aquí' : 'Según el último cruce'}'),
            statCard('No guardadas', '302',
                '${seleccionadas.length} seleccionadas para buscar'),
          ];
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children:
                cards.map((c) => SizedBox(width: w, child: c)).toList(),
          );
        },
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Platillos capturados en este dispositivo',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text(
                  'La lista nominal del PDF no viene dentro de los datos del APK. Pega o captura los platillos, marca ya guardada / no guardada y selecciona las no guardadas para buscarlas en web.',
                  style: TextStyle(color: c4)),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: () async {
                      final r = await formDialog(
                        context,
                        title: 'Pegar platillos del reporte',
                        fields: const <String>['Platillos, uno por línea'],
                      );
                      if (r == null) return;
                      final lines = r['Platillos, uno por línea']!
                          .split('\n')
                          .map((e) => e.trim())
                          .where((e) => e.isNotEmpty)
                          .toList();
                      var added = 0;
                      s.refresh(() {
                        for (final line in lines) {
                          final exists = s.aromas.any((a) =>
                              norm(asText(a['name'])) == norm(line));
                          final inRecipes = s.recipes.any(
                              (rec) => norm(rec.name) == norm(line));
                          if (!exists) {
                            s.aromas.add(<String, dynamic>{
                              'name': line,
                              'guardada': inRecipes,
                              'seleccionada': !inRecipes,
                            });
                            added++;
                          }
                        }
                      });
                      if (context.mounted) {
                        snack(context,
                            '$added platillos agregados; los que ya existen en Recetas quedaron como guardadas.');
                      }
                    },
                    icon: const Icon(Icons.content_paste),
                    label: const Text('Pegar lista del PDF'),
                  ),
                  OutlinedButton.icon(
                    onPressed: seleccionadas.isEmpty
                        ? null
                        : () async {
                            final text = seleccionadas
                                .map((a) => asText(a['name']))
                                .join('\n');
                            await Clipboard.setData(
                                ClipboardData(text: text));
                            if (context.mounted) {
                              snack(context,
                                  '${seleccionadas.length} platillos copiados para buscar.');
                            }
                          },
                    icon: const Icon(Icons.copy_outlined),
                    label: const Text('Copiar seleccionadas'),
                  ),
                  OutlinedButton.icon(
                    onPressed: seleccionadas.isEmpty
                        ? null
                        : () => openWeb(context,
                            'receta ${asText(seleccionadas.first['name'])} ingredientes preparación'),
                    icon: const Icon(Icons.travel_explore),
                    label: const Text('Buscar primera en web'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      if (s.aromas.isEmpty)
        emptyBox(
            'Aún no capturas la lista nominal. Conteos del reporte: 304 platillos, 2 ya guardadas, 302 no guardadas.'),
      for (final a in s.aromas)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: CheckboxListTile(
            value: a['seleccionada'] == true,
            activeColor: c5,
            checkColor: c1,
            onChanged: a['guardada'] == true
                ? null
                : (v) => s.refresh(() => a['seleccionada'] = v ?? false),
            title: Text(asText(a['name']),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(a['guardada'] == true
                ? 'Ya guardada'
                : 'No guardada · selecciona para buscar en web'),
            secondary: Wrap(
              spacing: 2,
              children: <Widget>[
                IconButton(
                  tooltip: a['guardada'] == true
                      ? 'Marcar no guardada'
                      : 'Marcar ya guardada',
                  icon: Icon(a['guardada'] == true
                      ? Icons.bookmark
                      : Icons.bookmark_border),
                  onPressed: () => s.refresh(() {
                    a['guardada'] = a['guardada'] != true;
                    if (a['guardada'] == true) a['seleccionada'] = false;
                  }),
                ),
                IconButton(
                  tooltip: 'Buscar en web',
                  icon: const Icon(Icons.travel_explore),
                  onPressed: () => openWeb(context,
                      'receta ${asText(a['name'])} ingredientes preparación ficha técnica'),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => s.refresh(() => s.aromas.remove(a)),
                ),
              ],
            ),
          ),
        ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Producción
// ---------------------------------------------------------------------------
class ProduccionPage extends StatefulWidget {
  const ProduccionPage({super.key, required this.state});
  final _RootPageState state;
  @override
  State<ProduccionPage> createState() => _ProduccionPageState();
}

class _ProduccionPageState extends State<ProduccionPage> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final matches = query.isEmpty
        ? <Recipe>[]
        : s.recipes
            .where((r) => norm(r.name).contains(norm(query)))
            .take(10)
            .toList();
    return pagePad(<Widget>[
      pageTitle('Producción',
          'Órdenes de producción con cantidades escaladas e ingredientes.'),
      TextField(
        decoration: const InputDecoration(
            hintText: 'Buscar receta para producir…',
            prefixIcon: Icon(Icons.search)),
        onChanged: (v) => setState(() => query = v),
      ),
      if (matches.isNotEmpty) ...<Widget>[
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: <Widget>[
              for (final r in matches)
                ListTile(
                  title: Text(r.name),
                  subtitle: Text('${r.collection} · ${r.code}'),
                  trailing: const Icon(Icons.add_circle_outline),
                  onTap: () async {
                    final form = await formDialog(
                      context,
                      title: 'Orden de producción',
                      fields: const <String>[
                        'Personas / porciones',
                        'Fecha',
                        'Responsable',
                        'Notas'
                      ],
                      initial: const <String, String>{
                        'Personas / porciones': '1'
                      },
                      saveLabel: 'Crear orden',
                    );
                    if (form == null) return;
                    final pax = asDouble(form['Personas / porciones']);
                    s.refresh(() => s.produccion.insert(0, <String, dynamic>{
                          'recipe': r.name,
                          'code': r.code,
                          'collection': r.collection,
                          'pax': pax <= 0 ? 1 : pax,
                          'fecha': form['Fecha'],
                          'responsable': form['Responsable'],
                          'notas': form['Notas'],
                          'estado': 'Pendiente',
                          'costo': s.recipeCost(r) * (pax <= 0 ? 1 : pax),
                        }));
                    setState(() => query = '');
                  },
                ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 16),
      if (s.produccion.isEmpty)
        emptyBox('Sin órdenes de producción. Busca una receta para crear la primera.'),
      for (final o in s.produccion)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(asText(o['recipe']),
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16)),
                    ),
                    pill(asText(o['estado']),
                        dark: asText(o['estado']) == 'En producción'),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                    '${qtyText(asDouble(o['pax']))} porciones · costo estimado ${money(asDouble(o['costo']))}'
                    '${asText(o['fecha']).isEmpty ? '' : ' · ${asText(o['fecha'])}'}'
                    '${asText(o['responsable']).isEmpty ? '' : ' · ${asText(o['responsable'])}'}',
                    style: const TextStyle(color: c4)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final estado in const <String>[
                      'Pendiente',
                      'En producción',
                      'Terminado'
                    ])
                      ChoiceChip(
                        label: Text(estado),
                        selected: asText(o['estado']) == estado,
                        showCheckmark: true,
                        onSelected: (_) =>
                            s.refresh(() => o['estado'] = estado),
                      ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () =>
                          s.refresh(() => s.produccion.remove(o)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// POS: mesas, cuentas y cobro -> Cocina KDS + Caja
// ---------------------------------------------------------------------------
class PosPage extends StatefulWidget {
  const PosPage({super.key, required this.state});
  final _RootPageState state;
  @override
  State<PosPage> createState() => _PosPageState();
}

class _PosPageState extends State<PosPage> {
  int mesa = 1;
  String query = '';

  List<Map<String, dynamic>> get cuenta =>
      widget.state.mesas.putIfAbsent(mesa, () => <Map<String, dynamic>>[]);

  double get total => cuenta.fold<double>(
      0, (sum, i) => sum + asDouble(i['precio']) * asDouble(i['qty']));

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final matches = query.isEmpty
        ? s.recipes.where((r) => !r.isSub).take(12).toList()
        : s.recipes
            .where((r) => !r.isSub && norm(r.name).contains(norm(query)))
            .take(20)
            .toList();
    return pagePad(<Widget>[
      pageTitle('POS', 'Mesas, cuentas y cobro. Al cobrar se manda a Cocina y Caja.'),
      const Text('Mesas',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: <Widget>[
          for (var n = 1; n <= 12; n++)
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => setState(() => mesa = n),
              child: Container(
                width: 92,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: mesa == n ? c5 : c1,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c3),
                ),
                child: Column(
                  children: <Widget>[
                    Icon(Icons.table_restaurant_outlined,
                        color: mesa == n ? c1 : c5),
                    const SizedBox(height: 6),
                    Text('Mesa $n',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: mesa == n ? c1 : c5)),
                    Text(
                      (s.mesas[n] ?? <Map<String, dynamic>>[]).isEmpty
                          ? 'Libre'
                          : '${(s.mesas[n]!).length} productos',
                      style: TextStyle(
                          fontSize: 12, color: mesa == n ? c3 : c4),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 18),
      Text('Agregar a Mesa $mesa',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      TextField(
        decoration: const InputDecoration(
            hintText: 'Buscar platillo…', prefixIcon: Icon(Icons.search)),
        onChanged: (v) => setState(() => query = v),
      ),
      const SizedBox(height: 10),
      Card(
        child: Column(
          children: <Widget>[
            for (final r in matches)
              ListTile(
                title: Text(r.name),
                subtitle: Text(
                    '${r.collection} · costo ${money(s.recipeCost(r))}'),
                trailing: const Icon(Icons.add_circle_outline),
                onTap: () async {
                  final extras = s.fichaExtras[r.key];
                  var precio = 0.0;
                  if (extras is Map) precio = asDouble(extras['pvp']);
                  if (precio <= 0) {
                    final form = await formDialog(
                      context,
                      title: 'Precio de venta',
                      fields: const <String>['PVP'],
                      initial: <String, String>{
                        'PVP': qtyText(s.recipeCost(r))
                      },
                      saveLabel: 'Agregar',
                    );
                    if (form == null) return;
                    precio = asDouble(form['PVP']);
                  }
                  s.refresh(() {
                    final existing = cuenta.indexWhere(
                        (i) => asText(i['name']) == r.name);
                    if (existing >= 0) {
                      cuenta[existing]['qty'] =
                          asDouble(cuenta[existing]['qty']) + 1;
                    } else {
                      cuenta.add(<String, dynamic>{
                        'name': r.name,
                        'qty': 1,
                        'precio': precio,
                      });
                    }
                  });
                },
              ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      Text('Cuenta · Mesa $mesa',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      if (cuenta.isEmpty)
        emptyBox('Cuenta vacía. Agrega platillos desde la lista.')
      else
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: <Widget>[
                for (final item in cuenta)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(asText(item['name'])),
                    subtitle: Text(
                        '${qtyText(asDouble(item['qty']))} × ${money(asDouble(item['precio']))}'),
                    trailing: Wrap(
                      spacing: 2,
                      children: <Widget>[
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () => s.refresh(() {
                            final q = asDouble(item['qty']) - 1;
                            if (q <= 0) {
                              cuenta.remove(item);
                            } else {
                              item['qty'] = q;
                            }
                          }),
                        ),
                        Text(
                            money(asDouble(item['precio']) *
                                asDouble(item['qty'])),
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => s.refresh(() =>
                              item['qty'] = asDouble(item['qty']) + 1),
                        ),
                      ],
                    ),
                  ),
                const Divider(height: 26),
                Row(
                  children: <Widget>[
                    const Expanded(
                        child: Text('Total',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800))),
                    Text(money(total),
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    FilledButton.icon(
                      onPressed: () {
                        final items = cuenta
                            .map((i) =>
                                '${qtyText(asDouble(i['qty']))}× ${asText(i['name'])}')
                            .join(', ');
                        s.refresh(() {
                          s.kds.insert(0, <String, dynamic>{
                            'mesa': mesa,
                            'items': items,
                            'estado': 'Pendiente',
                            'hora':
                                '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                          });
                        });
                        snack(context, 'Comanda enviada a Cocina · KDS.');
                      },
                      icon: const Icon(Icons.soup_kitchen_outlined),
                      label: const Text('Enviar a cocina'),
                    ),
                    FilledButton.icon(
                      onPressed: () async {
                        final form = await formDialog(
                          context,
                          title: 'Cobrar Mesa $mesa',
                          fields: const <String>[
                            'Método de pago',
                            'Recibido',
                            'Propina'
                          ],
                          initial: <String, String>{
                            'Método de pago': 'Efectivo',
                            'Recibido': qtyText(total),
                            'Propina': '0',
                          },
                          saveLabel: 'Cobrar',
                        );
                        if (form == null) return;
                        final recibido = asDouble(form['Recibido']);
                        final propina = asDouble(form['Propina']);
                        s.refresh(() {
                          s.cajaMovs.insert(0, <String, dynamic>{
                            'tipo': 'venta',
                            'concepto': 'Mesa $mesa',
                            'metodo': form['Método de pago'],
                            'monto': total + propina,
                            'fecha':
                                DateTime.now().toIso8601String().substring(0, 16),
                          });
                          s.mesas[mesa] = <Map<String, dynamic>>[];
                        });
                        if (context.mounted) {
                          snack(context,
                              'Cobrado ${money(total + propina)} · cambio ${money((recibido - total - propina).clamp(0, double.infinity))}');
                        }
                      },
                      icon: const Icon(Icons.payments_outlined),
                      label: const Text('Cobrar'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () =>
                          s.refresh(() => s.mesas[mesa] = <Map<String, dynamic>>[]),
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('Cancelar cuenta'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Cocina KDS
// ---------------------------------------------------------------------------
class CocinaPage extends StatelessWidget {
  const CocinaPage({super.key, required this.state});
  final _RootPageState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    return pagePad(<Widget>[
      pageTitle('Cocina · KDS', 'Comandas enviadas desde POS.'),
      if (s.kds.isEmpty)
        emptyBox('Sin comandas. Envía una desde POS con “Enviar a cocina”.'),
      for (final ticket in s.kds)
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text('Mesa ${asText(ticket['mesa'])}',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                    ),
                    pill(asText(ticket['hora'])),
                    const SizedBox(width: 8),
                    pill(asText(ticket['estado']),
                        dark: asText(ticket['estado']) != 'Listo'),
                  ],
                ),
                const SizedBox(height: 10),
                Text(asText(ticket['items']),
                    style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final estado in const <String>[
                      'Pendiente',
                      'En preparación',
                      'Listo'
                    ])
                      ChoiceChip(
                        label: Text(estado),
                        selected: asText(ticket['estado']) == estado,
                        showCheckmark: true,
                        onSelected: (_) =>
                            s.refresh(() => ticket['estado'] = estado),
                      ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => s.refresh(() => s.kds.remove(ticket)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Caja
// ---------------------------------------------------------------------------
class CajaPage extends StatelessWidget {
  const CajaPage({super.key, required this.state});
  final _RootPageState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    final ventas = s.cajaMovs
        .where((m) => asText(m['tipo']) == 'venta')
        .fold<double>(0, (sum, m) => sum + asDouble(m['monto']));
    final gastos = s.cajaMovs
        .where((m) => asText(m['tipo']) == 'gasto')
        .fold<double>(0, (sum, m) => sum + asDouble(m['monto']));
    return pagePad(<Widget>[
      pageTitle('Caja', 'Ventas del POS, gastos y corte.'),
      LayoutBuilder(
        builder: (ctx, constraints) {
          final cols = constraints.maxWidth > 720 ? 3 : 1;
          final w = (constraints.maxWidth - (cols - 1) * 12) / cols;
          final cards = <Widget>[
            statCard('Ventas', money(ventas),
                '${s.cajaMovs.where((m) => asText(m['tipo']) == 'venta').length} cobros'),
            statCard('Gastos', money(gastos),
                '${s.cajaMovs.where((m) => asText(m['tipo']) == 'gasto').length} salidas'),
            statCard('Corte', money(ventas - gastos), 'Ventas menos gastos'),
          ];
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children:
                cards.map((c) => SizedBox(width: w, child: c)).toList(),
          );
        },
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: <Widget>[
          FilledButton.icon(
            onPressed: () async {
              final r = await formDialog(
                context,
                title: 'Registrar gasto',
                fields: const <String>['Concepto', 'Monto', 'Método'],
                initial: const <String, String>{'Método': 'Efectivo'},
              );
              if (r == null || r['Concepto']!.isEmpty) return;
              s.refresh(() => s.cajaMovs.insert(0, <String, dynamic>{
                    'tipo': 'gasto',
                    'concepto': r['Concepto'],
                    'metodo': r['Método'],
                    'monto': asDouble(r['Monto']),
                    'fecha':
                        DateTime.now().toIso8601String().substring(0, 16),
                  }));
            },
            icon: const Icon(Icons.money_off_outlined),
            label: const Text('Registrar gasto'),
          ),
          OutlinedButton.icon(
            onPressed: () => s.go('pos'),
            icon: const Icon(Icons.point_of_sale),
            label: const Text('Ir a POS'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      if (s.cajaMovs.isEmpty)
        emptyBox('Sin movimientos. Cobra una mesa en POS o registra un gasto.'),
      for (final m in s.cajaMovs)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: Icon(asText(m['tipo']) == 'venta'
                ? Icons.trending_up
                : Icons.trending_down),
            title: Text(asText(m['concepto']),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle:
                Text('${asText(m['metodo'])} · ${asText(m['fecha'])}'),
            trailing: Text(
              '${asText(m['tipo']) == 'venta' ? '+' : '-'}${money(asDouble(m['monto']))}',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Mermas
// ---------------------------------------------------------------------------
class MermasPage extends StatelessWidget {
  const MermasPage({super.key, required this.state});
  final _RootPageState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    final total = s.mermas.fold<double>(0, (sum, m) {
      final ins = s.insumoByName[norm(asText(m['insumo']))];
      return sum + asDouble(m['qty']) * (ins?.price ?? 0);
    });
    return pagePad(<Widget>[
      pageTitle('Mermas',
          '${s.mermas.length} registros · costo estimado ${money(total)}'),
      FilledButton.icon(
        onPressed: () async {
          final r = await formDialog(
            context,
            title: 'Registrar merma',
            fields: const <String>[
              'Insumo',
              'Cantidad',
              'Unidad',
              'Motivo',
              'Responsable'
            ],
          );
          if (r == null || r['Insumo']!.isEmpty) return;
          s.refresh(() => s.mermas.insert(0, <String, dynamic>{
                'insumo': r['Insumo'],
                'qty': asDouble(r['Cantidad']),
                'unit': r['Unidad'],
                'motivo': r['Motivo'],
                'responsable': r['Responsable'],
                'fecha': DateTime.now().toIso8601String().substring(0, 10),
              }));
          final ins = s.insumoByName[norm(r['Insumo']!)];
          if (ins != null) {
            s.refresh(() {
              ins.stock =
                  (ins.stock - asDouble(r['Cantidad'])).clamp(0, double.infinity);
            });
            await s.markEdited(ins);
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Registrar merma'),
      ),
      const SizedBox(height: 16),
      if (s.mermas.isEmpty)
        emptyBox('Sin mermas registradas.'),
      for (final m in s.mermas)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: const Icon(Icons.delete_sweep_outlined),
            title: Text(asText(m['insumo']),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(
                '${qtyText(asDouble(m['qty']))} ${asText(m['unit'])} · ${asText(m['motivo'])} · ${asText(m['fecha'])}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => s.refresh(() => s.mermas.remove(m)),
            ),
          ),
        ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Eventos y Banquetes: cotización + Cargar PDF desde galería
// ---------------------------------------------------------------------------
class EventosPage extends StatelessWidget {
  const EventosPage({super.key, required this.state});
  final _RootPageState state;

  Future<void> persistExtraEvents(_RootPageState s) async {
    // Los eventos base vienen de data.json (7). Los creados aquí se guardan
    // completos; al cargar se agregan sin duplicar los base por nombre+fecha.
    final baseKeys = <String>{
      'Canapés|2026-12-03',
      'Degustación de boda|2026-12-07',
      'Cena de fin de año Televisa|2026-12-08',
      'Finger food|2026-12-16',
      'Gia & finger food saucony césar coronado|2026-12-16',
      'Cena de empresa|2026-12-18',
      'Cumpleaños de la abuela|2026-12-19',
    };
    final extra = s.events
        .where((e) => !baseKeys.contains('${e.name}|${e.date}'))
        .map((e) => e.toJson())
        .toList();
    await s.prefs?.setString('cb_extra_events', jsonEncode(extra));
  }

  Future<void> eventForm(BuildContext context,
      {CBEvent? existing, String prefillMenu = ''}) async {
    final s = state;
    final e = existing ?? CBEvent(name: '');
    final r = await formDialog(
      context,
      title: existing == null ? 'Nuevo evento / cotización' : 'Editar evento',
      fields: const <String>[
        'Evento',
        'Cliente',
        'Fecha (AAAA-MM-DD)',
        'Hora',
        'Lugar',
        'Pax',
        'Estado',
        'Menú',
        'Monto cotizado',
      ],
      initial: <String, String>{
        'Evento': e.name,
        'Cliente': e.client,
        'Fecha (AAAA-MM-DD)': e.date,
        'Hora': e.time,
        'Lugar': e.place,
        'Pax': e.pax == 0 ? '' : '${e.pax}',
        'Estado': e.status,
        'Menú': prefillMenu.isNotEmpty ? prefillMenu : e.menu,
        'Monto cotizado': e.amount == 0 ? '' : qtyText(e.amount),
      },
      saveLabel: existing == null ? 'Crear evento' : 'Guardar cambios',
    );
    if (r == null || r['Evento']!.isEmpty) return;
    final duplicate = s.events.any((x) =>
        !identical(x, existing) &&
        norm(x.name) == norm(r['Evento']!) &&
        x.date == r['Fecha (AAAA-MM-DD)']);
    if (duplicate) {
      if (context.mounted) {
        snack(context, 'Ese evento ya existe en esa fecha; no se duplicó.');
      }
      return;
    }
    s.refresh(() {
      e.name = r['Evento']!;
      e.client = r['Cliente']!;
      e.date = r['Fecha (AAAA-MM-DD)']!;
      e.time = r['Hora']!;
      e.place = r['Lugar']!;
      e.pax = asDouble(r['Pax']).toInt();
      e.status = r['Estado']!.isEmpty ? 'cotizacion' : r['Estado']!;
      e.menu = r['Menú']!;
      e.amount = asDouble(r['Monto cotizado']);
      if (existing == null) s.events.add(e);
      s.events.sort((a, b) => a.date.compareTo(b.date));
    });
    await persistExtraEvents(s);
  }

  @override
  Widget build(BuildContext context) {
    final s = state;
    final sorted = List<CBEvent>.from(s.events)
      ..sort((a, b) => a.date.compareTo(b.date));
    return pagePad(<Widget>[
      pageTitle('Eventos y Banquetes',
          '${s.events.length} eventos · cotiza, confirma y carga la orden.'),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: <Widget>[
          FilledButton.icon(
            onPressed: () => eventForm(context),
            icon: const Icon(Icons.add),
            label: const Text('Nuevo evento / cotización'),
          ),
          OutlinedButton.icon(
            onPressed: () async {
              // Cargar PDF desde galería: en el APK se captura la orden del
              // PDF pegando su texto y se revisa antes de crear el evento,
              // para no depender del selector de archivos del teléfono.
              final r = await formDialog(
                context,
                title: 'Cargar PDF desde galería',
                fields: const <String>[
                  'Texto de la orden / PDF',
                ],
                saveLabel: 'Revisar y crear evento',
              );
              if (r == null || !context.mounted) return;
              await eventForm(context,
                  prefillMenu: r['Texto de la orden / PDF']!);
            },
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('Cargar PDF desde galería'),
          ),
          OutlinedButton.icon(
            onPressed: () => s.go('calendario'),
            icon: const Icon(Icons.calendar_month_outlined),
            label: const Text('Ver calendario'),
          ),
        ],
      ),
      const SizedBox(height: 8),
      const Text(
          'Para el PDF: ábrelo en tu galería/archivos, copia el texto de la orden y pégalo en “Cargar PDF desde galería”. Revisas cliente, fecha, hora, pax, lugar y menú antes de guardar; no se duplica un evento existente.',
          style: TextStyle(color: c4, fontSize: 13)),
      const SizedBox(height: 16),
      if (sorted.isEmpty) emptyBox('Sin eventos capturados.'),
      for (final e in sorted)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: const Icon(Icons.event_outlined),
            title: Text(e.name,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(
              '${e.date}${e.time.isEmpty ? '' : ' · ${e.time}'} · ${e.pax} pax · ${e.status}'
              '${e.client.isEmpty ? '' : '\n${e.client}'}'
              '${e.place.isEmpty ? '' : ' · ${e.place}'}'
              '${e.amount > 0 ? '\nCotizado ${money(e.amount)} · ${e.pax > 0 ? '${money(e.amount / e.pax)} por persona' : ''}' : ''}'
              '${e.menu.isEmpty ? '' : '\n${e.menu}'}',
            ),
            isThreeLine: true,
            trailing: Wrap(
              spacing: 2,
              children: <Widget>[
                IconButton(
                  tooltip: 'Cotizar / editar',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => eventForm(context, existing: e),
                ),
                IconButton(
                  tooltip: 'Copiar cotización',
                  icon: const Icon(Icons.copy_outlined),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(
                        text:
                            'Cotización · ${e.name}\nCliente: ${e.client}\nFecha: ${e.date} ${e.time}\nLugar: ${e.place}\nPax: ${e.pax}\nMenú: ${e.menu}\nTotal: ${money(e.amount)}'));
                    if (context.mounted) {
                      snack(context, 'Cotización copiada.');
                    }
                  },
                ),
              ],
            ),
            onTap: () => eventForm(context, existing: e),
          ),
        ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// CRUD genérico persistente: Reservaciones, Clientes
// ---------------------------------------------------------------------------
class GenericCrudPage extends StatelessWidget {
  const GenericCrudPage({
    super.key,
    required this.state,
    required this.title,
    required this.store,
    required this.fields,
    required this.emptyText,
  });
  final _RootPageState state;
  final String title;
  final List<Map<String, dynamic>> Function() store;
  final List<String> fields;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final s = state;
    final items = store();
    return pagePad(<Widget>[
      pageTitle(title, '${items.length} registros guardados en el dispositivo.'),
      FilledButton.icon(
        onPressed: () async {
          final r = await formDialog(context,
              title: 'Nuevo · $title', fields: fields);
          if (r == null || r[fields.first]!.isEmpty) return;
          s.refresh(() => items.insert(0, <String, dynamic>{
                for (final f in fields) f: r[f],
              }));
        },
        icon: const Icon(Icons.add),
        label: Text('Agregar a $title'),
      ),
      const SizedBox(height: 16),
      if (items.isEmpty) emptyBox(emptyText),
      for (final item in items)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text(asText(item[fields.first]),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(fields
                .skip(1)
                .map((f) => asText(item[f]))
                .where((e) => e.isNotEmpty)
                .join(' · ')),
            trailing: Wrap(
              spacing: 2,
              children: <Widget>[
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () async {
                    final r = await formDialog(
                      context,
                      title: 'Editar · $title',
                      fields: fields,
                      initial: <String, String>{
                        for (final f in fields) f: asText(item[f])
                      },
                    );
                    if (r == null) return;
                    s.refresh(() {
                      for (final f in fields) {
                        item[f] = r[f];
                      }
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => s.refresh(() => items.remove(item)),
                ),
              ],
            ),
          ),
        ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Calendario: eventos + reservaciones por mes
// ---------------------------------------------------------------------------
class CalendarioPage extends StatefulWidget {
  const CalendarioPage({super.key, required this.state});
  final _RootPageState state;
  @override
  State<CalendarioPage> createState() => _CalendarioPageState();
}

class _CalendarioPageState extends State<CalendarioPage> {
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? selected;

  String iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    const monthNames = <String>[
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final startOffset = first.weekday - 1; // lunes = 0
    final cells = startOffset + daysInMonth;
    final rows = (cells / 7).ceil();
    final eventDates = s.events.map((e) => e.date).toSet();
    final reservaDates =
        s.reservaciones.map((r) => asText(r['Fecha'])).toSet();
    final sel = selected ?? DateTime.now();
    final dayEvents = s.events.where((e) => e.date == iso(sel)).toList();
    final dayReservas = s.reservaciones
        .where((r) => asText(r['Fecha']) == iso(sel))
        .toList();

    return pagePad(<Widget>[
      pageTitle('Calendario', 'Eventos y reservaciones por día.'),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => setState(() =>
                        month = DateTime(month.year, month.month - 1)),
                  ),
                  Expanded(
                    child: Text(
                        '${monthNames[month.month - 1]} ${month.year}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => setState(() =>
                        month = DateTime(month.year, month.month + 1)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: const <String>['L', 'M', 'M', 'J', 'V', 'S', 'D']
                    .map((d) => Expanded(
                          child: Text(d,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: c4, fontWeight: FontWeight.w700)),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 6),
              for (var row = 0; row < rows; row++)
                Row(
                  children: <Widget>[
                    for (var col = 0; col < 7; col++)
                      Expanded(
                        child: Builder(
                          builder: (ctx) {
                            final dayNum = row * 7 + col - startOffset + 1;
                            if (dayNum < 1 || dayNum > daysInMonth) {
                              return const SizedBox(height: 46);
                            }
                            final date =
                                DateTime(month.year, month.month, dayNum);
                            final hasEvent =
                                eventDates.contains(iso(date)) ||
                                    reservaDates.contains(iso(date));
                            final isSel = iso(sel) == iso(date);
                            return InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => setState(() => selected = date),
                              child: Container(
                                height: 46,
                                margin: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: isSel ? c5 : c1,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: c3),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Text('$dayNum',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: isSel ? c1 : c5)),
                                    if (hasEvent)
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: isSel ? c1 : c5,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Text('Día ${iso(sel)}',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      if (dayEvents.isEmpty && dayReservas.isEmpty)
        emptyBox('Sin eventos ni reservaciones ese día.'),
      for (final e in dayEvents)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: const Icon(Icons.event_outlined),
            title: Text(e.name,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${e.pax} pax · ${e.status} · ${e.client}'),
            onTap: () => s.go('eventos'),
          ),
        ),
      for (final r in dayReservas)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: const Icon(Icons.bookmark_outline),
            title: Text(asText(r['Cliente']),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(
                '${asText(r['Hora'])} · ${asText(r['Pax'])} pax · Mesa ${asText(r['Mesa'])}'),
            onTap: () => s.go('reservaciones'),
          ),
        ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Personal / usuarios
// ---------------------------------------------------------------------------
class PersonalPage extends StatelessWidget {
  const PersonalPage({super.key, required this.state});
  final _RootPageState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    return pagePad(<Widget>[
      pageTitle('Personal', 'Usuarios de turno y equipo capturado.'),
      const Text('Usuarios de la app',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      for (final u in kUsers)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: Icon(u.icon),
            title: Text(u.name,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('Rol ${u.role} · PIN 1234'),
            trailing: s.user!.name == u.name
                ? pill('En turno', dark: true)
                : null,
          ),
        ),
      const SizedBox(height: 16),
      Row(
        children: <Widget>[
          const Expanded(
            child: Text('Equipo',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ),
          FilledButton.icon(
            onPressed: () async {
              final r = await formDialog(
                context,
                title: 'Agregar persona',
                fields: const <String>[
                  'Nombre',
                  'Puesto',
                  'Teléfono',
                  'Turno',
                  'Notas'
                ],
              );
              if (r == null || r['Nombre']!.isEmpty) return;
              s.refresh(() => s.personal.insert(0, <String, dynamic>{
                    'nombre': r['Nombre'],
                    'puesto': r['Puesto'],
                    'telefono': r['Teléfono'],
                    'turno': r['Turno'],
                    'notas': r['Notas'],
                  }));
            },
            icon: const Icon(Icons.person_add_outlined),
            label: const Text('Agregar'),
          ),
        ],
      ),
      const SizedBox(height: 10),
      if (s.personal.isEmpty)
        emptyBox('Sin personal capturado todavía.'),
      for (final p in s.personal)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(asText(p['nombre']),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(<String>[
              asText(p['puesto']),
              asText(p['turno']),
              asText(p['telefono']),
            ].where((e) => e.isNotEmpty).join(' · ')),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => s.refresh(() => s.personal.remove(p)),
            ),
          ),
        ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Reportes
// ---------------------------------------------------------------------------
class ReportesPage extends StatelessWidget {
  const ReportesPage({super.key, required this.state});
  final _RootPageState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    final byCollection = <String, int>{};
    for (final r in s.recipes) {
      byCollection[r.collection] = (byCollection[r.collection] ?? 0) + 1;
    }
    final collections = byCollection.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final conPrecio = s.insumos.where((i) => i.price > 0).length;
    final sinPrecio = s.insumos.length - conPrecio;
    final conNutricion = s.insumos.where((i) => i.nutrition.hasData).length;
    final ventas = s.cajaMovs
        .where((m) => asText(m['tipo']) == 'venta')
        .fold<double>(0, (sum, m) => sum + asDouble(m['monto']));
    final gastos = s.cajaMovs
        .where((m) => asText(m['tipo']) == 'gasto')
        .fold<double>(0, (sum, m) => sum + asDouble(m['monto']));
    final mermasCosto = s.mermas.fold<double>(0, (sum, m) {
      final ins = s.insumoByName[norm(asText(m['insumo']))];
      return sum + asDouble(m['qty']) * (ins?.price ?? 0);
    });
    final topInsumos = <String, int>{};
    for (final r in s.recipes) {
      for (final row in r.rows) {
        topInsumos[row.insumo] = (topInsumos[row.insumo] ?? 0) + 1;
      }
    }
    final top = topInsumos.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topCost = List<Recipe>.from(s.recipes)
      ..sort((a, b) => s.recipeCost(b).compareTo(s.recipeCost(a)));

    return pagePad(<Widget>[
      pageTitle('Reportes', 'Gráficas y totales desde tus datos reales.'),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Recetas por colección',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              for (final e in collections)
                barRow(e.key, e.value.toDouble(),
                    collections.first.value.toDouble(), '${e.value}'),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Insumos: precio y nutrición',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              barRow('Con precio', conPrecio.toDouble(),
                  s.insumos.length.toDouble(), '$conPrecio'),
              barRow('\$0', sinPrecio.toDouble(),
                  s.insumos.length.toDouble(), '$sinPrecio'),
              barRow('Con nutrición', conNutricion.toDouble(),
                  s.insumos.length.toDouble(), '$conNutricion'),
              barRow('Sin nutrición',
                  (s.insumos.length - conNutricion).toDouble(),
                  s.insumos.length.toDouble(),
                  '${s.insumos.length - conNutricion}'),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      LayoutBuilder(
        builder: (ctx, constraints) {
          final cols = constraints.maxWidth > 720 ? 3 : 1;
          final w = (constraints.maxWidth - (cols - 1) * 12) / cols;
          final cards = <Widget>[
            statCard('Ventas caja', money(ventas), 'Cobros POS'),
            statCard('Gastos caja', money(gastos), 'Salidas registradas'),
            statCard('Mermas', money(mermasCosto),
                '${s.mermas.length} registros'),
          ];
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children:
                cards.map((c) => SizedBox(width: w, child: c)).toList(),
          );
        },
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Insumos más usados en recetas',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              for (final e in top.take(8))
                barRow(e.key, e.value.toDouble(),
                    top.first.value.toDouble(), '${e.value} recetas'),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Recetas más caras (costo directo)',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              for (final r in topCost.take(8))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(r.name),
                  subtitle: Text('${r.collection} · ${r.code}'),
                  trailing: Text(money(s.recipeCost(r)),
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  onTap: () {
                    s.selectedRecipe = r;
                    s.go('ficha');
                  },
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      OutlinedButton.icon(
        onPressed: () async {
          final lines = <String>[
            'Reporte CuisineBook',
            'Recetas: ${s.recipes.length}',
            'Insumos: ${s.insumos.length} ($sinPrecio en \$0)',
            'Eventos: ${s.events.length}',
            'Ventas caja: ${money(ventas)}',
            'Gastos caja: ${money(gastos)}',
            'Mermas: ${money(mermasCosto)}',
            for (final e in collections) '${e.key}: ${e.value} recetas',
          ];
          await Clipboard.setData(ClipboardData(text: lines.join('\n')));
          if (context.mounted) snack(context, 'Reporte copiado.');
        },
        icon: const Icon(Icons.copy_outlined),
        label: const Text('Copiar reporte'),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Configuración: negocio, Mis redes, importación Excel aditiva, respaldo
// ---------------------------------------------------------------------------
class ConfiguracionPage extends StatelessWidget {
  const ConfiguracionPage({super.key, required this.state});
  final _RootPageState state;

  Future<void> editNegocio(BuildContext context) async {
    final s = state;
    final r = await formDialog(
      context,
      title: 'Configuración > Negocio',
      fields: const <String>[
        'Nombre del negocio',
        'WhatsApp (enlace)',
        'Facebook (enlace)',
        'Instagram (enlace)',
        'Dirección',
        'Notas',
      ],
      initial: <String, String>{
        'Nombre del negocio': asText(s.settings['negocio']),
        'WhatsApp (enlace)': asText(s.settings['whatsapp']),
        'Facebook (enlace)': asText(s.settings['facebook']),
        'Instagram (enlace)': asText(s.settings['instagram']),
        'Dirección': asText(s.settings['direccion']),
        'Notas': asText(s.settings['notas']),
      },
    );
    if (r == null) return;
    s.refresh(() {
      s.settings['negocio'] = r['Nombre del negocio'];
      s.settings['whatsapp'] = r['WhatsApp (enlace)'];
      s.settings['facebook'] = r['Facebook (enlace)'];
      s.settings['instagram'] = r['Instagram (enlace)'];
      s.settings['direccion'] = r['Dirección'];
      s.settings['notas'] = r['Notas'];
    });
    if (context.mounted) snack(context, 'Negocio y redes guardados.');
  }

  Future<void> importExcel(BuildContext context) async {
    final s = state;
    final r = await formDialog(
      context,
      title: 'Importar desde Excel (aditivo)',
      fields: const <String>['Pega filas de Excel / CSV'],
      saveLabel: 'Importar sin duplicar',
    );
    if (r == null || !context.mounted) return;
    final text = r['Pega filas de Excel / CSV']!;
    var addedInsumos = 0;
    var skipped = 0;
    final extraRaw = s.prefs?.getString('cb_extra_insumos');
    final extra = extraRaw == null
        ? <dynamic>[]
        : (jsonDecode(extraRaw) as List<dynamic>);
    s.refresh(() {
      for (final line in text.split('\n')) {
        final trimmed = line.trim();
        if (trimmed.isEmpty) continue;
        final parts = trimmed
            .split(RegExp(r'[\t;,]'))
            .map((e) => e.trim())
            .toList();
        if (parts.isEmpty || parts.first.isEmpty) continue;
        final name = parts.first;
        if (norm(name) == 'insumo' || norm(name) == 'nombre') continue;
        if (s.insumoByName.containsKey(norm(name))) {
          skipped++;
          continue;
        }
        final ins = Insumo(
          name: name,
          unit: parts.length > 1 ? parts[1] : '',
          price: parts.length > 2 ? asDouble(parts[2]) : 0,
          supplier: parts.length > 3 ? parts[3] : '',
          stock: parts.length > 4 ? asDouble(parts[4]) : 0,
        );
        s.insumos.add(ins);
        extra.add(ins.toJson());
        addedInsumos++;
      }
      s.insumos
          .sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      s.insumoByName = <String, Insumo>{
        for (final i in s.insumos) norm(i.name): i
      };
    });
    await s.prefs?.setString('cb_extra_insumos', jsonEncode(extra));
    if (context.mounted) {
      snack(context,
          'Importación aditiva: $addedInsumos insumos nuevos, $skipped ya existían y no se duplicaron ni se borró nada.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = state;
    return pagePad(<Widget>[
      pageTitle('Configuración', 'Negocio, redes, importación y respaldo.'),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Negocio y Mis redes',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                asText(s.settings['negocio']).isEmpty
                    ? 'Nombre del negocio pendiente de captura.'
                    : asText(s.settings['negocio']),
                style: const TextStyle(color: c4),
              ),
              const SizedBox(height: 6),
              Text(
                'WhatsApp: ${asText(s.settings['whatsapp']).isEmpty ? 'sin enlace' : asText(s.settings['whatsapp'])}\n'
                'Facebook: ${asText(s.settings['facebook']).isEmpty ? 'sin enlace' : asText(s.settings['facebook'])}\n'
                'Instagram: ${asText(s.settings['instagram']).isEmpty ? 'sin enlace' : asText(s.settings['instagram'])}',
                style: const TextStyle(color: c4),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: () => editNegocio(context),
                    icon: const Icon(Icons.store_outlined),
                    label: const Text('Editar negocio y redes'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => showRedes(context, s),
                    icon: const Icon(Icons.share_outlined),
                    label: const Text('Mis redes'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Importación Excel aditiva',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text(
                  'Re-subir el libro completo solo agrega lo que CuisineBook no tiene: no duplica y no borra registros existentes. En el APK pega las filas copiadas de Excel (Insumo, Unidad, Costo, Proveedor, Stock). Nombres en formato tipo oración.',
                  style: TextStyle(color: c4)),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => importExcel(context),
                icon: const Icon(Icons.upload_file_outlined),
                label: const Text('Importar insumos desde Excel'),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Datos y respaldo',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                  '${s.recipes.length} recetas · ${s.insumos.length} insumos · ${s.events.length} eventos. '
                  'Tus ediciones, favoritas, stock, compras y operación se guardan en este dispositivo y no se reinician al cerrar la app.',
                  style: const TextStyle(color: c4)),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  OutlinedButton.icon(
                    onPressed: () async {
                      final backup = <String, dynamic>{
                        'favorites': s.favorites.toList(),
                        'compras': s.compras,
                        'settings': s.settings,
                        'fichaExtras': s.fichaExtras,
                        'eventos': s.events.map((e) => e.toJson()).toList(),
                      };
                      await Clipboard.setData(
                          ClipboardData(text: jsonEncode(backup)));
                      if (context.mounted) {
                        snack(context, 'Respaldo copiado.');
                      }
                    },
                    icon: const Icon(Icons.backup_outlined),
                    label: const Text('Copiar respaldo'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Restablecer ediciones locales'),
                          content: const Text(
                              'Se borran ediciones, favoritas, compras y operación guardadas en este dispositivo. Las 651 recetas y 1,942 insumos base no se tocan.'),
                          actions: <Widget>[
                            TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancelar')),
                            FilledButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Restablecer')),
                          ],
                        ),
                      );
                      if (ok != true) return;
                      final p = s.prefs;
                      if (p != null) {
                        for (final key in p.getKeys().toList()) {
                          if (key.startsWith('cb_')) await p.remove(key);
                        }
                      }
                      s.setState(() {
                        s.loading = true;
                        s.user = null;
                        s.module = 'dashboard';
                        s.history.clear();
                      });
                      await s._load();
                    },
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Restablecer ediciones'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Usuarios y PIN',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text(
                  'Caja/Cajero, Cocina, Cristhian/Admin, Inventario y Mesero entran con PIN 1234, visible y tocable en la primera pantalla.',
                  style: TextStyle(color: c4)),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => s.go('personal'),
                icon: const Icon(Icons.people_outline),
                label: const Text('Ver Personal'),
              ),
            ],
          ),
        ),
      ),
    ]);
  }
}
