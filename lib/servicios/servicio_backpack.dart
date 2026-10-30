import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import '../modelo/evento_log.dart';
import 'notificador.dart';

/// ---------------------------------------------------------------------------
/// Constantes del dispositivo. Son exactamente las que ya usabas en main.dart.
/// ---------------------------------------------------------------------------
const String kNombreDispositivo = 'Secure Backpack';
const String kMacConocida = 'A0:A3:B3:0D:B3:5E';

/// UUID de la característica de control (la que ya tenías).
const String kUuidCaracteristica = '12345678-1234-1234-1234-123456789abd';

/// UUID del servicio que contiene esa característica.
/// En el navegador ESTO ES OBLIGATORIO: Web Bluetooth no te deja descubrir
/// ningún servicio que no hayas declarado antes de abrir el selector.
/// Si en tu sketch del ESP32 el servicio tiene otro UUID, cambiálo acá.
const String kUuidServicio = '12345678-1234-1234-1234-123456789abc';

/// En web el navegador muestra su propio selector de dispositivos.
/// Si lo ponés en true, el selector solo va a listar dispositivos cuyo nombre
/// anunciado sea exactamente [kNombreDispositivo]. Lo dejo en false porque es
/// más tolerante: el selector lista todo y vos elegís.
const bool kFiltrarPorNombreEnWeb = false;

enum EstadoBackpack { desconectado, conectado, activado, desactivado }

extension EstadoBackpackX on EstadoBackpack {
  String get etiqueta => switch (this) {
        EstadoBackpack.desconectado => 'Desconectado',
        EstadoBackpack.conectado => 'Conectado',
        EstadoBackpack.activado => 'Activado',
        EstadoBackpack.desactivado => 'Desactivado',
      };

  bool get hayConexion => this != EstadoBackpack.desconectado;
}

/// ---------------------------------------------------------------------------
/// Toda la lógica de conexión vive acá. La UI (móvil o escritorio) solo lee
/// este objeto y llama a sus métodos: así no hay lógica duplicada entre layouts.
/// ---------------------------------------------------------------------------
class ServicioBackpack extends ChangeNotifier {
  /// Instancia única compartida por toda la app: la UI y las acciones de la
  /// notificación (que corren en segundo plano) tienen que hablar con el
  /// MISMO objeto para no pisarse la conexión BLE.
  static final ServicioBackpack instancia = ServicioBackpack._();

  EstadoBackpack estado = EstadoBackpack.desconectado;

  final List<EventoLog> historial = [];
  static const int maxEventos = 10; // igual que antes

  bool buscando = false;
  bool enviandoComando = false;

  /// True cuando hay una ALARMA pendiente de atender. La UI la muestra pero NO
  /// bloquea los controles: Activar/Desactivar siguen funcionando.
  bool alarmaActiva = false;

  /// True cuando la app está visible en primer plano. Cuando está en segundo
  /// plano, la alarma dispara la notificación del teléfono; en primer plano
  /// solo se muestra dentro de la app (sin notificación).
  bool appEnPrimerPlano = true;

  String nombreDispositivo = '—';
  DateTime? conectadoDesde;
  int alarmas = 0;
  int comandosEnviados = 0;

  BluetoothCharacteristic? caracteristicaControl;
  BluetoothDevice? dispositivoConectado;

  StreamSubscription<List<ScanResult>>? _subEscaneo;
  StreamSubscription<BluetoothAdapterState>? _subAdaptador;
  StreamSubscription<BluetoothConnectionState>? _subConexion;

  /// En web el escaneo lo hace el navegador con su propio diálogo,
  /// así que la app no muestra su lista de dispositivos.
  bool get muestraListaPropia => !kIsWeb;

  String get plataforma => kIsWeb ? 'Navegador' : defaultTargetPlatform.name;

