# Dio Lab U5 — Cliente HTTP con Dio, Paginación y Manejo de Errores

Aplicación Flutter que consume la API pública [JSONPlaceholder](https://jsonplaceholder.typicode.com/) para mostrar una lista de posts con **scroll infinito**, **pull-to-refresh**, **estados de UI explícitos** (loading / success / error / empty) y **errores de red tipados**, usando **Dio** como cliente HTTP y **Riverpod** como gestor de estado.

> Laboratorio correspondiente a la Unidad 5 — Post-Contenido 2 — Aplicaciones Móviles (Ingeniería de Sistemas, UDES).

---

## 📸 Capturas

| Loading | Lista cargada (paginación) | Error de red |
|---|---|---|
| ![Loading](screenshots/01_loading.png) | ![Lista](screenshots/02_list_loaded.png) | ![Error](screenshots/03_error_network.png) |

---

## 🧰 Requisitos

- **Flutter SDK** 3.19 o superior (`flutter doctor` sin errores)
- **Dart SDK** 3.x (incluido con Flutter)
- **VS Code** con extensión Flutter/Dart **o** **Android Studio** con plugin Flutter
- Emulador Android (API 26+) / iOS Simulator / dispositivo físico
- Git + cuenta de GitHub

## 📦 Dependencias principales

| Paquete | Uso |
|---|---|
| `dio: ^5.4.0` | Cliente HTTP con interceptors |
| `json_annotation` + `json_serializable` | Serialización automática de DTOs |
| `flutter_riverpod` + `riverpod_annotation` | Gestión de estado |
| `build_runner` | Generación de código |

---

## 🚀 Configuración y ejecución

```bash
# 1. Clonar el repositorio
git clone https://github.com/<tu-usuario>/apellido-post2-u5.git
cd apellido-post2-u5

# 2. Instalar dependencias
flutter pub get

# 3. Generar el código de serialización (json_serializable)
dart run build_runner build --delete-conflicting-outputs

# 4. Ejecutar en emulador o dispositivo
flutter run
```

> 💡 Si modificás algún DTO con `@JsonSerializable()`, volvé a correr el paso 3.

---

## 🏗️ Arquitectura y estructura del proyecto

```
lib/
├── main.dart                              # Entry point + ProviderScope
├── data/
│   └── remote/
│       ├── dto/
│       │   ├── post_dto.dart              # DTO + mapper a dominio
│       │   └── post_dto.g.dart            # (generado)
│       ├── network/
│       │   └── dio_client.dart            # Dio con BaseOptions + interceptors
│       └── service/
│           └── post_service.dart          # Servicio HTTP + AppError tipados
├── domain/
│   └── model/
│       └── post.dart                      # Modelo de dominio desacoplado
└── presentation/
    ├── providers/
    │   └── posts_provider.dart            # AsyncNotifier con paginación
    └── screens/
        └── posts_screen.dart              # UI con RefreshIndicator + scroll
```

Se sigue una **separación clara en capas**:

- **data**: DTOs, cliente HTTP, servicios y errores de bajo nivel.
- **domain**: modelos limpios usados por la UI (desacoplados del JSON).
- **presentation**: providers de estado y pantallas.

---

## 🔌 Interceptor de autenticación

En `dio_client.dart` se configura un `InterceptorsWrapper` que:

1. **Inyecta headers en cada request** (auth simulada): `X-App-Version`, `X-Platform`.
2. **Registra centralizadamente los errores** en consola (`[DioError] ...`).

Adicionalmente se agrega `LogInterceptor` para ver request body / response body durante el desarrollo.

> Este interceptor es el punto donde en un entorno real se adjuntaría el **Bearer token** desde almacenamiento seguro, y donde se manejaría la **renovación automática** ante un 401.

---

## 📄 Flujo de paginación

1. `PostsNotifier.build()` carga la **página 1** (15 posts).
2. En `PostsScreen`, un `ScrollController` detecta cuando faltan 200px para el final y llama a `fetchNextPage()`.
3. `fetchNextPage()`:
   - Verifica si `_hasMore` sigue en `true` (si la última página devolvió menos de 15 items, se detiene).
   - Incrementa `_page`, pide la siguiente página al servicio.
   - Concatena los nuevos posts al estado actual: `[...current, ...newPosts]`.
4. `refresh()` (pull-to-refresh o botón **Reintentar**) reinicia `_page = 1` y recarga.

La consulta usa los parámetros soportados por JSONPlaceholder:

```
GET /posts?_page=<n>&_limit=15
```

---

## 🛡️ Manejo de errores tipados

Los errores de `DioException` se mapean a una jerarquía `sealed class AppError`:

| Origen | Error de dominio | Mensaje en UI |
|---|---|---|
| `connectionError`, `connectionTimeout`, `receiveTimeout` | `NetworkError` | "Sin conexión a internet." |
| HTTP 401 / 403 | `UnauthorizedError` | "No autorizado." |
| HTTP 404 | `NotFoundError` | "Recurso no encontrado." |
| HTTP ≥ 500 | `ServerError(code)` | "Error del servidor (xxx)." |
| Otro | `UnknownError` | "Error inesperado." |

La pantalla usa **pattern matching** sobre estos tipos (`switch`) para mostrar el mensaje correcto junto a un botón **Reintentar**.

---

## ✅ Checkpoints cumplidos

- [x] Proyecto compila sin errores (`flutter run`)
- [x] Primera página se carga y se ven los posts
- [x] Log de Dio muestra `GET /posts?_page=1&_limit=15`
- [x] Scroll infinito carga `_page=2`, `_page=3`, etc. **sin reemplazar** los anteriores
- [x] Modo avión → estado de error con mensaje y botón **Reintentar**
- [x] Pull-to-refresh recarga desde la página 1

---

## 🧪 Cómo probar el manejo de errores

1. **Error de red**: activá el **modo avión** en el emulador antes o después de arrancar la app → deberías ver el estado "Sin conexión a internet" con **Reintentar**.
2. **Error de servidor**: cambiá temporalmente la `baseUrl` a un dominio inválido (ej. `https://jsonplaceholder.typicode.x/`).
3. **Recuperación**: desactivá el modo avión y presioná **Reintentar** → la lista vuelve a cargar desde la página 1.

---

## 📝 Licencia

Proyecto académico — Universidad de Santander (UDES), 2026.
