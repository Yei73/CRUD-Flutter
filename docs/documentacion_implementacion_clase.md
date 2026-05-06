# Documentacion docente: CRUD de feeds tipo Instagram con Flutter y Firebase

## 1. Objetivo de la clase

Implementar una aplicacion Flutter con autenticacion Firebase y CRUD completo de publicaciones tipo feed social.

Al finalizar, el estudiante debe comprender:

- Como inicializar Firebase en Flutter.
- Como autenticar usuarios con correo y contrasena.
- Como proteger la navegacion con una compuerta de autenticacion.
- Como organizar el proyecto por capas.
- Como crear, leer, actualizar y eliminar documentos en Cloud Firestore.
- Como seleccionar imagenes desde el dispositivo.
- Como comprimir imagenes y guardarlas en Base64.
- Como separar pantallas, widgets, modelos y servicios.

## 2. Resultado funcional

La aplicacion permite:

- Registrar usuario.
- Iniciar sesion.
- Ver una tarjeta de presentacion despues del login.
- Entrar a la lista de feeds.
- Crear publicaciones con texto e imagen Base64.
- Editar publicaciones propias.
- Eliminar publicaciones propias.
- Dar like a publicaciones.
- Escuchar cambios en tiempo real desde Firestore.

## 3. Arquitectura del proyecto

La implementacion se organizo por responsabilidades:

```text
lib/
  main.dart
  firebase_options.dart

  models/
    post.dart

  services/
    auth_service.dart
    firebase_post_repository.dart
    image_base64.dart

  screens/
    auth/
      auth_gate.dart

    home/
      inicio.dart

    feed/
      detalle_page_firebase.dart
      post_form_screen.dart
      new_post_screen.dart

  widgets/
    auth/
      auth_card.dart
      login_form.dart
      register_form.dart
      auth_validators.dart

    home/
      presentation_card.dart

    feed/
      feed_app_bar.dart
      feed_header.dart
      feed_post_stream.dart
      feed_message.dart
      post_list.dart
      post_card.dart
      post_form_app_bar.dart
      post_form_body.dart
      post_description_field.dart
      post_form_author_header.dart
      post_image_picker_button.dart
      post_image_preview.dart
      post_submit_button.dart
```

## 4. Responsabilidad de cada capa

### `models`

Define entidades del dominio. En este proyecto, `Post` representa una publicacion.

Responsabilidades:

- Definir campos del post.
- Convertir datos de Firestore a objetos Dart.
- Evitar trabajar con mapas sueltos en la UI.

### `services`

Contiene logica de infraestructura y comunicacion externa.

Responsabilidades:

- `AuthService`: iniciar sesion, registrar usuarios y cerrar sesion.
- `FirebasePostRepository`: CRUD de posts en Firestore.
- `image_base64`: comprimir imagenes y convertirlas a Base64.

### `screens`

Son pantallas orquestadoras. No deben contener UI compleja ni logica repetida.

Responsabilidades:

- Navegar entre pantallas.
- Conectar servicios con widgets.
- Manejar estados principales como guardando, usuario actual o post seleccionado.

### `widgets`

Son piezas visuales reutilizables.

Responsabilidades:

- Construir formularios.
- Construir tarjetas.
- Mostrar estados vacios o errores.
- Mantener las pantallas limpias.

## 5. Flujo de ejecucion

1. `main.dart` inicializa Flutter.
2. `main.dart` inicializa Firebase con `DefaultFirebaseOptions`.
3. La ruta inicial abre `AuthGate`.
4. `AuthGate` escucha `authStateChanges()`.
5. Si no hay usuario, muestra login/registro.
6. Si hay usuario, muestra `Inicio`.
7. `Inicio` muestra la tarjeta de presentacion.
8. El boton de `Inicio` navega al feed.
9. `DetallePage` escucha publicaciones en tiempo real.
10. El usuario crea, edita, elimina o da like a publicaciones.

## 6. Firebase Authentication

La autenticacion se centraliza en `AuthService`.

Metodos principales:

- `authState`: stream que informa si hay usuario autenticado.
- `currentUser`: usuario autenticado actual.
- `signInWithEmail`: inicia sesion con correo y contrasena.
- `registerWithEmail`: crea usuario y asigna `displayName`.
- `signOut`: cierra sesion.

Ventaja pedagogica:

La UI no llama directamente a FirebaseAuth en todos lados. En cambio, usa un servicio.

## 7. AuthGate

`AuthGate` es una compuerta de seguridad.

Su trabajo es decidir:

- Si `FirebaseAuth` entrega un usuario, entra a la app.
- Si `FirebaseAuth` entrega `null`, muestra autenticacion.
- Si Firebase aun esta cargando, muestra un loader.

