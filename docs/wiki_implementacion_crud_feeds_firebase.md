# Wiki de implementacion - CRUD de Feeds con Flutter y Firebase

## 1. Proposito de la aplicacion

Esta aplicacion implementa un CRUD completo de publicaciones tipo feed, inspirado en aplicaciones como Instagram. El proyecto permite autenticar usuarios con Firebase Authentication, mostrar una tarjeta de presentacion despues del inicio de sesion, navegar hacia una lista de publicaciones, crear posts, editar posts propios, eliminar posts propios, registrar likes y almacenar imagenes en formato Base64 dentro de Firestore.

El objetivo academico es que el estudiante comprenda como separar responsabilidades por capas, como conectar Flutter con Firebase y como construir una interfaz mantenible evitando codigo extenso y desordenado dentro de los screens.

## 2. Tecnologias utilizadas

| Tecnologia | Uso dentro del proyecto |
| --- | --- |
| Flutter | Construccion de la interfaz movil multiplataforma. |
| Material 3 | Sistema visual, colores, botones, AppBar y componentes base. |
| Firebase Core | Inicializacion de Firebase antes de usar servicios. |
| Firebase Authentication | Registro, login, cierre de sesion y escucha de estado de usuario. |
| Cloud Firestore | Base de datos NoSQL para almacenar publicaciones. |
| image_picker | Seleccion de imagenes desde la galeria del dispositivo. |
| image | Redimensionamiento y compresion de imagenes. |
| Base64 | Representacion textual de imagenes para almacenarlas en Firestore. |

## 3. Organizacion general por capas

La aplicacion se organiza en carpetas para separar responsabilidades:

```text
lib/
  main.dart
  firebase_options.dart
  models/
  services/
  screens/
    auth/
    home/
    feed/
  widgets/
    auth/
    home/
    feed/
```

Cada capa cumple una funcion concreta:

| Capa | Carpeta | Responsabilidad |
| --- | --- | --- |
| Configuracion | `lib/main.dart`, `lib/firebase_options.dart` | Inicializar Firebase, definir tema, rutas y widget raiz. |
| Modelo | `lib/models/` | Representar entidades del dominio con clases Dart tipadas. |
| Servicios | `lib/services/` | Encapsular Firebase Auth, Firestore e imagenes Base64. |
| Pantallas | `lib/screens/` | Coordinar navegacion, estado principal y casos de uso. |
| Widgets | `lib/widgets/` | Dividir la interfaz en componentes pequenos y reutilizables. |

## 4. Flujo principal de ejecucion

```mermaid
flowchart TD
  A["main.dart inicializa Flutter y Firebase"] --> B["MaterialApp define tema y rutas"]
  B --> C["AuthGate escucha FirebaseAuth"]
  C --> D{"Hay usuario autenticado?"}
  D -->|"No"| E["AuthScreen muestra login o registro"]
  D -->|"Si"| F["Inicio muestra tarjeta de presentacion"]
  F --> G["Boton abre DetallePage"]
  G --> H["FeedPostStream escucha posts en Firestore"]
  H --> I["PostList renderiza PostCard"]
  G --> J["Nuevo post abre PostFormScreen"]
  I --> K["Editar post abre PostFormScreen con datos existentes"]
  I --> L["Eliminar post llama FirebasePostRepository"]
  I --> M["Like llama incremento atomico en Firestore"]
```

## 5. Flujo de autenticacion

La autenticacion se concentra en `AuthService` y se consume desde `AuthGate`, `LoginForm`, `RegisterForm` e `Inicio`.

1. El usuario abre la aplicacion.
2. `main.dart` inicializa Firebase.
3. `AuthGate` escucha `authStateChanges()`.
4. Si no hay usuario, se muestra `AuthScreen`.
5. `AuthScreen` contiene `AuthCard`, que alterna entre login y registro.
6. `LoginForm` llama `AuthService.signInWithEmail()`.
7. `RegisterForm` llama `AuthService.registerWithEmail()`.
8. Cuando Firebase confirma sesion, `AuthGate` muestra `Inicio`.
9. `Inicio` presenta los datos del usuario y permite abrir el feed.
10. El cierre de sesion llama `AuthService.signOut()`.

## 6. Flujo del CRUD de publicaciones

El CRUD se implementa con `FirebasePostRepository` como punto unico de acceso a Firestore.

| Operacion | Metodo | Archivo responsable |
| --- | --- | --- |
| Crear post | `createPost()` | `lib/services/firebase_post_repository.dart` |
| Leer posts en tiempo real | `streamPosts()` | `lib/services/firebase_post_repository.dart` |
| Actualizar post | `updatePost()` | `lib/services/firebase_post_repository.dart` |
| Eliminar post | `deletePost()` | `lib/services/firebase_post_repository.dart` |
| Dar like | `likePost()` | `lib/services/firebase_post_repository.dart` |

El screen `DetallePage` no habla directamente con Firestore. En su lugar, llama al repositorio. Esto evita codigo espagueti y permite explicar claramente la separacion entre UI y datos.

## 7. Manejo de imagenes Base64

El requisito del proyecto indica que las imagenes se almacenan en Base64. Para lograrlo:

1. `PostFormScreen` permite seleccionar una imagen usando `image_picker`.
2. La imagen seleccionada se previsualiza en pantalla usando bytes.
3. Antes de guardar, `xfileToBase64()` comprime la imagen.
4. El resultado se guarda en Firestore dentro del campo `imageBase64`.
5. `PostCard` convierte el texto Base64 nuevamente a bytes.
6. La imagen se muestra con `Image.memory()`.

El archivo clave es `lib/services/image_base64.dart`, porque reduce el peso de la imagen para evitar acercarse al limite de tamano por documento en Firestore.

## 8. Modelo de datos en Firestore

La coleccion principal es:

```text
posts
```

Cada documento de `posts` contiene:

| Campo | Tipo esperado | Descripcion |
| --- | --- | --- |
| `userId` | String | UID del usuario autenticado que creo el post. |
| `user` | String | Nombre visible del autor. |
| `userAvatar` | String | URL del avatar del autor, si existe. |
| `description` | String | Texto principal del post. |
| `imageBase64` | String o null | Imagen codificada en Base64. |
| `imageUrl` | String o null | Campo historico para compatibilidad con datos anteriores. |
| `likes` | Number | Cantidad de likes del post. |
| `createdAt` | Timestamp | Fecha de creacion desde el servidor. |
| `updatedAt` | Timestamp | Fecha de ultima actualizacion desde el servidor. |

## 9. Rutas de navegacion

Las rutas se definen en `lib/main.dart`:

| Ruta | Pantalla | Uso |
| --- | --- | --- |
| `/` | `AuthGate` | Punto de entrada que decide login o app autenticada. |
| `/home` | `Inicio` | Tarjeta de presentacion posterior al login. |
| `/feed` | `DetallePage` | Lista principal de publicaciones. |
| `/detalle` | `DetallePage` | Alias de compatibilidad con nombres anteriores. |

## 10. Referencia archivo por archivo

### `lib/main.dart`

Archivo de entrada de la aplicacion.

Responsabilidades:

- Ejecuta `WidgetsFlutterBinding.ensureInitialized()`.
- Inicializa Firebase con `Firebase.initializeApp()`.
- Lanza `MyApp`.
- Define `MaterialApp`, tema global y rutas.
- Centraliza colores, `ColorScheme`, `AppBarTheme` y botones.

Importancia en clase:

- Permite explicar que Firebase debe inicializarse antes de usar Auth o Firestore.
- Muestra como una app Flutter se organiza desde un widget raiz.
- Sirve para explicar rutas nombradas y tema global.

