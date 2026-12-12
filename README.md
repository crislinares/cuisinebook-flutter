# CuisineBook — Flutter

App Flutter en español para administración de cocina: Dashboard, Insumos, Recetas, Compras, Inventario, Eventos y Reportes/Configuración.

Diseño moderno gris mate, sin naranja:

- `--color-1: #FFFFFF`
- `--color-2: #F2F2F2` fondo
- `--color-3: #C4C4C4` bordes
- `--color-4: #333333`
- `--color-5: #0F0F0F` texto
- Acentos gris mate grafito, botones pill, tarjetas blancas con bordes finos y sombras suaves.

> Este proyecto se escribió a mano sin Flutter SDK en la máquina donde se generó, por lo que **no se compiló un APK ahí**. El código está listo para compilar en tu computadora o en GitHub Actions. Los datos semilla viven en memoria: al cerrar la app se reinician. No se inventan precios: los insumos sin precio quedan en `$0`.

## Requisitos

- Flutter SDK estable: https://docs.flutter.dev/get-started/install
- Android Studio (para Android SDK y emulador) o un teléfono Android con depuración USB.
- Verifica tu instalación:

```bash
flutter doctor
```

## Primera vez: generar la carpeta android/

Este ZIP incluye `lib/main.dart`, `pubspec.yaml` y el workflow de GitHub, pero **no** incluye la carpeta `android/` generada por Flutter. Genérala una sola vez, sin pisar `lib/`:

```bash
cd cuisinebook-flutter
# Respalda primero, por si flutter create pisa archivos existentes:
cp lib/main.dart main.dart.bak
cp pubspec.yaml pubspec.yaml.bak
flutter create --platforms=android .
cp main.dart.bak lib/main.dart
cp pubspec.yaml.bak pubspec.yaml
flutter pub get
```

En Windows PowerShell usa `Copy-Item lib\main.dart main.dart.bak` y `Copy-Item pubspec.yaml pubspec.yaml.bak` antes, y restaura igual después. El workflow de GitHub Actions ya hace este respaldo y restauración automáticamente.

## Ejecutar en Android (Windows / Mac / Linux)

1. Conecta tu teléfono Android por USB y activa **Depuración USB**, o abre un emulador desde Android Studio.
2. En la carpeta del proyecto:

```bash
flutter devices
flutter run
```

3. Para elegir un dispositivo concreto:

```bash
flutter run -d <id-del-dispositivo>
```

## Compilar APK release

```bash
cd cuisinebook-flutter
# Solo la primera vez, genera android/ con el respaldo de la sección anterior
flutter pub get
flutter build apk --release
```

El APK queda en:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Cópialo a tu teléfono e instálalo. Android puede pedir permitir instalación desde esa fuente.

## Compilar APK con GitHub Actions (sin instalar Flutter)

Ya viene incluido `.github/workflows/build-apk.yml`.

1. Crea un repositorio en GitHub, por ejemplo `cuisinebook-flutter`.
2. Sube **todo el contenido** de esta carpeta a la raíz del repositorio (que `pubspec.yaml` y `lib/` queden en la raíz, no dentro de otra carpeta).
3. En GitHub abre la pestaña **Actions**.
4. Elige **Build APK** y toca **Run workflow** (también corre solo al hacer push a `main`).
5. Cuando termine en verde, entra a la ejecución y descarga el artefacto **CuisineBook-APK**.
6. Descomprime el artefacto e instala `app-release.apk` en tu Android.

El workflow genera `android/` con `flutter create --platforms=android .`, corre `flutter pub get` y compila `flutter build apk --release`.

## Funciones incluidas

- **Dashboard:** KPIs de insumos, recetas, stock bajo, compras y eventos; gráfica de barras de recetas más caras; alertas.
- **Insumos:** buscador, filtro `$0`, nuevo insumo, editar insumo con formulario. Al ajustar un precio, el costo de las recetas que usan ese insumo se actualiza automáticamente.
- **Recetas:** buscador, favoritas, ficha técnica, calculadora de escalado por personas, **Usar receta** agrega los ingredientes escalados a Compras, **Buscar receta** con búsqueda local de ejemplo (sin inventar precios ni gramajes).
- **Compras:** lista con marcar comprado y quitar comprados.
- **Inventario:** stock, stock mínimo, alerta de stock bajo y ajuste rápido +/-.
- **Eventos:** lista y nuevo evento con fecha, pax y lugar.
- **Reportes / Configuración:** valor de inventario, insumos en `$0`, costo por receta y campos de negocio/redes.
- Nombres en formato oración, botón **Atrás / Regresar**, navegación inferior en celular y lateral en tablet/computadora.

## Estructura

```text
cuisinebook-flutter/
  pubspec.yaml
  analysis_options.yaml
  README.md
  lib/
    main.dart
  .github/
    workflows/
      build-apk.yml
```

## Notas

- Sin dependencias externas: solo el SDK de Flutter (y `flutter_lints` en desarrollo), para que compile fácil.
- Para guardar datos de forma permanente en una siguiente versión se puede agregar persistencia local (por ejemplo `shared_preferences` o SQLite) e importación Excel aditiva.
