# Guía paso a paso: CRUD de feeds con Flutter y Firebase

## 1. Arranque del proyecto

Archivo principal: `lib/main.dart`.

Objetivo de esta etapa:

- Inicializar Flutter con `WidgetsFlutterBinding.ensureInitialized()`.
- Inicializar Firebase con `Firebase.initializeApp(...)`.
- Cargar `AuthGate` como pantalla inicial.

Prueba esperada:

- La aplicación compila y muestra login si no hay sesión activa.
- Si Firebase no está configurado, el error aparece antes de llegar al login.

## 2. Autenticación

Archivos principales:

- `lib/screens/auth/auth_gate.dart`
- `lib/services/auth_service.dart`

Objetivo de esta etapa:

- Registrar usuarios con correo, contraseña y nombre.
- Iniciar sesión con correo y contraseña.
- Escuchar `authStateChanges()` para decidir qué pantalla mostrar.
- Cerrar sesión desde presentación o feed.

Prueba esperada:

- Al registrar un usuario, la app entra automáticamente.
- Al cerrar sesión, vuelve al formulario de login.

## 3. Tarjeta de presentación

Archivo principal: `lib/screens/home/inicio.dart`.

Objetivo de esta etapa:

- Mostrar nombre y correo del usuario autenticado.
- Mostrar una tarjeta de presentación académica.
- Agregar el botón `Ir a la lista de feeds`.

Prueba esperada:

- Después del login, la app no entra directo al feed.
- Primero muestra la tarjeta y luego permite navegar al feed.

## 4. Modelo de publicación

Archivo principal: `lib/models/post.dart`.

Objetivo de esta etapa:

- Representar cada publicación con una clase `Post`.
- Convertir documentos de Firestore a objetos Dart.
- Manejar fechas `Timestamp` de Firestore sin errores.

Campos principales:

- `id`
- `userId`
- `user`
- `description`
- `imageBase64`
- `likes`
- `createdAt`

## 5. Repositorio de publicaciones

Archivo principal: `lib/services/firebase_post_repository.dart`.

Objetivo de esta etapa:

- Separar la lógica de Firestore de la interfaz.
- Implementar `streamPosts()`.
- Implementar `createPost()`.
- Implementar `updatePost()`.
- Implementar `deletePost()`.
- Implementar `likePost()`.

Colección usada:

```text
posts
```

## 6. Conversión de imágenes a Base64

Archivo principal: `lib/services/image_base64.dart`.

Objetivo de esta etapa:

- Seleccionar una imagen con `image_picker`.
- Comprimirla con el paquete `image`.
- Convertirla a Base64 con `base64Encode`.
- Reducir el riesgo de superar el límite de 1 MiB de Firestore.

Nota docente:

- Guardar imágenes grandes en Firestore no es lo ideal para producción.
- Aquí se hace porque el ejercicio exige Base64 y permite practicar serialización.

## 7. Lista de feeds

Archivos principales:

- `lib/screens/feed/detalle_page_firebase.dart`
- `lib/widgets/feed/feed_app_bar.dart`
- `lib/widgets/feed/feed_header.dart`
- `lib/widgets/feed/feed_post_stream.dart`
- `lib/widgets/feed/post_list.dart`
- `lib/widgets/feed/post_card.dart`

Objetivo de esta etapa:

- Escuchar publicaciones en tiempo real.
- Mostrar tarjetas tipo red social.
- Permitir likes.
- Mostrar opciones de editar/eliminar solo al dueño del post.

Prueba esperada:

- Dos usuarios pueden ver el mismo feed.
- Solo el dueño ve editar y eliminar en sus publicaciones.

## 8. Crear y editar publicaciones

Archivo principal: `lib/screens/feed/post_form_screen.dart`.

Widgets principales:

- `lib/widgets/feed/post_form_app_bar.dart`
- `lib/widgets/feed/post_form_body.dart`
- `lib/widgets/feed/post_description_field.dart`
- `lib/widgets/feed/post_image_picker_button.dart`
- `lib/widgets/feed/post_image_preview.dart`
- `lib/widgets/feed/post_submit_button.dart`

Objetivo de esta etapa:

- Reutilizar una misma pantalla para crear y editar.
- Validar que la descripción no esté vacía.
- Seleccionar, previsualizar y quitar imagen.
- Guardar imagen en Base64.

Prueba esperada:

- Nuevo post aparece inmediatamente en el feed.
- Editar cambia texto e imagen.
- Eliminar remueve la tarjeta del feed.

## 9. Reglas sugeridas de Firestore para clase

Estas reglas permiten leer posts a usuarios autenticados y restringen edición/borrado al dueño.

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

## 10. Orden recomendado para ejecutar en clase

1. Ejecutar app y validar Firebase.
2. Crear usuario.
3. Cerrar sesión e iniciar sesión.
4. Revisar tarjeta de presentación.
5. Entrar al feed vacío.
6. Crear post sin imagen.
7. Crear post con imagen.
8. Editar publicación propia.
9. Dar like.
10. Eliminar publicación propia.