### `lib/firebase_options.dart`

Archivo generado por FlutterFire CLI.

Responsabilidades:

- Contiene las credenciales tecnicas de Firebase por plataforma.
- Expone `DefaultFirebaseOptions.currentPlatform`.
- Permite que Android, iOS, Web o escritorio usen la configuracion correcta.

Importancia en clase:

- No se escribe manualmente en condiciones normales.
- Se genera con FlutterFire CLI.
- Es obligatorio para inicializar Firebase correctamente.

### `lib/models/post.dart`

Modelo de dominio de una publicacion.

Responsabilidades:

- Define la clase `Post`.
- Declara campos como `id`, `user`, `userId`, `description`, `imageBase64`, `likes` y `createdAt`.
- Convierte objetos Dart a mapas con `toMap()`.
- Convierte documentos Firestore a objetos Dart con `Post.fromMap()`.
- Permite crear copias modificadas con `copyWith()`.

Importancia en clase:

- Evita manejar mapas sueltos en toda la aplicacion.
- Ayuda a explicar tipado, dominio e inmutabilidad.
- Es el contrato entre Firestore y la interfaz.

### `lib/services/auth_service.dart`

Servicio de autenticacion.

Responsabilidades:

- Encapsula `FirebaseAuth.instance`.
- Expone `authState` para saber si hay sesion activa.
- Expone `currentUser`.
- Implementa login con correo y contrasena.
- Implementa registro con correo, contrasena y nombre visible.
- Implementa cierre de sesion.

Importancia en clase:

- Evita que los widgets conozcan detalles internos de FirebaseAuth.
- Muestra el patron de servicio para aislar dependencias externas.
- Facilita pruebas y mantenimiento.

### `lib/services/firebase_post_repository.dart`

Repositorio de publicaciones.

Responsabilidades:

- Encapsula `FirebaseFirestore.instance`.
- Define acceso a la coleccion `posts`.
- Lee publicaciones en tiempo real con `streamPosts()`.
- Crea publicaciones con `createPost()`.
- Actualiza publicaciones con `updatePost()`.
- Elimina publicaciones con `deletePost()`.
- Incrementa likes con `likePost()`.

Importancia en clase:

- Es la pieza central del CRUD.
- Permite explicar Repository Pattern.
- Mantiene a los screens libres de consultas directas a Firestore.

### `lib/services/image_base64.dart`

Servicio utilitario para imagenes.

Responsabilidades:

- Recibe un `XFile` seleccionado desde galeria.
- Lee bytes originales.
- Decodifica la imagen con el paquete `image`.
- Redimensiona la imagen.
- Comprime en JPG.
- Convierte los bytes finales a Base64.
- Reintenta compresion si el resultado es demasiado grande.

Importancia en clase:

- Explica por que no conviene guardar imagenes pesadas directamente.
- Muestra una solucion practica para cumplir el requisito de Base64.
- Permite hablar del limite de tamano de documentos en Firestore.

### `lib/screens/auth/auth_gate.dart`

Pantalla compuerta de autenticacion.

Responsabilidades:

- Escucha el estado de sesion mediante `AuthService.authState`.
- Muestra loader mientras Firebase valida la sesion local.
- Muestra `Inicio` si hay usuario autenticado.
- Muestra `AuthScreen` si no hay usuario.
- Define `AuthScreen`, que alterna entre login y registro.

Importancia en clase:

- Explica autenticacion reactiva.
- Muestra como `StreamBuilder` responde a cambios de FirebaseAuth.
- Evita manejar navegacion manual innecesaria despues de login.

### `lib/screens/home/inicio.dart`

Pantalla de presentacion posterior al login.

Responsabilidades:

- Lee el usuario actual desde `FirebaseAuth.instance.currentUser`.
- Calcula nombre visible, correo y foto.
- Muestra una tarjeta de presentacion con `PresentationCard`.
- Permite abrir la lista de feeds.
- Permite cerrar sesion desde el AppBar.

Importancia en clase:

- Cumple el requisito de mostrar una tarjeta despues del login.
- Sirve como transicion clara entre autenticacion y CRUD.
- Refuerza el uso de widgets especializados.

### `lib/screens/feed/detalle_page_firebase.dart`

Pantalla principal del feed.

Responsabilidades:

- Contiene el estado principal de la lista de publicaciones.
- Usa `FirebasePostRepository` para consultar y modificar datos.
- Abre `PostFormScreen` para crear o editar.
- Confirma eliminacion con `AlertDialog`.
- Ejecuta likes.
- Controla cierre de sesion y navegacion a inicio.
- Renderiza `FeedAppBar`, `FeedHeader` y `FeedPostStream`.

Importancia en clase:

- Coordina el caso de uso principal sin mezclar toda la UI en un solo archivo.
- Demuestra como un screen debe orquestar, no dibujar todo.
- Conecta autenticacion, repositorio, navegacion y widgets.

### `lib/screens/feed/post_form_screen.dart`

Formulario reutilizable para crear y editar posts.

Responsabilidades:

- Recibe usuario autenticado y post opcional.
- Determina si esta creando o editando con `isEditing`.
- Maneja controlador de descripcion.
- Permite seleccionar imagen desde galeria.
- Permite quitar imagen.
- Previsualiza imagen nueva o existente.
- Convierte imagen nueva a Base64 antes de guardar.
- Llama `createPost()` o `updatePost()` segun el modo.
- Delega la UI a `PostFormAppBar` y `PostFormBody`.

Importancia en clase:

- Evita duplicar formularios de crear y editar.
- Permite explicar reutilizacion.
- Muestra separacion entre estado de formulario y widgets visuales.

### `lib/screens/feed/new_post_screen.dart`

Pantalla puente de compatibilidad.

Responsabilidades:

- Mantiene compatibilidad con codigo antiguo que navegue a `NewPostScreen`.
- Reutiliza `PostFormScreen` en modo creacion.
- Evita tener dos formularios distintos para el mismo proceso.

Importancia en clase:

- Explica como migrar codigo sin romper referencias existentes.
- Refuerza la idea de una unica fuente de verdad para formularios.

### `lib/widgets/auth/auth_card.dart`

Tarjeta contenedora de autenticacion.

Responsabilidades:

- Presenta visualmente el bloque de login o registro.
- Recibe `isLogin` para decidir que formulario mostrar.
- Recibe `onToggleMode` para cambiar entre login y registro.
- Mantiene la UI de autenticacion fuera del screen.

Importancia en clase:

- Demuestra composicion de widgets.
- Reduce longitud de `AuthScreen`.

### `lib/widgets/auth/login_form.dart`

Formulario de inicio de sesion.

Responsabilidades:

- Captura correo y contrasena.
- Valida datos del formulario.
- Llama `AuthService.signInWithEmail()`.
- Maneja estado de carga y errores.
- Permite alternar hacia registro.

Importancia en clase:

- Permite explicar `Form`, `TextFormField`, validadores y llamadas asincronas.
- Muestra como consumir un servicio desde un widget.

### `lib/widgets/auth/register_form.dart`

Formulario de registro.

Responsabilidades:

- Captura nombre, correo y contrasena.
- Valida los campos.
- Llama `AuthService.registerWithEmail()`.
- Guarda el `displayName` del usuario.
- Permite alternar hacia login.

Importancia en clase:

- Explica creacion de usuarios en FirebaseAuth.
- Muestra como enriquecer el perfil con nombre visible.

### `lib/widgets/auth/auth_validators.dart`