Este patron evita que usuarios no autenticados entren al feed.

## 8. Tarjeta de presentacion

Despues del login no se entra directamente al feed.

Primero se muestra `Inicio`, que funciona como tarjeta de presentacion:

- Nombre del usuario.
- Correo.
- Programa academico.
- Asignatura.
- Proyecto.
- Boton hacia la lista de feeds.

Esto cumple el requisito de tener una pantalla intermedia despues del login.

## 9. Modelo Post

Campos principales:

- `id`: identificador del documento.
- `user`: nombre visible del autor.
- `userId`: UID del autor.
- `userAvatar`: foto del usuario.
- `description`: texto de la publicacion.
- `imageBase64`: imagen guardada como texto Base64.
- `likes`: contador de likes.
- `createdAt`: fecha de creacion.

El metodo `fromMap` convierte documentos Firestore a objetos `Post`.

## 10. Firestore y CRUD

La coleccion usada es:

```text
posts
```

Operaciones:

- Crear: `createPost`.
- Leer: `streamPosts`.
- Actualizar: `updatePost`.
- Eliminar: `deletePost`.
- Like: `likePost`.

La lectura usa `snapshots()`, por eso el feed se actualiza en tiempo real.

## 11. Imagenes en Base64

El requisito del ejercicio indica que las imagenes deben almacenarse en Base64.

Flujo:

1. El usuario selecciona una imagen con `image_picker`.
2. La app lee los bytes del archivo.
3. El helper `xfileToBase64` intenta decodificar la imagen.
4. La imagen se redimensiona.
5. La imagen se comprime como JPG.
6. Los bytes comprimidos se convierten a Base64.
7. El Base64 se guarda en Firestore.

Nota importante:

Firestore tiene limite de tamano por documento. Por eso se comprime la imagen antes de guardarla.

## 12. Crear publicacion

Cuando el usuario toca `Nuevo post`:

1. `DetallePage` valida que exista usuario autenticado.
2. Navega a `PostFormScreen`.
3. `PostFormScreen` inicia sin post.
4. El usuario escribe descripcion.
5. Opcionalmente selecciona imagen.
6. Al publicar, se llama `createPost`.
7. Firestore guarda el documento.
8. El feed se actualiza automaticamente.

## 13. Editar publicacion

Cuando el usuario toca editar:

1. `DetallePage` envia el `Post` existente al formulario.
2. `PostFormScreen` carga descripcion e imagen existente.
3. El usuario modifica texto o imagen.
4. Al guardar, se llama `updatePost`.
5. Firestore actualiza el documento.
6. El stream del feed refresca la tarjeta.

## 14. Eliminar publicacion

Cuando el usuario toca eliminar:

1. La app muestra un dialogo de confirmacion.
2. Si el usuario confirma, se llama `deletePost`.
3. Firestore elimina el documento.
4. El stream actualiza la lista.

Solo el dueno del post ve editar y eliminar.

## 15. Likes

El like usa:

```dart
FieldValue.increment(1)
```

Esto es importante porque evita perder likes cuando varios usuarios presionan al mismo tiempo.

## 16. Reglas sugeridas de Firestore

```js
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

Estas reglas refuerzan en backend lo que la UI muestra:

- Todos los autenticados pueden leer.
- Solo autenticados pueden crear.
- Solo el dueno puede editar o borrar.

## 17. Orden recomendado para explicar en clase

1. Mostrar el resultado final.
2. Explicar estructura de carpetas.
3. Explicar `main.dart` y Firebase.
4. Explicar `AuthService`.
5. Explicar `AuthGate`.
6. Probar registro e inicio de sesion.
7. Explicar tarjeta de presentacion.
8. Explicar modelo `Post`.
9. Explicar repositorio Firestore.
10. Explicar feed en tiempo real.
11. Explicar formulario crear/editar.
12. Explicar Base64.
13. Explicar reglas de Firestore.
14. Ejecutar prueba completa del CRUD.

## 18. Preguntas para evaluar comprension

- Por que usamos un servicio para FirebaseAuth?
- Que ventaja tiene `StreamBuilder` con Firestore?
- Por que no conviene guardar imagenes grandes en Firestore?
- Que diferencia hay entre `createPost` y `updatePost`?
- Por que `FieldValue.increment(1)` es mejor que leer y sumar manualmente?
- Por que editar y eliminar tambien deben protegerse con reglas de Firestore?

## 19. Mejoras posibles

- Agregar comentarios.
- Agregar paginacion.
- Agregar perfil de usuario.
- Agregar busqueda.
- Agregar almacenamiento real en Firebase Storage para imagenes grandes.
- Agregar tests unitarios para servicios.
- Agregar validaciones de tamano maximo de imagen.
