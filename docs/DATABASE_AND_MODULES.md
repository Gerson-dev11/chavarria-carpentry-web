# Documentación de Base de Datos y Módulos — Carpintería Chavarría Web

Esta guía documenta en detalle el esquema PostgreSQL en Supabase, las políticas de seguridad (RLS), el almacenamiento de imágenes y el funcionamiento de cada módulo bajo arquitectura estricta **MVVM**.

---

## 1. Modo de Ejecución: Supabase vs. Modo Demo Local

La aplicación selecciona automáticamente el origen de datos en [`lib/main.dart`](../lib/main.dart) evaluando `SupabaseConfig.isConfigured` ([`lib/supabase.dart`](../lib/supabase.dart)):

* **Modo Producción (Supabase):** Cuando se pasan `--dart-define=SUPABASE_URL=...` y `--dart-define=SUPABASE_ANON_KEY=...`. Usa `SupabaseAuthService`, `ProductService`, `CartService`, `FavoritesService` y `PedidosService`.
* **Modo Demo Local (sin credenciales):** Si no se pasan variables `--dart-define`, la app inicia usando [`LocalDemoStore`](../lib/data/services/local_demo_services.dart) en memoria con 6 muebles semilla, 6 categorías y 2 usuarios demo:
  * **Cliente:** `cliente@chavarria.demo` / `Demo1234!`
  * **Administrador:** `admin@chavarria.demo` / `Admin1234!`

---

## 2. Esquema de Base de Datos (PostgreSQL / Supabase)

Definido en [`supabase/schema_and_rls.sql`](../supabase/schema_and_rls.sql).

### 2.1 Tablas y Relaciones

```text
auth.users (Supabase Auth)
  ├── 1:1 ──▶ public.profiles (id, nombre, dui, direccion, telefono, correo, role)
  ├── 1:N ──▶ public.carrito_items (user_id, producto_id, cantidad)
  ├── 1:N ──▶ public.favoritos (user_id, producto_id)
  └── 1:N ──▶ public.pedidos (id_pedido, user_id, estado, subtotal, total, ...)
                  └── 1:N ──▶ public.pedido_items (pedido_id, producto_id, cantidad, ...)

public.categorias (id_categoria, nombre, descripcion)
  └── 1:N ──▶ public.productos (id_producto, id_categoria, nombre, precio, stock, disponible, ...)
```

#### `public.profiles`
| Columna | Tipo | Restricciones | Descripción |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | PK, FK → `auth.users(id) ON DELETE CASCADE` | Identificador del usuario |
| `nombre` | `text` | `NOT NULL` | Nombre completo |
| `dui` | `text` | `UNIQUE` | Documento único de identidad |
| `direccion` | `text` | Nullable | Dirección de entrega |
| `telefono` | `text` | Nullable | Teléfono principal |
| `telefono_secundario` | `text` | Nullable | Teléfono alterno |
| `correo` | `text` | `NOT NULL` | Correo electrónico |
| `role` | `text` | `NOT NULL DEFAULT 'customer' CHECK (role IN ('customer', 'admin'))` | Rol de acceso |
| `created_at` | `timestamptz` | `DEFAULT now()` | Fecha de registro |

#### `public.categorias`
| Columna | Tipo | Restricciones | Descripción |
| :--- | :--- | :--- | :--- |
| `id_categoria` | `bigint` | PK Identity | ID de categoría |
| `nombre` | `text` | `NOT NULL UNIQUE` | Nombre de categoría |
| `descripcion` | `text` | Nullable | Descripción |

#### `public.productos`
| Columna | Tipo | Restricciones | Descripción |
| :--- | :--- | :--- | :--- |
| `id_producto` | `bigint` | PK Identity | ID de producto |
| `nombre` | `text` | `NOT NULL` | Nombre del mueble |
| `descripcion` | `text` | Nullable | Descripción detallada |
| `id_categoria` | `bigint` | FK → `categorias(id_categoria) ON DELETE SET NULL` | Categoría |
| `precio` | `numeric(10,2)` | `NOT NULL CHECK (precio >= 0)` | Precio base |
| `dimensiones` | `text` | Nullable | Ej. `180x90x75 cm` |
| `material` | `text` | Nullable | Ej. `Roble`, `Cedro`, `Pino` |
| `peso` | `numeric(8,2)` | Nullable | Peso en kg |
| `porcentaje_descuento` | `integer` | `DEFAULT 0 CHECK (0..100)` | Descuento porcentual |
| `stock` | `integer` | `DEFAULT 0 CHECK (stock >= 0)` | Unidades disponibles |
| `disponible` | `boolean` | `DEFAULT true` | Visible/habilitado para venta |
| `tiene_envio` | `boolean` | `DEFAULT true` | Aplica envío |
| `url_imagen` | `text` | Nullable | URL pública (Storage o externa) |
| `codigo_barras` | `text` | Nullable | SKU / código |
| `updated_at` | `timestamptz` | Trigger `set_updated_at()` | Última actualización |

#### `public.carrito_items`
| Columna | Tipo | Restricciones |
| :--- | :--- | :--- |
| `id` | `bigint` | PK Identity |
| `user_id` | `uuid` | `NOT NULL`, FK → `auth.users(id) ON DELETE CASCADE` |
| `producto_id` | `bigint` | `NOT NULL`, FK → `productos(id_producto) ON DELETE CASCADE` |
| `cantidad` | `integer` | `NOT NULL DEFAULT 1 CHECK (cantidad > 0)` |
| **Único** | `(user_id, producto_id)` | Evita filas duplicadas por producto y usuario |