Archivo de validadores de autenticacion.

Responsabilidades:

- Centraliza validaciones de nombre, correo y contrasena.
- Evita repetir reglas en `LoginForm` y `RegisterForm`.
- Hace que los formularios sean mas legibles.

Importancia en clase:

- Muestra buenas practicas para no duplicar logica.
- Facilita cambiar reglas de validacion en un solo lugar.

### `lib/widgets/home/presentation_card.dart`

Tarjeta de presentacion del usuario.

Responsabilidades:

- Muestra avatar, nombre y correo.
- Muestra boton para abrir el feed.
- Encapsula la parte visual de la pantalla `Inicio`.

Importancia en clase:

- Cumple el requisito visual posterior al login.
- Mantiene `Inicio` corto y entendible.

### `lib/widgets/feed/feed_app_bar.dart`

Barra superior del feed.

Responsabilidades:

- Muestra titulo del feed.
- Permite volver a la pantalla de presentacion.
- Permite cerrar sesion.
- Centraliza acciones superiores del feed.

Importancia en clase:

- Separa navegacion visual de la logica del screen.
- Permite reutilizar o modificar el AppBar sin tocar el feed completo.

### `lib/widgets/feed/feed_header.dart`

Encabezado visual del feed.

Responsabilidades:

- Saluda al usuario autenticado.
- Presenta el contexto de la lista de publicaciones.
- Mejora la apariencia de la pantalla principal.

Importancia en clase:

- Muestra como mejorar UI sin sobrecargar el screen.
- Ayuda a explicar jerarquia visual.

### `lib/widgets/feed/feed_post_stream.dart`

Widget que escucha publicaciones en tiempo real.

Responsabilidades:

- Recibe un `Stream<List<Post>>`.
- Usa `StreamBuilder` para reaccionar a Firestore.
- Muestra loading, error, estado vacio o lista.
- Delega la lista a `PostList`.

Importancia en clase:

- Es clave para explicar programacion reactiva.
- Permite ver cambios en Firestore sin recargar manualmente.

### `lib/widgets/feed/feed_message.dart`

Widget para mensajes de estado.

Responsabilidades:

- Muestra estado vacio.
- Muestra errores de carga.
- Reutiliza icono, titulo y mensaje.

Importancia en clase:

- Evita repetir pantallas de error o vacio.
- Mejora la experiencia del usuario.

### `lib/widgets/feed/post_list.dart`

Lista de publicaciones.

Responsabilidades:

- Recibe la lista de `Post`.
- Recibe el usuario actual.
- Determina que post pertenece al usuario.
- Renderiza un `PostCard` por cada publicacion.
- Conecta callbacks de like, editar y eliminar.

Importancia en clase:

- Separa la construccion de listas del screen principal.
- Facilita explicar `ListView.builder`.

### `lib/widgets/feed/post_card.dart`

Tarjeta visual de una publicacion.

Responsabilidades:

- Muestra autor, avatar, fecha relativa, descripcion, imagen y likes.
- Decodifica imagen Base64 para mostrarla con `Image.memory()`.
- Muestra menu de editar/eliminar si el post pertenece al usuario.
- Muestra fallback si la imagen no se puede cargar.
- Mantiene compatibilidad con `imageUrl` para datos antiguos.

Importancia en clase:

- Es el componente visual mas representativo del feed.
- Permite explicar widgets privados internos como `_PostHeader` y `_PostImage`.
- Demuestra como dividir un widget complejo en subwidgets.

### `lib/widgets/feed/post_form_app_bar.dart`

Barra superior del formulario de post.

Responsabilidades:

- Cambia textos segun modo crear o editar.
- Muestra accion de guardar.
- Puede bloquear la accion cuando esta cargando.

Importancia en clase:

- Separa controles superiores del formulario.
- Permite que `PostFormScreen` conserve menos codigo visual.

### `lib/widgets/feed/post_form_body.dart`

Cuerpo principal del formulario.

Responsabilidades:

- Organiza los campos y controles del formulario.
- Integra encabezado de autor, descripcion, selector de imagen, preview y boton de guardado.
- Recibe callbacks desde `PostFormScreen`.

Importancia en clase:

- Es el ejemplo mas claro de extraccion de UI a widgets.
- Evita que el screen se convierta en un archivo largo y dificil de mantener.

### `lib/widgets/feed/post_description_field.dart`

Campo de descripcion del post.

Responsabilidades:

- Renderiza el `TextFormField` de descripcion.
- Valida que el texto no este vacio.
- Aplica estilo visual coherente con el formulario.

Importancia en clase:

- Permite explicar componentes de formulario reutilizables.
- Centraliza validacion del texto del post.

### `lib/widgets/feed/post_form_author_header.dart`

Encabezado del autor dentro del formulario.

Responsabilidades:

- Muestra avatar o inicial del usuario.
- Muestra nombre del autor.
- Da contexto de quien esta creando o editando.

Importancia en clase:

- Mejora la experiencia del formulario.
- Separa informacion del autor de la logica de guardado.

### `lib/widgets/feed/post_image_picker_button.dart`

Boton para seleccionar imagen.

Responsabilidades:

- Permite abrir la galeria.
- Comunica visualmente la accion de escoger imagen.
- Puede adaptar texto o estado segun el formulario.

Importancia en clase:

- Extrae una accion concreta a un widget pequeno.
- Facilita modificar el estilo del boton sin tocar la pantalla completa.

### `lib/widgets/feed/post_image_preview.dart`

Previsualizacion de imagen del formulario.

Responsabilidades:

- Muestra la imagen seleccionada o existente.
- Permite quitar la imagen.
- Mantiene proporcion visual estable.

Importancia en clase:

- Ayuda a explicar trabajo con `Uint8List`.
- Muestra retroalimentacion inmediata antes de guardar.

### `lib/widgets/feed/post_submit_button.dart`

Boton principal del formulario.

Responsabilidades:

- Ejecuta la accion de guardar.
- Cambia texto segun crear o editar.
- Muestra estado de carga cuando se esta guardando.

Importancia en clase:

- Refuerza buenas practicas de UX.
- Evita multiples envios mientras Firestore responde.

## 11. Buenas practicas aplicadas

- Separacion por capas.
- Uso de servicios para Firebase.
- Uso de repositorio para Firestore.
- Uso de modelo tipado `Post`.
- Widgets pequenos para evitar screens extensos.
- Formulario reutilizable para crear y editar.
- Imagenes comprimidas antes de convertir a Base64.
- Escucha reactiva de autenticacion y publicaciones.
- Manejo de estados de carga, error y lista vacia.
- Tema global centralizado en `main.dart`.
- Comentarios pedagogicos en los archivos principales.

## 12. Orden recomendado para explicar en clase

1. Mostrar la estructura de carpetas.
2. Explicar `main.dart` y la inicializacion de Firebase.
3. Explicar `firebase_options.dart` como archivo generado.
4. Explicar el modelo `Post`.
5. Explicar `AuthService` y el flujo de login/registro.
6. Explicar `AuthGate` y la navegacion segun sesion.
7. Mostrar `Inicio` y `PresentationCard`.
8. Explicar `FirebasePostRepository` como CRUD.
9. Mostrar `DetallePage` como coordinador del feed.
10. Explicar `FeedPostStream`, `PostList` y `PostCard`.
11. Explicar `PostFormScreen` para crear y editar.
12. Explicar `image_base64.dart` y el almacenamiento de imagenes.
13. Ejecutar la aplicacion y probar crear, editar, eliminar y dar like.

## 13. Guion corto de presentacion