  ServicioBackpack._() {
    // En el entorno de pruebas (flutter test define FLUTTER_TEST en todas las
    // plataformas, en web incluida) el plugin BLE no tiene implementación y
    // tira el error de forma asíncrona. Con este guard ni siquiera
    // lo inicializamos: cero ruido y cero crashes.
    if (!kIsWeb && !const bool.fromEnvironment('FLUTTER_TEST')) {
      try {
        _subAdaptador = FlutterBluePlus.adapterState.listen(
          (estadoBluetooth) => debugPrint('Bluetooth: $estadoBluetooth'),
          onError: (_) {
            // Sin implementación BLE (p. ej. entorno de tests): no crashear.
          },
        );
      } catch (_) {
        // Sin implementación BLE (p. ej. entorno de tests): no crashear.
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Historial
  // ---------------------------------------------------------------------------
  void _agregarEvento(String mensaje) {
    historial.insert(0, EventoLog(mensaje, DateTime.now()));
    if (historial.length > maxEventos) {
      historial.removeRange(maxEventos, historial.length);
    }
  }

  // ---------------------------------------------------------------------------
  // Permisos: SOLO Android. En web y en escritorio permission_handler no tiene
  // implementación y lanzaba una excepción que cortaba conectar() por completo.
  // ---------------------------------------------------------------------------
  Future<bool> _pedirPermisos() async {
    if (kIsWeb) return true;
    if (defaultTargetPlatform != TargetPlatform.android) return true;

    // BLE en Android 12+: BLUETOOTH_SCAN + BLUETOOTH_CONNECT (runtime).
    // En Android 11 o menor también se pide ubicación (ACCESS_FINE_LOCATION,
    // declarada en el manifest con maxSdkVersion=30). La ubicación se pide
    // como best-effort: solo es obligatoria para ESCANEAR en Android viejo;
    // nunca bloquea el flujo, porque conectar a un dispositivo ya vinculado
    // no la necesita.
    final estados = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();

    final scan = estados[Permission.bluetoothScan];
    final connect = estados[Permission.bluetoothConnect];
    return (scan?.isGranted ?? false) && (connect?.isGranted ?? false);
  }

  // ---------------------------------------------------------------------------
  // CONECTAR
  //
  // [elegirDispositivo] lo provee la UI: en Android abre el diálogo con la
  // lista encontrada; en web nunca se llama porque el navegador ya eligió.
  // ---------------------------------------------------------------------------
  Future<void> conectar({
    required Future<BluetoothDevice?> Function(List<ScanResult>) elegirDispositivo,
  }) async {
    if (buscando || estado.hayConexion) return;

    final permisosOk = await _pedirPermisos();
    if (!permisosOk) {
      _agregarEvento('Permisos Bluetooth denegados');
      notifyListeners();
      return;
    }

    buscando = true;
    _agregarEvento(kIsWeb
        ? 'Abriendo el selector Bluetooth del navegador...'
        : 'Buscando Secure Backpack...');
    notifyListeners();

    final encontrados = <ScanResult>[];

    try {
      if (await FlutterBluePlus.isSupported == false) {
        buscando = false;
        _agregarEvento(kIsWeb
            ? 'Este navegador no soporta Web Bluetooth (usá Chrome o Edge)'
            : 'Este equipo no soporta Bluetooth LE');
        notifyListeners();
        return;
      }

      await _subEscaneo?.cancel();
      _subEscaneo = FlutterBluePlus.scanResults.listen(
        (resultados) {
          for (final resultado in resultados) {
            // En web el usuario ya eligió el dispositivo en el diálogo del
            // navegador, así que no filtramos de nuevo. En Android/iOS
            // filtramos por nombre o MAC sin distinguir mayúsculas: Android
            // reporta la MAC en minúsculas y a veces vacío el nombre.
            if (!kIsWeb && !_esNuestroDispositivo(resultado.device)) continue;

            final yaExiste = encontrados.any(
              (r) => r.device.remoteId == resultado.device.remoteId,
            );

            if (!yaExiste) encontrados.add(resultado);
          }
        },
        onError: (e) => debugPrint('Error de escaneo: $e'),
      );

      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 8),
        // Filtro de nombre solo en web (opcional, ver constante arriba).
        withNames:
            kIsWeb && kFiltrarPorNombreEnWeb ? const [kNombreDispositivo] : const [],
        // Clave para web: sin esto discoverServices() no ve tu servicio.
        webOptionalServices: [Guid(kUuidServicio)],
      );

      // startScan() no espera el timeout completo, solo confirma que arrancó.
      // Esperamos hasta encontrar el dispositivo o hasta agotar el tiempo.
      const intervalo = Duration(milliseconds: 200);
      final limite = kIsWeb ? const Duration(seconds: 2) : const Duration(seconds: 8);
      var transcurrido = Duration.zero;

      while (encontrados.isEmpty && transcurrido < limite) {
        await Future.delayed(intervalo);
        transcurrido += intervalo;
      }

      // stopScan no está soportado en web.
      if (!kIsWeb) await FlutterBluePlus.stopScan();
      await _subEscaneo?.cancel();
      _subEscaneo = null;

      if (encontrados.isNotEmpty) {
        _agregarEvento('Secure Backpack encontrado');
        notifyListeners();

        final elegido = muestraListaPropia
            ? await elegirDispositivo(encontrados)
            : encontrados.first.device;

        if (elegido == null) {
          buscando = false;
          notifyListeners();
          return;
        }

        buscando = false;
        await conectarADispositivo(elegido);
        return;
      }

      buscando = false;

      // El escaneo no devolvió nada, pero el FANIOT ya está en el Bluetooth
      // del teléfono (vinculado). En Android conectamos directo a la MAC
      // conocida: es la experiencia "reloj inteligente". El teléfono ya conoce
      // el dispositivo y la app usa esa vinculación. Esto NO es una conexión
      // automática: se ejecuta porque el usuario apretó "Conectar".
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        _agregarEvento('Conectando a Secure Backpack (Bluetooth del teléfono)...');
        notifyListeners();
        await conectarADispositivo(BluetoothDevice.fromId(kMacConocida));
        return;
      }

      _agregarEvento('No se encontró Secure Backpack');
      notifyListeners();
    } catch (e) {
      debugPrint('Error BLE: $e');
      await _subEscaneo?.cancel();
      _subEscaneo = null;
      buscando = false;
      _agregarEvento(_mensajeDeError(e));
      notifyListeners();
    }
  }