#### `public.favoritos`
| Columna | Tipo | Restricciones |
| :--- | :--- | :--- |
| `id` | `bigint` | PK Identity |
| `user_id` | `uuid` | `NOT NULL`, FK → `auth.users(id) ON DELETE CASCADE` |
| `producto_id` | `bigint` | `NOT NULL`, FK → `productos(id_producto) ON DELETE CASCADE` |
| **Único** | `(user_id, producto_id)` | Un favorito por producto y usuario |

#### `public.pedidos` y `public.pedido_items`
* **`pedidos`:** `id_pedido` (PK), `user_id` (FK → `auth.users`), `estado` (`DEFAULT 'Pendiente de confirmación'`), `subtotal`, `total`, `direccion_entrega`, `telefono_contacto`, `notas`, `created_at`.
* **`pedido_items`:** `id` (PK), `pedido_id` (FK → `pedidos ON DELETE CASCADE`), `producto_id` (FK → `productos ON DELETE RESTRICT`), `nombre_producto`, `cantidad`, `precio_unitario`, `subtotal`.

### 2.2 Seguridad RLS y Storage
* **`public.is_admin()`:** Función `SECURITY DEFINER` que verifica `role = 'admin'` en `public.profiles` para `auth.uid()`.
* **`handle_new_user()`:** Trigger `AFTER INSERT ON auth.users` que crea automáticamente el perfil con `role = 'customer'`.
* **Políticas RLS:**
  * `productos` y `categorias`: `SELECT` público; `INSERT/UPDATE/DELETE` solo `public.is_admin()`.
  * `carrito_items`, `favoritos`, `pedidos`: `ALL` restringido a `auth.uid() = user_id`.
  * `pedido_items`: `SELECT` e `INSERT` restringidos al dueño del `pedido` padre.
  * `profiles`: lectura propia o admin; creación solo como `customer`; actualización propia sin poder escalar `role`.
* **Supabase Storage (`productos`):** Bucket público para lectura (`SELECT`); subida, actualización y borrado restringidos a `public.is_admin()`.

---

## 3. Documentación Detallada por Módulo

### 3.1 Autenticación y Perfil (`/login`, `/registro`, `/olvide-password`, `/perfil`)
* **Archivos:** `lib/data/services/auth_service.dart`, `lib/repositories/auth_repository.dart`, `lib/viewmodels/auth/auth_viewmodel.dart`, `lib/views/auth/*`, `lib/views/home/sections/perfil.dart`.
* **Flujo:** `AuthViewModel` escucha `onAuthStateChange` y mantiene sincronizado `UserProfile?` (incluyendo `isAdmin`). Al cambiar de usuario, `MyAppProviders` limpia o recarga automáticamente carrito, favoritos y pedidos.
* **Recuperación de contraseña:** Utiliza `resetPasswordForEmail(email)` nativo de Supabase Auth (sin OTP en cliente ni servidores externos).

### 3.2 Catálogo, Búsqueda y Detalle (`/`, `/catalogo`, `/producto/:id`)
* **Archivos:** `lib/data/services/products_service.dart`, `lib/repositories/productos_usuario.dart`, `lib/viewmodels/productos/productos_viewmodel.dart`, `lib/views/home/sections/catalogos.dart`, `lib/views/home/sections/info_producto.dart`.
* **Optimización:** `ProductViewModel.loadProducts()` carga productos y categorías una sola vez. `filtrarEnMemoria()` aplica búsqueda por texto, categoría, orden de precio y ofertas sin volver a consultar la base de datos.
* **Resiliencia Web:** `/producto/:id` recibe `Producto` opcional por `extra` y, si se recarga el navegador directamente en la URL, consulta `ProductViewModel.getProductById(id)`.

### 3.3 Favoritos (`/favoritos`)
* **Archivos:** `lib/data/services/favorites_service.dart`, `lib/repositories/favoritos_repository.dart`, `lib/viewmodels/servicios/favoritos.dart`, `lib/views/home/sections/favoritos.dart`.
* **Optimización:** `FavoritosViewModel` carga un `Set<int>` de `producto_id` una sola vez por sesión, evitando consultas N+1 por tarjeta. Las tarjetas leen `isFavorite(id)` reactivamente y aplican actualización optimista con rollback ante errores.

### 3.4 Carrito Persistente (`/carrito`)
* **Archivos:** `lib/data/services/cart_service.dart`, `lib/repositories/cart_repository.dart`, `lib/viewmodels/productos/carrito_viewmodel.dart`, `lib/views/home/sections/carrito_detalle.dart`.
* **Funcionamiento:** Lee la columna `cantidad` real de `carrito_items`, calcula el precio final con descuento y sincroniza incremento, decremento y eliminación. Controla el estado `_cargadoInicial` para evitar recargas repetidas en `build()`.

### 3.5 Cotización / Solicitud de Pedido (`/cotizar`, `/pedidos`)
* **Archivos:** `lib/data/services/pedidos.dart`, `lib/repositories/pedidos_repository.dart`, `lib/viewmodels/servicios/viewmodel_pedidos.dart`, `lib/views/home/sections/realizar_compra.dart`, `lib/views/home/widgets/historialpedidos.dart`.
* **Funcionamiento:** Confirma el pedido en `pedidos` y `pedido_items` con estado `'Pendiente de confirmación'`, vacía `carrito_items` y muestra un comprobante con desglose copiable al portapapeles y enlace directo a WhatsApp.

### 3.6 Panel Administrador (`/admin`)
* **Archivos:** `lib/views/admin/admin_products_page.dart`, `lib/rutas.dart`.
* **Seguridad:** `GoRouter` redirige a `/login` si no hay sesión o a `/` si `authViewModel.isAdmin` es `false`.
* **Funcionalidad:** CRUD completo de productos (nombre, descripción, categoría, precio, dimensiones, material, peso, descuento, stock, disponibilidad, envío, código) con carga de imágenes mediante `image_picker` hacia Supabase Storage.