Esta implementacion construye un feed de publicaciones con Flutter y Firebase. La aplicacion inicia en `main.dart`, donde se inicializa Firebase y se definen rutas y tema visual. Luego `AuthGate` escucha el estado de autenticacion. Si no existe sesion, se muestra login o registro; si existe sesion, se muestra una tarjeta de presentacion del usuario.

Desde la tarjeta de presentacion se navega al feed. La pantalla del feed no consulta Firestore directamente, sino que usa `FirebasePostRepository`. Este repositorio implementa las operaciones de crear, leer, actualizar, eliminar y dar like. Las publicaciones llegan en tiempo real mediante streams de Firestore.

Para crear o editar publicaciones se usa un unico formulario: `PostFormScreen`. Este formulario recibe un post opcional. Si el post es nulo, crea una publicacion nueva; si el post existe, modifica la publicacion. Las imagenes se seleccionan desde la galeria, se comprimen, se convierten a Base64 y se almacenan en Firestore.

La interfaz esta dividida en widgets pequenos. Esto evita codigo espagueti en los screens y facilita que cada archivo tenga una responsabilidad clara. La arquitectura permite avanzar paso a paso: primero autenticacion, luego presentacion, despues lectura del feed y finalmente CRUD completo.

## 14. Reglas sugeridas de Firestore para clase

Estas reglas son una base pedagogica para permitir que solo usuarios autenticados lean y escriban publicaciones. Para produccion se recomienda endurecerlas segun el caso real.

```text
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    match /posts/{postId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null
        && request.resource.data.userId == request.auth.uid;
      allow update, delete: if request.auth != null
        && resource.data.userId == request.auth.uid;
    }
  }
}
```

## 15. Checklist de demostracion

- Registrar usuario nuevo.
- Cerrar sesion.
- Iniciar sesion con usuario existente.
- Ver tarjeta de presentacion.
- Abrir lista de feeds.
- Crear post con descripcion e imagen.
- Ver el post en tiempo real.
- Dar like al post.
- Editar descripcion o imagen.
- Eliminar post propio.
- Confirmar que un usuario solo ve opciones de editar/eliminar en sus propios posts.

## 16. Ideas para evaluacion academica

| Criterio | Evidencia esperada |
| --- | --- |
| Arquitectura | Carpetas separadas por modelos, servicios, screens y widgets. |
| Autenticacion | Login, registro y cierre de sesion conectados a Firebase. |
| CRUD | Crear, listar, editar y eliminar publicaciones en Firestore. |
| Imagenes | Seleccion, compresion, Base64 y visualizacion desde memoria. |
| UI | Feed legible, formulario claro y tarjeta de presentacion. |
| Mantenibilidad | Screens cortos y widgets reutilizables. |
| Documentacion | Comentarios en codigo y wiki de implementacion. |

## 17. Explicacion detallada basada en el codigo implementado

Esta seccion profundiza en la implementacion real archivo por archivo, indicando clases, atributos, metodos, parametros, callbacks y relacion directa entre artefactos.

## 18. Detalle del arranque de la aplicacion

### Archivo: `lib/main.dart`

El archivo `main.dart` cumple tres tareas centrales: preparar Flutter, inicializar Firebase y configurar la aplicacion Material.

#### Funcion `main()`

```dart
Future<void> main() async
```

Esta funcion es asincrona porque Firebase debe inicializarse antes de dibujar la aplicacion. El orden importa:

| Paso | Codigo | Explicacion |
| --- | --- | --- |
| 1 | `WidgetsFlutterBinding.ensureInitialized()` | Garantiza que Flutter pueda comunicarse con codigo nativo antes de usar Firebase. |
| 2 | `Firebase.initializeApp(...)` | Conecta la app con el proyecto Firebase configurado. |
| 3 | `runApp(const MyApp())` | Entrega el control de la UI al widget raiz. |

#### Clase `MyApp`

```dart
class MyApp extends StatelessWidget
```

`MyApp` es `StatelessWidget` porque no guarda estado propio. Su funcion es declarar la configuracion global.

Elementos importantes dentro de `MaterialApp`:

| Propiedad | Funcion |
| --- | --- |
| `title` | Define el nombre logico de la aplicacion. |
| `debugShowCheckedModeBanner` | Oculta la etiqueta de debug. |
| `theme` | Centraliza colores y estilos Material 3. |
| `initialRoute` | Indica que la app inicia en `/`. |
| `routes` | Declara el mapa de navegacion por nombre. |

#### Tema visual

El tema se define con:

```dart
ThemeData(
  colorScheme: ColorScheme.fromSeed(...),
  scaffoldBackgroundColor: const Color(0xFFF4F7FB),
  useMaterial3: true,
)
```

Este bloque es clave porque evita que cada pantalla defina estilos desde cero. La aplicacion usa una paleta base azul, verde y naranja, con fondo claro. Por eso el feed y el formulario se ven coherentes.

#### Rutas

| Ruta | Widget | Momento en que se usa |
| --- | --- | --- |
| `/` | `AuthGate` | Siempre al iniciar o despues de cerrar sesion. |
| `/home` | `Inicio` | Despues del login, como tarjeta de presentacion. |
| `/feed` | `DetallePage` | Cuando el usuario abre la lista de feeds. |
| `/detalle` | `DetallePage` | Alias para mantener compatibilidad con versiones anteriores. |

## 19. Detalle del modelo de dominio

### Archivo: `lib/models/post.dart`

Este archivo define la clase `Post`, que representa una publicacion dentro de Flutter.

#### Clase `Post`

```dart
class Post
```

La clase es inmutable porque todos sus atributos son `final`. Esto significa que un post no se modifica directamente; si se necesita cambiar algo, se crea una nueva instancia.

#### Atributos principales

| Atributo | Tipo | Uso en la aplicacion |
| --- | --- | --- |
| `id` | `String` | Identifica el documento de Firestore. |
| `user` | `String` | Nombre visible del autor en la tarjeta. |
| `userId` | `String` | UID de FirebaseAuth; permite saber si el post pertenece al usuario actual. |
| `userAvatar` | `String` | URL de foto del autor, si existe. |
| `description` | `String` | Texto escrito por el usuario. |
| `imageUrl` | `String?` | Compatibilidad con datos antiguos guardados por URL. |
| `imageBase64` | `String?` | Imagen principal del post en Base64. |
| `likes` | `int` | Contador visual de likes. |
| `createdAt` | `DateTime?` | Fecha de publicacion convertida desde Firestore. |

#### Getter `hasBase64Image`

```dart
bool get hasBase64Image => imageBase64 != null && imageBase64!.isNotEmpty;
```

Este getter permite preguntar si el post tiene imagen Base64 sin repetir la misma condicion en diferentes lugares.

#### Metodo `toMap()`

```dart
Map<String, dynamic> toMap()
```

Convierte el objeto `Post` a un mapa compatible con Firestore. Aunque el repositorio crea documentos directamente, este metodo sirve para mantener una conversion estandar del modelo.

#### Factory `Post.fromMap()`

```dart
factory Post.fromMap(String id, Map<String, dynamic> map)
```

Este constructor transforma un documento de Firestore en un objeto `Post`.

Ejemplo del flujo:

```text
Documento Firestore -> Map<String, dynamic> -> Post.fromMap() -> Post tipado
```

Este paso es importante porque la interfaz no trabaja con mapas sueltos. La interfaz recibe objetos `Post`, mas claros y seguros.

#### Metodo `copyWith()`

```dart
Post copyWith(...)
```

Permite crear una copia del post cambiando solo algunos campos. Es util en arquitecturas donde se actualizan estados locales sin mutar el objeto original.

