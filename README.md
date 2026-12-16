# CuisineBook — Flutter (paridad con la app de Muse)

Versión **1.3.0+4** · Actualizado **2026-12-16**

Rehecho para **paridad con CuisineBook en Muse (slug `nova`)**, no versión reducida.
Un solo `lib/main.dart` completo y navegable, en español, diseño gris mate moderno
sin naranja/rojo/dorado:

- `--color-1: #FFFFFF`
- `--color-2: #F2F2F2` fondo
- `--color-3: #C4C4C4` bordes
- `--color-4: #333333`
- `--color-5: #0F0F0F`

Tarjetas blancas, bordes finos, botones pill, selecciones negras con check blanco.
`$0` sin etiqueta. Pendientes sin inventar.

## Datos reales (`assets/data.json`)

Export del espacio CuisineBook, conteos verificados el 2026-12-16:

- **651 recetas** (Mis recetas 340, Godeli 128 incl. 16 subrecetas SUB-G,
  Adara 54, Copilot Godeli 51, Fichas FD 34, Copilot Adara 23, Fichas W 21)
- **1,942 insumos** (1,213 en $0, 729 con precio; nutrición pendiente en todos)
- **3,821 renglones** de escandallo
- **7 eventos**
- Colecciones separadas, sin mezclar GO DELI con Copilot

## Acceso y navegación

- Login **¿Quién entra a turno?** con 5 usuarios/roles tocables:
  Caja/Cajero, Cocina, Cristhian/Admin, Inventario, Mesero.
  **PIN 1234 visible y tocable** en la primera pantalla.
- Menú superior con buscador global, **Mis redes** y usuario en turno.
- Menú lateral de iconos; al tocar un icono se despliega el submenú a la derecha.
- Botón **Atrás / Regresar a …** siempre visible.
- **Mis redes**: WhatsApp, Facebook e Instagram, enlaces configurables en
  Configuración > Negocio (sin URLs inventadas).

## Módulos

- **Dashboard**: KPIs, recetas por colección, alertas ($0, sin nutrición,
  stock bajo, comandas), recetas de mayor costo, próximos eventos.
- **Insumos**: buscador, filtros Todos / $0 / Con precio / Sin nutrición /
  Con nutrición / Stock bajo, etiqueta nutricional por 100 g y por porción,
  **Buscar precio** en web para $0, **Buscar nutrición** en web, formulario
  **Editar insumo** completo; guardar recalcula recetas y costos que lo usan.
- **Proveedores**: captura propia + proveedores asignados en insumos.
- **Compras**: lista desde **Usar receta**, manual, por stock bajo, copiar lista.
- **Inventario**: stock editable, **lotes** con caducidad/ubicación, acceso a mermas.
- **Recetas**: colecciones separadas, favoritas ★, **Buscar receta** en web,
  calculadora de **escalado** por personas y **Usar receta** a Compras.
- **Subrecetas**: 16 base SUB-G01 a SUB-G16.
- **Ficha Técnica**: foto, escandallo, costeo completo (mano de obra, overheads,
  costos fijos, vida útil, PVP y food cost, pendientes si no se capturan),
  nutrición por porción desde el escandallo, procedimiento, equipo, puntos
  críticos, conservación, alérgenos, montaje y notas editables.
- **Escandallo / Costeo**: costo directo por insumo y precio sugerido por
  food cost objetivo.
- **Reporte de costo**: formato Aromas Duraznos, **304 platillos, 2 ya
  guardadas, 302 no guardadas**; pegar la lista del PDF, marcar guardada /
  no guardada, seleccionar no guardadas y buscarlas en web.
- **Producción**: órdenes por receta con porciones escaladas y estados.
- **POS**: 12 mesas, cuentas, agregar platillos, enviar a cocina, cobro con
  método/recibido/propina/cambio.
- **Cocina · KDS**: comandas del POS con estados Pendiente / En preparación / Listo.
- **Caja**: ventas, gastos y corte.
- **Mermas**: registro con motivo; descuenta stock y estima costo.
- **Eventos y Banquetes**: cotización editable, copiar cotización y
  **Cargar PDF desde galería** pegando el texto de la orden con revisión previa
  (cliente, fecha, hora, pax, lugar, menú) sin duplicar eventos.
- **Reservaciones** y **Clientes**: captura, edición y borrado.
- **Calendario**: mes navegable con eventos y reservaciones por día.
- **Personal**: usuarios/roles de la app y equipo capturado.
- **Reportes**: gráficas por colección, precio/nutrición de insumos, ventas,
  gastos, mermas, insumos más usados y recetas más caras; copiar reporte.
- **Configuración**: negocio y Mis redes, **importación Excel aditiva**
  (solo agrega lo que no existe, no duplica ni borra; pegar filas
  Insumo/Unidad/Costo/Proveedor/Stock), respaldo y restablecer ediciones.

## Persistencia local

Con `shared_preferences`: ediciones de insumos (precio, stock, nutrición),
favoritas, compras, lotes, mermas, producción, comandas KDS, caja, mesas,
clientes, reservaciones, proveedores, personal, eventos nuevos, fichas
(procedimiento, costeo, PVP), reporte Aromas y configuración/redes se guardan
en el dispositivo y **no se reinician** al cerrar la app. Los datos base de
`assets/data.json` no se modifican.

## Compilar APK

Sin Flutter SDK local: subir a GitHub `crislinares/cuisinebook-flutter`
(reemplazar `lib/main.dart`, `pubspec.yaml`, `README.md`, `assets/data.json`)
y ejecutar **Actions > Build APK**; el artefacto es `CuisineBook-APK`.

Dependencias: `shared_preferences`, `url_launcher` (búsquedas web y Mis redes).
