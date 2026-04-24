# Módulo 1: Gestión de Usuarios y Autenticación (RF01)

> **Nota de Persistencia:** Para todo lo que genere persistencia de datos y backend, se trabajará exclusivamente con **Supabase**.


## 1. Descripción
Este módulo maneja el registro, autenticación y gestión de perfiles de los usuarios (Cliente, Veterinario, Administrador, Empleado), así como la gestión de los perfiles de los caninos asociados a los clientes.

## 2. Requerimientos Funcionales
- Registro de cuenta para Cliente y Veterinario con campos: nombre completo, correo electrónico (único), contraseña (encriptada).
- Inicio de sesión con validación de credenciales.
- Cierre de sesión.
- Actualización de datos personales del perfil.
- Cambio de contraseña.
- Eliminación de usuarios (solo Administrador).
- Creación y gestión del perfil del canino asociado al cliente: nombre, raza, edad, historial.

## 3. Reglas de Negocio
- Un usuario puede tener N caninos registrados (relación 1:N).
- El correo debe ser único en el sistema.
- Las contraseñas deben almacenarse encriptadas en la base de datos (nunca en texto plano).

## 4. Entidades Involucradas
- `USUARIO (id_usuario PK, nombre VARCHAR(80), correo VARCHAR(100) UK NOT NULL, contrasena VARCHAR(255) NOT NULL)`
- `CANINO (id_canino PK, id_usuario FK, nombre_canino VARCHAR(50) NOT NULL, raza VARCHAR(60), edad INT)`

## 5. Flujos de Usuario (Casos de Uso)
**Flujo: Registro y autenticación**
1. Usuario accede a la pantalla de registro.
2. Completa: nombre, correo, contraseña.
3. Sistema valida unicidad del correo.
4. Sistema guarda contraseña encriptada.
5. Usuario queda autenticado y redirigido al dashboard.

## 6. Criterios de Aceptación
- El sistema permite registro, login, logout y cambio de contraseña sin errores.
- Las contraseñas están encriptadas en la base de datos (Categoría: Seguridad).

## 7. Pasos de Implementación (Subrequerimientos)
- [ ] **Paso 1:** Configurar base de datos y modelo/tabla `USUARIO` y `CANINO`.
- [ ] **Paso 2:** Crear lógica del Backend para Registro (validando correo único y encriptando contraseña con bcrypt).
- [ ] **Paso 3:** Crear lógica del Backend para Login (generación de token JWT/sesión) y validación de endpoints protegidos.
- [ ] **Paso 4:** Implementar el CRUD de Usuarios (actualización de perfil, cambio de contraseña, eliminación por Admin).
- [ ] **Paso 5:** Implementar el CRUD de Caninos vinculado al usuario logueado.
- [ ] **Paso 6:** Desarrollar vistas del Frontend: Formularios de Registro, Login y Dashboard de Usuario.
- [ ] **Paso 7:** Desarrollar vistas del Frontend: Gestión del perfil y de caninos.