#### Metodos privados `_readInt()` y `_readDate()`

Estos metodos hacen que el modelo sea tolerante a datos reales de Firestore:

| Metodo | Problema que resuelve |
| --- | --- |
| `_readInt(dynamic value)` | Firestore podria entregar `int`, `double`, `num` o `null`. |
| `_readDate(dynamic value)` | Firestore entrega fechas como `Timestamp`, pero pruebas locales pueden usar `DateTime`. |

## 20. Detalle de autenticacion

### Archivo: `lib/services/auth_service.dart`

Este servicio encapsula FirebaseAuth para que los widgets no dependan directamente de la API de Firebase.

#### Atributo privado `_auth`

```dart
final FirebaseAuth _auth = FirebaseAuth.instance;
```

Es privado porque ninguna clase externa deberia modificar directamente la instancia de FirebaseAuth. El acceso se hace mediante metodos controlados.

#### Getter `authState`

```dart
Stream<User?> get authState => _auth.authStateChanges();
```

Este stream emite:

| Valor emitido | Significado |
| --- | --- |
| `User` | Hay usuario autenticado. |
| `null` | No hay sesion activa. |

`AuthGate` usa este stream para decidir que pantalla mostrar.

#### Metodo `signInWithEmail()`

```dart
Future<UserCredential> signInWithEmail({
  required String email,
  required String password,
})
```

Recibe correo y contrasena. Luego llama:

```dart
_auth.signInWithEmailAndPassword(...)
```

Si las credenciales son correctas, Firebase abre sesion y `authStateChanges()` notifica automaticamente a `AuthGate`.

#### Metodo `registerWithEmail()`

```dart
Future<UserCredential> registerWithEmail({
  required String email,
  required String password,
  required String displayName,
})
```

Este metodo hace mas que crear la cuenta:

1. Crea el usuario con correo y contrasena.
2. Limpia espacios del nombre con `trim()`.
3. Actualiza el perfil usando `updateDisplayName()`.
4. Recarga el usuario con `reload()`.
5. Retorna la credencial.

Este detalle es importante porque el nombre del usuario se reutiliza en la tarjeta de presentacion y en el autor del post.

#### Metodo `signOut()`

```dart
Future<void> signOut()
```

Cierra la sesion local de Firebase. Al cerrarse, `AuthGate` vuelve a recibir `null` y muestra la pantalla de autenticacion.

### Archivo: `lib/screens/auth/auth_gate.dart`

`AuthGate` es la compuerta de entrada de la aplicacion.

#### Clase `AuthGate`

```dart
class AuthGate extends StatelessWidget
```

No guarda estado manual porque el estado real viene desde FirebaseAuth mediante un stream.

#### Uso de `StreamBuilder<User?>`

```dart
StreamBuilder<User?>(
  stream: _authService.authState,
  builder: (context, snapshot) { ... }
)
```

Casos que maneja:

| Estado | UI que muestra |
| --- | --- |
| `ConnectionState.waiting` | `CircularProgressIndicator` |
| `snapshot.hasData == true` | `Inicio` |
| `snapshot.hasData == false` | `AuthScreen` |

#### Clase `AuthScreen`

`AuthScreen` es `StatefulWidget` porque necesita alternar entre login y registro.

Variable clave:

```dart
bool _isLogin = true;
```

Cuando `_isLogin` vale `true`, se muestra `LoginForm`. Cuando vale `false`, se muestra `RegisterForm`.

Metodo:

```dart
void _toggleMode()
```

Este metodo invierte el valor de `_isLogin` usando `setState()`, por lo que Flutter reconstruye la pantalla.

### Archivo: `lib/widgets/auth/auth_card.dart`

`AuthCard` es el contenedor visual de autenticacion.

Entradas:

| Propiedad | Tipo | Uso |
| --- | --- | --- |
| `isLogin` | `bool` | Decide si se muestra login o registro. |
| `onToggleMode` | `VoidCallback` | Cambia entre formularios. |

Elemento importante:

```dart
AnimatedSwitcher(
  duration: const Duration(milliseconds: 250),
  child: isLogin
      ? const LoginForm(key: ValueKey('login'))
      : const RegisterForm(key: ValueKey('register')),
)
```

`AnimatedSwitcher` mejora la experiencia visual al alternar formularios sin mezclar la logica dentro del screen.

### Archivo: `lib/widgets/auth/login_form.dart`

`LoginForm` es un `StatefulWidget` porque maneja controladores, carga y visibilidad de contrasena.

#### Estado interno

| Variable | Funcion |
| --- | --- |
| `_formKey` | Permite validar el formulario. |
| `_emailController` | Lee el correo escrito. |
| `_passwordController` | Lee la contrasena escrita. |
| `_authService` | Ejecuta el login en Firebase. |
| `_loading` | Bloquea el boton mientras Firebase responde. |
| `_obscurePassword` | Alterna ver u ocultar contrasena. |

#### Metodo `_submit()`

Flujo:

1. Valida el formulario con `_formKey.currentState!.validate()`.
2. Activa `_loading`.
3. Llama `signInWithEmail()`.
4. Captura `FirebaseAuthException`.
5. Apaga `_loading` si el widget sigue montado.

### Archivo: `lib/widgets/auth/register_form.dart`

Tiene una estructura similar a `LoginForm`, pero agrega nombre completo.

#### Estado interno adicional

```dart
final _nameController = TextEditingController();
```

Este controlador captura el nombre que luego se envia como `displayName`.

#### Metodo `_submit()`

Flujo:

1. Valida nombre, correo y contrasena.
2. Activa `_loading`.
3. Llama `registerWithEmail()`.
4. Firebase crea usuario y actualiza nombre visible.
5. Captura errores de FirebaseAuth.
6. Libera el estado de carga.

### Archivo: `lib/widgets/auth/auth_validators.dart`

Este archivo evita repetir validaciones.

| Funcion | Regla |
| --- | --- |
| `validateRequiredName()` | El nombre no puede estar vacio. |
| `validateEmail()` | El correo debe tener contenido, `@` y punto. |
| `validatePassword()` | La contrasena debe tener minimo 6 caracteres. |

## 21. Detalle de la pantalla de presentacion

### Archivo: `lib/screens/home/inicio.dart`

La pantalla `Inicio` aparece despues del login.

#### Datos que obtiene

```dart
final user = FirebaseAuth.instance.currentUser;
```

A partir del usuario calcula:

| Variable | Fuente | Fallback |
| --- | --- | --- |
| `displayName` | `user.displayName` | Parte inicial del correo o `Usuario`. |
| `email` | `user.email` | `Sin correo registrado`. |
| `photoUrl` | `user.photoURL` | Cadena vacia. |

#### Navegacion hacia el feed

```dart
onOpenFeed: () => Navigator.pushNamed(context, '/feed')
```

Este callback se pasa a `PresentationCard`, por lo tanto la tarjeta no sabe de rutas. Solo ejecuta una accion externa.

### Archivo: `lib/widgets/home/presentation_card.dart`

#### Clase `PresentationCard`

Entradas:

| Propiedad | Tipo | Uso |
| --- | --- | --- |
| `displayName` | `String` | Nombre que se muestra en grande. |
| `email` | `String` | Correo visible. |
| `photoUrl` | `String` | Imagen del avatar si existe. |
| `onOpenFeed` | `VoidCallback` | Accion del boton principal. |

#### Comportamiento del avatar

Si `photoUrl` tiene valor, se usa:

```dart
NetworkImage(photoUrl)
```