  /// True si el dispositivo es el FANIOT: por nombre "Secure Backpack" o por
  /// la MAC conocida. Compara sin distinguir mayúsculas, porque Android suele
  /// reportar la dirección en minúsculas y el nombre recién después del scan.
  bool _esNuestroDispositivo(BluetoothDevice d) {
    final mac = d.remoteId.toString().toLowerCase();
    final nombre = d.platformName.trim().toLowerCase();
    return mac == kMacConocida.toLowerCase() ||
        nombre == kNombreDispositivo.toLowerCase();
  }

  String _mensajeDeError(Object e) {
    final texto = e.toString();
    if (kIsWeb && texto.contains('User cancelled')) {
      return 'Selección de dispositivo cancelada';
    }
    if (kIsWeb && texto.contains('user gesture')) {
      return 'El navegador pide que la búsqueda salga de un click directo';
    }
    return 'Error Bluetooth';
  }

  // ---------------------------------------------------------------------------
  // CONECTAR A UN DISPOSITIVO CONCRETO
  // ---------------------------------------------------------------------------
  Future<void> conectarADispositivo(BluetoothDevice dispositivo) async {
    final nombre = dispositivo.platformName.isNotEmpty
        ? dispositivo.platformName
        : kNombreDispositivo;

    buscando = true;
    _agregarEvento('Conectando a $nombre...');
    notifyListeners();

    try {
      // Si el teléfono ya mantiene la conexión (dispositivo vinculado, como un
      // reloj inteligente), no se vuelve a conectar: se va directo a descubrir
      // servicios y suscribirse a las notificaciones.
      if (!dispositivo.isConnected) {
        await dispositivo.connect(
          license: License.nonprofit,
          timeout: const Duration(seconds: 15),
        );
      }

      dispositivoConectado = dispositivo;
      nombreDispositivo = nombre;

      // Si se pierde la conexión (fuera de rango, ESP32 apagado, etc.),
      // la app tiene que enterarse en vez de mostrar un estado viejo.
      await _subConexion?.cancel();
      _subConexion = dispositivo.connectionState.listen((estadoConexion) {
        if (estadoConexion != BluetoothConnectionState.disconnected) return;
        // El ESP32 desactiva el sistema y se vuelve a anunciar solo. La app
        // refleja la desconexión sin intentar reconectar: hay que tocar
        // "Conectar" de nuevo.
        _resetearConexion('Mochila desconectada (se perdió la conexión)');
      });

      final servicios = await dispositivo.discoverServices();

      caracteristicaControl = null;
      for (final servicio in servicios) {
        for (final caracteristica in servicio.characteristics) {
          if (caracteristica.uuid.toString().toLowerCase() == kUuidCaracteristica) {
            caracteristicaControl = caracteristica;
          }
        }
      }

      if (caracteristicaControl != null) {
        await caracteristicaControl!.setNotifyValue(true);

        final suscripcionNotif =
            caracteristicaControl!.onValueReceived.listen((valor) {
          final mensaje = String.fromCharCodes(valor).trim();
          if (mensaje == 'ALARMA') {
            alarmas++;
            alarmaActiva = true;
            _agregarEvento('Alarma activada: movimiento brusco detectado');

            // La notificación del teléfono solo se dispara con la app fuera
            // (segundo plano). Con la app abierta, la alarma se muestra en
            // pantalla (círculo rojo) pero sin notificación encima.
            if (!appEnPrimerPlano) {
              unawaited(Notificador.instancia.notificarAlarma());
            }

            notifyListeners();
          }
        });

        dispositivo.cancelWhenDisconnected(suscripcionNotif);
      } else {
        _agregarEvento('No se encontró la característica de control');
      }

      buscando = false;
      estado = EstadoBackpack.conectado;
      conectadoDesde = DateTime.now();
      _agregarEvento('Mochila conectada');
      notifyListeners();
    } catch (e) {
      debugPrint('Error de conexión: $e');
      buscando = false;
      _agregarEvento('Error al conectar');
      notifyListeners();
    }
  }

