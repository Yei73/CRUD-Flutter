// Importa la compuerta que decide si se muestra login o la app autenticada.
import 'package:app_feeds/screens/auth/auth_gate.dart';

// Importa la pantalla donde se lista el feed de publicaciones.
import 'package:app_feeds/screens/feed/detalle_page_firebase.dart';

// Importa la pantalla de presentacion que aparece despues del login.
import 'package:app_feeds/screens/home/inicio.dart';

// Importa la configuracion de Firebase generada por FlutterFire CLI.
import 'package:app_feeds/firebase_options.dart';

// Importa Firebase Core para inicializar Firebase antes de usar Auth o Firestore.
import 'package:firebase_core/firebase_core.dart';

// Importa Material para usar widgets, tema y navegacion de Flutter.
import 'package:flutter/material.dart';

// Funcion principal: es el primer metodo que ejecuta la aplicacion.
Future<void> main() async {
  // Asegura que Flutter este inicializado antes de llamar codigo asincrono nativo.
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa Firebase usando las opciones correctas de la plataforma actual.
  await Firebase.initializeApp(
    // Selecciona automaticamente la configuracion para Android, iOS, Web, etc.
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Lanza la aplicacion mostrando el widget raiz.
  runApp(const MyApp());
}

// Widget raiz: concentra tema, rutas y pantalla inicial.
class MyApp extends StatelessWidget {
  // Constructor constante porque este widget no maneja estado mutable.
  const MyApp({super.key});

  // Metodo build: describe como se debe dibujar la aplicacion.
  @override
  Widget build(BuildContext context) {
    // MaterialApp configura la estructura global de una app Material.
    return MaterialApp(
      // Define el nombre visible/logico de la aplicacion.
      title: 'App Feeds',

      // Oculta la cinta de debug para una presentacion mas limpia.
      debugShowCheckedModeBanner: false,

      // Define el tema visual general de la aplicacion.
      theme: ThemeData(
        // Construye una paleta Material 3 desde colores principales.
        colorScheme: ColorScheme.fromSeed(
          // Color base usado por Material para derivar la paleta.
          seedColor: const Color(0xFF2563EB),

          // Color principal para botones y elementos destacados.
          primary: const Color(0xFF2563EB),

          // Color secundario para acentos complementarios.
          secondary: const Color(0xFF14B8A6),

          // Color terciario para etiquetas o estados secundarios.
          tertiary: const Color(0xFFF97316),

          // Superficie base usada por tarjetas y paneles.
          surface: const Color(0xFFFFFFFF),
        ),

        // Define el color de fondo por defecto de los Scaffold.
        scaffoldBackgroundColor: const Color(0xFFF4F7FB),

        // Activa componentes y estilos de Material 3.
        useMaterial3: true,

        // Personaliza la apariencia general de las barras superiores.
        appBarTheme: const AppBarTheme(
          // Alinea el titulo a la izquierda para estilo de app moderna.
          centerTitle: false,

          // Elimina sombra fija del AppBar.
          elevation: 0,

          // Evita sombra al hacer scroll debajo del AppBar.
          scrolledUnderElevation: 0,

          // Usa el mismo fondo suave de la app.
          backgroundColor: Color(0xFFF4F7FB),

          // Define color de iconos y texto del AppBar.
          foregroundColor: Color(0xFF172033),

          // Define estilo del titulo del AppBar.
          titleTextStyle: TextStyle(
            // Color oscuro para buen contraste.
            color: Color(0xFF172033),

            // Tamano adecuado para encabezados de pantalla.
            fontSize: 22,

            // Peso alto para jerarquia visual.
            fontWeight: FontWeight.w800,
          ),
        ),

        // Personaliza los botones flotantes de crear publicacion.
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          // Fondo azul principal.
          backgroundColor: Color(0xFF2563EB),

          // Texto e iconos blancos sobre azul.
          foregroundColor: Colors.white,

          // Sombra ligera para separar el boton del fondo.
          elevation: 3,
        ),

        // Personaliza los FilledButton usados en formularios.
        filledButtonTheme: FilledButtonThemeData(
          // Define el estilo comun de botones principales.
          style: FilledButton.styleFrom(
            // Fondo azul institucional de la app.
            backgroundColor: const Color(0xFF2563EB),

            // Texto e icono en blanco para contraste.
            foregroundColor: Colors.white,

            // Bordes redondeados consistentes con el resto de la UI.
            shape: RoundedRectangleBorder(
              // Radio de 14 para botones modernos sin exagerar.
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),

      // Ruta inicial: siempre entra por AuthGate para validar sesion.
      initialRoute: '/',

      // Mapa de rutas nombradas de la aplicacion.
      routes: {
        // Ruta raiz: decide si muestra login o pantalla autenticada.
        '/': (_) => const AuthGate(),

        // Ruta de la tarjeta de presentacion posterior al login.
        '/home': (_) => const Inicio(),

        // Ruta principal del feed de publicaciones.
        '/feed': (_) => const DetallePage(),

        // Ruta alias para compatibilidad con el nombre anterior del proyecto.
        '/detalle': (_) => const DetallePage(),
      },
    );
  }
}