Si no hay foto, muestra la primera letra del nombre:

```dart
displayName.characters.first.toUpperCase()
```

#### Clase `PresentationInfoRow`

Subwidget reutilizable que muestra informacion academica:

- Programa.
- Asignatura.
- Proyecto.

Este subwidget demuestra composicion: una tarjeta grande se divide en filas pequenas reutilizables.

## 22. Detalle del repositorio CRUD

### Archivo: `lib/services/firebase_post_repository.dart`

Este repositorio es el puente entre Flutter y Firestore.

#### Atributo `_db`

```dart
final FirebaseFirestore _db = FirebaseFirestore.instance;
```

Representa la conexion con la base de datos.

#### Getter `_posts`

```dart
CollectionReference<Map<String, dynamic>> get _posts =>
    _db.collection('posts');
```

Centraliza el nombre de la coleccion. Si luego se cambia `posts` por otro nombre, se modifica en un solo lugar.

#### Metodo `streamPosts()`

```dart
Stream<List<Post>> streamPosts({int limit = 50})
```

Operacion de lectura en tiempo real.

Flujo interno:

```text
posts
  -> orderBy('createdAt', descending: true)
  -> limit(50)
  -> snapshots()
  -> map(documentos a Post)
```

La ventaja de `snapshots()` es que Firestore notifica automaticamente cuando alguien crea, edita o elimina un post.

#### Metodo `createPost()`

```dart
Future<void> createPost({
  required String userId,
  required String userName,
  required String userAvatar,
  required String description,
  String? imageBase64,
})
```

Este metodo crea un documento nuevo con:

- Identidad del usuario.
- Nombre visible.
- Avatar.
- Descripcion.
- Imagen Base64.
- Likes en cero.
- Fechas de servidor.

Uso de fechas:

```dart
FieldValue.serverTimestamp()
```

Esto evita depender del reloj del celular del estudiante.

#### Metodo `updatePost()`

```dart
Future<void> updatePost({
  required String postId,
  required String description,
  String? imageBase64,
})
```

Solo actualiza campos editables:

- `description`.
- `imageBase64`.
- `updatedAt`.

No modifica `userId`, `user`, `likes` ni `createdAt`, porque esos datos no deben cambiar durante una edicion normal.

#### Metodo `deletePost()`

```dart
Future<void> deletePost(String postId)
```

Elimina el documento completo en Firestore usando:

```dart
_posts.doc(postId).delete()
```

#### Metodo `likePost()`

```dart
Future<void> likePost(String postId)
```

Incrementa likes con:

```dart
FieldValue.increment(1)
```

Esto es importante porque es una operacion atomica. Si dos usuarios dan like al mismo tiempo, Firestore suma correctamente ambos incrementos.

## 23. Detalle de la lista de feeds

### Archivo: `lib/screens/feed/detalle_page_firebase.dart`

`DetallePage` es el coordinador del feed. No dibuja todos los detalles visuales, sino que conecta servicios, navegacion y callbacks.

#### Estado principal

```dart
final FirebasePostRepository _repository = FirebasePostRepository();
```

Esta instancia permite llamar las operaciones CRUD.

#### Metodo `_openForm({Post? post})`

Este metodo abre el formulario en modo crear o editar.

| Caso | Valor de `post` | Resultado |
| --- | --- | --- |
| Crear | `null` | `PostFormScreen` abre vacio. |
| Editar | Objeto `Post` | `PostFormScreen` carga datos existentes. |

Antes de abrir el formulario valida:

```dart
final user = FirebaseAuth.instance.currentUser;
```

Si no hay usuario, muestra un mensaje y no permite publicar.

#### Metodo `_likePost(String postId)`

Llama:

```dart
_repository.likePost(postId)
```

Captura errores para evitar que la app se cierre si Firestore falla.

#### Metodo `_confirmDelete(Post post)`

Abre un `AlertDialog` antes de eliminar.

Flujo:

1. Muestra dialogo.
2. Si el usuario cancela, no hace nada.
3. Si confirma, llama `_deletePost(post.id)`.

#### Metodo `_deletePost(String postId)`

Llama al repositorio y muestra un `SnackBar` de exito o error.

#### Metodo `_signOut()`

1. Cierra sesion con `AuthService().signOut()`.
2. Verifica `mounted`.
3. Limpia la pila de navegacion:

```dart
Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false)
```

Esto impide volver al feed con el boton atras despues de cerrar sesion.

#### Metodo `_displayName(User user)`

Decide que nombre mostrar:

1. Usa `displayName` si existe.
2. Si no existe, usa correo.
3. Si tampoco hay correo, usa `Usuario`.

#### Metodo `build()`

Renderiza:

| Widget | Funcion |
| --- | --- |
| `FeedAppBar` | Acciones superiores: volver a presentacion y cerrar sesion. |
| `DecoratedBox` | Fondo con gradiente suave. |
| `FeedHeader` | Saludo personalizado. |
| `FeedPostStream` | Escucha y muestra publicaciones. |
| `FloatingActionButton.extended` | Abre formulario para crear post. |

### Archivo: `lib/widgets/feed/feed_app_bar.dart`

`FeedAppBar` implementa `PreferredSizeWidget` porque Flutter exige este contrato para usar widgets personalizados como `appBar`.

Entradas:

| Propiedad | Tipo | Uso |
| --- | --- | --- |
| `onGoHome` | `VoidCallback` | Navega a la tarjeta de presentacion. |
| `onSignOut` | `VoidCallback` | Cierra la sesion. |

### Archivo: `lib/widgets/feed/feed_header.dart`

Recibe:

```dart
final String displayName;
```

Muestra un banner con gradiente y saludo:

```text
Hola, nombre_del_usuario
```

Su responsabilidad es visual; no consulta Firebase ni Firestore.

### Archivo: `lib/widgets/feed/feed_post_stream.dart`

Este widget recibe el stream desde `DetallePage`.

Entradas:

| Propiedad | Tipo |
| --- | --- |
| `postsStream` | `Stream<List<Post>>` |
| `currentUser` | `User?` |
| `onLike` | `ValueChanged<String>` |
| `onEdit` | `ValueChanged<Post>` |
| `onDelete` | `ValueChanged<Post>` |

Estados que maneja:

| Estado | Widget |
| --- | --- |
| Cargando | `CircularProgressIndicator` |
| Error | `FeedMessage` con icono de error |
| Lista vacia | `FeedMessage` con mensaje de crear primer post |
| Datos disponibles | `PostList` |

### Archivo: `lib/widgets/feed/feed_message.dart`

Recibe icono, titulo y mensaje. Se usa para estado vacio y errores.

Esta decision evita duplicar contenedores visuales para cada estado.

### Archivo: `lib/widgets/feed/post_list.dart`

`PostList` usa `ListView.builder`, adecuado para listas porque construye elementos bajo demanda.

Logica clave:

```dart
final isOwner = currentUser?.uid == post.userId;
```

Esto determina si el post pertenece al usuario autenticado.

Luego crea cada tarjeta:

```dart
PostCard(
  post: post,
  isOwner: isOwner,
  onLike: () => onLike(post.id),
  onEdit: isOwner ? () => onEdit(post) : null,
  onDelete: isOwner ? () => onDelete(post) : null,
)
```

Si el usuario no es propietario, `onEdit` y `onDelete` se envian como `null`.

### Archivo: `lib/widgets/feed/post_card.dart`

`PostCard` representa una publicacion individual.

#### Entradas