  void _resetearConexion(String mensaje) {
    estado = EstadoBackpack.desconectado;
    caracteristicaControl = null;
    dispositivoConectado = null;
    conectadoDesde = null;
    nombreDispositivo = '—';
    _agregarEvento(mensaje);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // ACTIVAR / DESACTIVAR (en la interfaz).
  //
  // El firmware del ESP32 entiende internamente ARMAR / DESARMAR: la app envía
  // esos comandos y acá solo se los traduce a Activado/Desactivado para el
  // usuario. NO cambiar los comandos BLE.
  // ---------------------------------------------------------------------------
  bool get puedeActivar =>
      estado == EstadoBackpack.conectado || estado == EstadoBackpack.desactivado;

  bool get puedeDesactivar => estado == EstadoBackpack.activado;

  Future<void> activarSistema() async {
    if (!puedeActivar || caracteristicaControl == null || enviandoComando) return;

    enviandoComando = true;
    alarmaActiva = false;
    notifyListeners();

    try {
      await caracteristicaControl!.write('ARMAR'.codeUnits, timeout: 3);
      comandosEnviados++;
      estado = EstadoBackpack.activado;
      _agregarEvento('Sistema Activado');
    } catch (e) {
      debugPrint('Error enviando ARMAR: $e');
      _agregarEvento('Error al activar el sistema');
    } finally {
      enviandoComando = false;
      notifyListeners();
    }
  }

  Future<void> desactivarSistema() async {
    if (!puedeDesactivar || caracteristicaControl == null || enviandoComando) return;

    enviandoComando = true;
    alarmaActiva = false;
    notifyListeners();

    try {
      await caracteristicaControl!.write('DESARMAR'.codeUnits, timeout: 3);
      comandosEnviados++;
      estado = EstadoBackpack.desactivado;
      _agregarEvento('Sistema Desactivado');
    } catch (e) {
      debugPrint('Error enviando DESARMAR: $e');
      _agregarEvento('Error al desactivar el sistema');
    } finally {
      enviandoComando = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // DESCONECTAR
  // ---------------------------------------------------------------------------
  /// NUEVO (te lo aviso: no existía en main.dart).
  /// Corta la conexión a pedido. Está en el ícono del encabezado.
  Future<void> desconectar() async {
    final d = dispositivoConectado;
    if (d == null) return;
    try {
      await d.disconnect();
    } catch (e) {
      debugPrint('Error al desconectar: $e');
    }
    _resetearConexion('Mochila desconectada');
  }

  @override
  void dispose() {
    _subEscaneo?.cancel();
    _subAdaptador?.cancel();
    _subConexion?.cancel();
    super.dispose();
  }
}
