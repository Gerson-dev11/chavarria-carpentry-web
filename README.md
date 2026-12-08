# Carpintería Chavarría Web — Portafolio Flutter Web + Supabase

[![Flutter Web](https://img.shields.io/badge/Flutter-Web_3.35%2B-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.3%2B-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Supabase](https://img.shields.io/badge/BaaS-Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)](https://supabase.com)

Plataforma web de catálogo interactivo, solicitudes de cotización/pedido y administración de inventario para **Carpintería Chavarría**, construida en **Flutter Web** con **Supabase (Auth, PostgreSQL con RLS y Storage)** bajo arquitectura estricta **MVVM**.

---

## Arquitectura MVVM

El frontend separa estrictamente las responsabilidades por capas. Ninguna vista en `lib/views/` accede directamente a `Supabase.instance.client`.

```text
┌───────────────────────────────────────────────────────────┐
│                 UI / Views (lib/views/)                   │
│  Pantallas y widgets reactivos + navegación go_router     │
└─────────────────────────────┬─────────────────────────────┘
                              │ Provider / ChangeNotifier
                              ▼
┌───────────────────────────────────────────────────────────┐
│              ViewModels (lib/viewmodels/)                 │
│  AuthViewModel, ProductViewModel, CartViewModel,          │
│  FavoritosViewModel, PedidosViewModel                     │
└─────────────────────────────┬─────────────────────────────┘
                              │
                              ▼
┌───────────────────────────────────────────────────────────┐
│             Repositories (lib/repositories/)              │
│  Mapeo a modelos de dominio y reglas de acceso a datos    │
└─────────────────────────────┬─────────────────────────────┘
                              │
                              ▼
┌───────────────────────────────────────────────────────────┐
│            Services & Models (lib/data/)                  │
│  Comunicación con Supabase Auth, PostgREST y Storage      │
└───────────────────────────────────────────────────────────┘
```

### Estructura principal (`lib/`)

```text
lib/
├── main.dart                                  # Inyección de dependencias y ciclo de sesión
├── rutas.dart                                 # Rutas limpias con go_router y guardas de rol
├── supabase.dart                              # Inicialización segura vía --dart-define
├── data/
│   ├── models/                                # Categoria, Producto, CartItem, Pedido, UserProfile, Usuario
│   └── services/                              # SupabaseAuthService, ProductService, CartService, FavoritesService, PedidosService, UbicacionService
├── repositories/                              # AuthRepository, ProductRepository, CartRepository, FavoritosRepository, PedidosRepository
├── viewmodels/
│   ├── auth/                                  # AuthViewModel, LoginValidators, RegisterValidators, PasswordResetViewModel
│   ├── productos/                             # ProductViewModel, CartViewModel
│   └── servicios/                             # FavoritosViewModel, PedidosViewModel
└── views/
    ├── admin/admin_products_page.dart         # Módulo CRUD /admin con subida a Supabase Storage
    ├── auth/                                  # Login, Registro y Recuperación nativa de contraseña
    └── home/                                  # Home, Catálogo, Detalle, Carrito, Cotización, Favoritos, Perfil y Widgets
```

### Rutas de la aplicación (`go_router`)

| Ruta | Descripción | Acceso |
| :--- | :--- | :--- |
| `/` | Página principal, carrusel, categorías y destacados | Público |
| `/catalogo` | Catálogo con búsqueda y filtros en memoria (`?q=`, `?categoria=`) | Público |
| `/producto/:id` | Detalle de producto (resiliente a recargas de navegador) | Público |
| `/carrito` | Carrito persistente sincronizado con `carrito_items` | Autenticado / Público |
| `/cotizar` | Confirmación de solicitud de pedido/cotización + resumen WhatsApp | Autenticado |
| `/perfil` y `/pedidos` | Perfil del cliente e historial de solicitudes | Autenticado |
| `/favoritos` | Lista de productos favoritos | Autenticado |
| `/admin` | Panel CRUD de productos e imágenes en Storage | Solo `role = 'admin'` |
| `/login`, `/registro`, `/olvide-password` | Flujo de autenticación y recuperación vía Supabase Auth | Invitados |

---

## Configuración de Supabase y Esquema SQL / RLS

1. Crea un proyecto en [Supabase](https://supabase.com).
2. Abre el **SQL Editor** de tu proyecto y ejecuta completo el script:
   - [`supabase/schema_and_rls.sql`](supabase/schema_and_rls.sql)

Este script crea:
* Tablas: `profiles`, `categorias`, `productos`, `carrito_items`, `favoritos`, `pedidos`, `pedido_items`.
* Trigger automático `handle_new_user()` que asigna por defecto `role = 'customer'` al registrarse.
* Políticas **Row Level Security (RLS)**:
  * `productos` y `categorias`: lectura pública (`SELECT`); `INSERT/UPDATE/DELETE` restringidos a `role = 'admin'`.
  * `carrito_items`, `favoritos`, `pedidos` y `pedido_items`: lectura y escritura restringidas exclusivamente a `auth.uid() = user_id`.
* Bucket público `productos` en **Supabase Storage** con escritura exclusiva para administradores.

---

## Cómo ejecutar el proyecto

### Requisitos
* Flutter SDK `>= 3.35.0` (Dart `>= 3.3.4`)
* Proyecto Supabase configurado con `supabase/schema_and_rls.sql`

### Variables de entorno (`--dart-define`)

Consulta [`.env.example`](.env.example). Nunca incluyas claves `service_role` en el cliente; utiliza únicamente la **anon public key**:

```bash
flutter pub get

flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://tu-proyecto.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=tu_supabase_anon_key_publica
```

### Build para producción Web

```bash
flutter build web --release \
  --dart-define=SUPABASE_URL=https://tu-proyecto.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=tu_supabase_anon_key_publica
```

### Verificación estática y pruebas

```bash
flutter analyze
flutter test
```

---

## Credenciales Demo (para entorno de portafolio)

Puedes registrar los usuarios de prueba en tu instancia de Supabase (Authentication o pantalla `/registro`) y promover el administrador desde el SQL Editor:

| Rol | Correo sugerido | Contraseña demo | Cómo habilitarlo |
| :--- | :--- | :--- | :--- |
| **Cliente (`customer`)** | `cliente@chavarria.demo` | `Demo1234!` | Registro directo en `/registro` (rol asignado automáticamente por trigger) |
| **Administrador (`admin`)** | `admin@chavarria.demo` | `Admin1234!` | Registrar usuario y ejecutar en SQL Editor:<br>`update public.profiles set role = 'admin' where correo = 'admin@chavarria.demo';` |