| Propiedad | Tipo | Uso |
| --- | --- | --- |
| `post` | `Post` | Datos de la publicacion. |
| `isOwner` | `bool` | Define si se muestran editar/eliminar. |
| `onLike` | `VoidCallback?` | Accion de like. |
| `onEdit` | `VoidCallback?` | Accion de editar. |
| `onDelete` | `VoidCallback?` | Accion de eliminar. |

#### Metodo `_bytesFromBase64()`

```dart
Uint8List? _bytesFromBase64(String? value)
```

Convierte el texto Base64 a bytes. Si el texto esta vacio o corrupto, retorna `null` para evitar errores visuales.

#### Metodo `_timeAgo()`

Convierte `DateTime` en texto amigable:

| Diferencia | Texto |
| --- | --- |
| Menos de 1 minuto | `Publicado ahora` |
| Menos de 1 hora | `Hace X min` |
| Menos de 1 dia | `Hace X h` |
| Mas de 1 dia | `Hace X d` |

#### Subwidgets internos

| Subwidget | Funcion |
| --- | --- |
| `_PostHeader` | Muestra autor, fecha y menu de acciones. |
| `_PostAvatar` | Muestra foto o inicial del autor. |
| `_PostActions` | Muestra like y etiqueta de propietario. |
| `_PostImage` | Renderiza imagen desde Base64 usando `Image.memory`. |
| `_PostNetworkImage` | Renderiza imagen antigua desde URL. |
| `_ImageFallback` | Muestra icono si la imagen falla. |

#### Menu de propietario

Solo aparece si `isOwner` es `true`. Las opciones son:

- Editar.
- Eliminar.

Esto refuerza una regla de negocio: el usuario solo puede administrar sus propias publicaciones desde la interfaz.

## 24. Detalle del formulario crear/editar

### Archivo: `lib/screens/feed/post_form_screen.dart`

`PostFormScreen` es reutilizable para crear y editar.

#### Entradas del widget

| Propiedad | Tipo | Uso |
| --- | --- | --- |
| `post` | `Post?` | Si es `null`, crea. Si tiene valor, edita. |
| `userId` | `String` | UID del usuario autenticado. |
| `userName` | `String` | Nombre visible del autor. |
| `userAvatar` | `String` | Foto del autor. |

#### Getter `isEditing`

```dart
bool get isEditing => post != null;
```

Este getter evita repetir `post != null` en todo el codigo.

#### Estado interno

| Variable | Funcion |
| --- | --- |
| `_formKey` | Valida el formulario. |
| `_descriptionController` | Controla el texto de descripcion. |
| `_picker` | Abre la galeria con `image_picker`. |
| `_repository` | Guarda o actualiza en Firestore. |
| `_pickedImage` | Imagen nueva seleccionada. |
| `_previewBytes` | Bytes para previsualizar. |
| `_currentImageBase64` | Imagen existente cuando se edita. |
| `_saving` | Bloquea acciones mientras guarda. |

#### Metodo `initState()`

Cuando se edita un post:

1. Carga la descripcion existente.
2. Guarda el Base64 existente.
3. Decodifica Base64 a bytes para mostrar preview.

Cuando se crea un post:

1. La descripcion queda vacia.
2. No hay imagen previa.

#### Metodo `_pickImage()`

Flujo:

1. Abre galeria con `ImageSource.gallery`.
2. Si el usuario cancela, termina.
3. Lee bytes con `readAsBytes()`.
4. Guarda `XFile` en `_pickedImage`.
5. Guarda bytes en `_previewBytes`.
6. Limpia `_currentImageBase64` porque ahora hay imagen nueva.

#### Metodo `_removeImage()`

Elimina imagen nueva y existente:

```dart
_pickedImage = null;
_previewBytes = null;
_currentImageBase64 = null;
```

Esto permite guardar un post sin imagen.

#### Metodo `_savePost()`

Es el metodo central del formulario.

Flujo:

1. Evita doble envio si `_saving` ya es `true`.
2. Valida el formulario.
3. Activa estado de carga.
4. Resuelve la imagen Base64.
5. Si esta editando, llama `_updatePost()`.
6. Si esta creando, llama `_createPost()`.
7. Muestra mensaje de exito.
8. Vuelve al feed con `Navigator.pop(context)`.
9. En `finally`, apaga el estado de carga.

#### Metodo `_resolveImageBase64()`

Decide que imagen guardar:

| Caso | Resultado |
| --- | --- |
| No hay imagen nueva | Conserva `_currentImageBase64`. |
| Hay imagen nueva | Llama `xfileToBase64()`. |
| Se quito imagen | Retorna `null`. |

#### Metodo `_decodeBase64()`

Convierte Base64 existente a bytes para mostrar preview al editar. Si el Base64 esta danado, retorna `null`.

### Archivo: `lib/services/image_base64.dart`

#### Funcion `xfileToBase64()`

```dart
Future<String> xfileToBase64(
  XFile xfile, {
  int maxWidth = 900,
  int quality = 68,
  int maxBase64Length = 850000,
})
```

Parametros:

| Parametro | Significado |
| --- | --- |
| `xfile` | Imagen seleccionada desde galeria. |
| `maxWidth` | Ancho maximo de redimensionamiento. |
| `quality` | Calidad JPG inicial. |
| `maxBase64Length` | Tamano maximo recomendado del texto Base64. |

Flujo:

1. Lee bytes originales.
2. Decodifica imagen.
3. Si no puede decodificar, retorna Base64 directo.
4. Calcula ancho objetivo.
5. Comprime hasta 6 intentos.
6. En cada intento reduce ancho y calidad.
7. Retorna Base64 comprimido.

Esta funcion es muy importante para clase porque muestra una restriccion real: Firestore no esta pensado para almacenar imagenes grandes. Guardar Base64 funciona para ejercicios academicos, pero se debe controlar el tamano.

### Archivo: `lib/widgets/feed/post_form_body.dart`

`PostFormBody` contiene la interfaz completa del formulario, pero no guarda en Firestore. Recibe datos y callbacks desde `PostFormScreen`.

Entradas:

| Propiedad | Tipo |
| --- | --- |
| `formKey` | `GlobalKey<FormState>` |
| `descriptionController` | `TextEditingController` |
| `userName` | `String` |
| `userAvatar` | `String` |
| `previewBytes` | `Uint8List?` |
| `isEditing` | `bool` |
| `loading` | `bool` |
| `onPickImage` | `VoidCallback` |
| `onRemoveImage` | `VoidCallback` |
| `onSave` | `VoidCallback` |

Subwidgets internos:

| Subwidget | Funcion |
| --- | --- |
| `_FormHero` | Banner superior que cambia segun crear o editar. |
| `_ComposerCard` | Tarjeta blanca que agrupa los campos. |
| `_ImagePlaceholder` | Area clicable cuando no hay imagen. |

Widgets externos usados:

- `PostFormAuthorHeader`.
- `PostDescriptionField`.
- `PostImagePreview`.
- `PostImagePickerButton`.
- `PostSubmitButton`.

### Archivo: `lib/widgets/feed/post_form_app_bar.dart`

Muestra el titulo del formulario:

| `isEditing` | Titulo | Boton |
| --- | --- | --- |
| `false` | `Nuevo post` | `Publicar` |
| `true` | `Editar post` | `Guardar` |

Si `loading` es `true`, el boton queda deshabilitado y muestra `CircularProgressIndicator`.

### Archivo: `lib/widgets/feed/post_description_field.dart`

Campo de texto para descripcion.

Detalles:

- Usa `minLines: 4`.
- Usa `maxLines: 7`.
- Permite saltos de linea.
- Tiene icono `Icons.notes_outlined`.
- Valida que la descripcion no este vacia.

### Archivo: `lib/widgets/feed/post_form_author_header.dart`

Muestra los datos del autor dentro del formulario.

Si `userAvatar` tiene valor, muestra imagen de red. Si esta vacio, muestra la inicial del usuario.

### Archivo: `lib/widgets/feed/post_image_picker_button.dart`

Boton secundario para seleccionar o cambiar imagen.

| `hasImage` | Texto | Icono |
| --- | --- | --- |
| `false` | `Seleccionar imagen` | `Icons.image_outlined` |
| `true` | `Cambiar imagen` | `Icons.swap_horiz` |

Si `loading` es `true`, se deshabilita.

### Archivo: `lib/widgets/feed/post_image_preview.dart`

Muestra la imagen antes de guardar.

Elementos visuales:

- `Image.memory(bytes)` para renderizar bytes.
- Gradiente oscuro suave encima de la imagen.
- Etiqueta `Base64`.
- Boton para quitar imagen.

### Archivo: `lib/widgets/feed/post_submit_button.dart`

Boton principal del formulario.

| `isEditing` | Texto | Icono |
| --- | --- | --- |
| `false` | `Publicar post` | `Icons.send_outlined` |
| `true` | `Guardar cambios` | `Icons.save_outlined` |

Si `loading` es `true`, muestra un indicador circular y evita doble envio.

### Archivo: `lib/screens/feed/new_post_screen.dart`

Este archivo existe para compatibilidad.

Antes pudo haber una pantalla separada para crear post. Ahora la implementacion correcta vive en `PostFormScreen`, por eso `NewPostScreen` solo redirige al formulario reutilizable.

Esto demuestra una buena practica: cuando se refactoriza, se puede dejar una clase puente para no romper navegaciones antiguas.

## 25. Mapa de dependencias entre archivos

```mermaid
flowchart LR
  A["main.dart"] --> B["AuthGate"]
  A --> C["Inicio"]
  A --> D["DetallePage"]
  B --> E["AuthService"]
  B --> F["AuthCard"]
  F --> G["LoginForm"]
  F --> H["RegisterForm"]
  G --> E
  H --> E
  C --> I["PresentationCard"]
  D --> J["FirebasePostRepository"]
  D --> K["FeedAppBar"]
  D --> L["FeedHeader"]
  D --> M["FeedPostStream"]
  M --> N["PostList"]
  N --> O["PostCard"]
  D --> P["PostFormScreen"]
  P --> J
  P --> Q["image_base64.dart"]
  P --> R["PostFormBody"]
  R --> S["PostDescriptionField"]
  R --> T["PostFormAuthorHeader"]
  R --> U["PostImagePickerButton"]
  R --> V["PostImagePreview"]
  R --> W["PostSubmitButton"]
  J --> X["Post model"]
  O --> X
```

## 26. Flujo detallado de crear publicacion

```mermaid
sequenceDiagram
  participant Usuario
  participant DetallePage
  participant PostFormScreen
  participant ImageBase64
  participant Repository
  participant Firestore

  Usuario->>DetallePage: Presiona "Nuevo post"
  DetallePage->>PostFormScreen: Navega con usuario actual
  Usuario->>PostFormScreen: Escribe descripcion
  Usuario->>PostFormScreen: Selecciona imagen
  PostFormScreen->>PostFormScreen: Guarda previewBytes
  Usuario->>PostFormScreen: Presiona publicar
  PostFormScreen->>ImageBase64: xfileToBase64()
  ImageBase64-->>PostFormScreen: String Base64 comprimido
  PostFormScreen->>Repository: createPost()
  Repository->>Firestore: add(documento)
  Firestore-->>Repository: Confirmacion
  Repository-->>PostFormScreen: Future completado
  PostFormScreen-->>DetallePage: Navigator.pop()
```

## 27. Flujo detallado de editar publicacion

```mermaid
sequenceDiagram
  participant Usuario
  participant PostCard
  participant DetallePage
  participant PostFormScreen
  participant Repository
  participant Firestore

  Usuario->>PostCard: Abre menu de propietario
  Usuario->>PostCard: Presiona editar
  PostCard->>DetallePage: onEdit(post)
  DetallePage->>PostFormScreen: Abre con post existente
  PostFormScreen->>PostFormScreen: initState carga descripcion e imagen
  Usuario->>PostFormScreen: Modifica texto o imagen
  Usuario->>PostFormScreen: Presiona guardar
  PostFormScreen->>Repository: updatePost()
  Repository->>Firestore: update(documento)
  Firestore-->>Repository: Confirmacion
  PostFormScreen-->>DetallePage: Navigator.pop()
```

## 28. Flujo detallado de eliminar publicacion

```mermaid
sequenceDiagram
  participant Usuario
  participant PostCard
  participant DetallePage
  participant Repository
  participant Firestore

  Usuario->>PostCard: Presiona eliminar
  PostCard->>DetallePage: onDelete(post)
  DetallePage->>Usuario: Muestra dialogo de confirmacion
  Usuario->>DetallePage: Confirma eliminar
  DetallePage->>Repository: deletePost(post.id)
  Repository->>Firestore: delete()
  Firestore-->>Repository: Confirmacion
  DetallePage->>Usuario: SnackBar "Publicacion eliminada"
```

## 29. Flujo detallado de likes

```mermaid
sequenceDiagram
  participant Usuario
  participant PostCard
  participant PostList
  participant DetallePage
  participant Repository
  participant Firestore

  Usuario->>PostCard: Presiona corazon
  PostCard->>PostList: onLike()
  PostList->>DetallePage: onLike(post.id)
  DetallePage->>Repository: likePost(postId)
  Repository->>Firestore: FieldValue.increment(1)
  Firestore-->>DetallePage: Stream actualiza lista
```

## 30. Puntos pedagogicos para explicar en vivo con el codigo

| Tema | Archivo recomendado | Pregunta guia para estudiantes |
| --- | --- | --- |
| Inicializacion de Firebase | `main.dart` | Por que Firebase se inicializa antes de `runApp`? |
| Autenticacion reactiva | `auth_gate.dart` | Que ventaja tiene escuchar `authStateChanges()`? |
| Servicio de autenticacion | `auth_service.dart` | Por que no llamar FirebaseAuth desde todos los widgets? |
| Modelo tipado | `post.dart` | Que problema resuelve `Post.fromMap()`? |
| Repositorio | `firebase_post_repository.dart` | Por que el screen no deberia construir consultas Firestore? |
| Stream de Firestore | `feed_post_stream.dart` | Que diferencia hay entre `get()` y `snapshots()`? |
| Propiedad del post | `post_list.dart` | Como sabe la app si puede editar o eliminar? |
| Imagen Base64 | `image_base64.dart` | Por que se comprime antes de guardar? |
| Formulario reutilizable | `post_form_screen.dart` | Como un mismo screen crea y edita? |
| Widgets pequenos | `post_form_body.dart` | Como se evita codigo espagueti? |

## 31. Observaciones de mejora futura

La implementacion cumple el objetivo academico, pero en un escenario productivo se podrian realizar mejoras:

- Guardar imagenes en Firebase Storage y en Firestore solo la URL.
- Agregar reglas de seguridad mas estrictas para likes.
- Evitar que un usuario de like multiples veces al mismo post.
- Agregar paginacion real para feeds muy grandes.
- Agregar pruebas unitarias para validadores, modelo y repositorio.
- Usar un gestor de estado como Provider, Riverpod o Bloc si el proyecto crece.
- Mover colores constantes a un archivo de tema si se agregan mas pantallas.
