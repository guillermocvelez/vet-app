# VetApp – Sistema de Atención Canina Integral
## Master Requirements Document para Agente de Desarrollo

> **Proyecto:** GPI-G23-2026-001  
> **Cliente objetivo:** Clínicas Veterinarias Legales de Colombia  
> **Plataforma:** Aplicación web (no mobile nativa)  
> **Duración de desarrollo:** 8 semanas académicas (3 mar – 27 abr 2026)  
> **Presupuesto estimado:** $43.800.000 COP

---

## 1. VISIÓN GENERAL DEL SISTEMA

VetApp es una plataforma web que conecta a dueños de mascotas caninas con clínicas veterinarias legales en Colombia. Permite registrarse, autenticarse, y gestionar citas para servicios de salud preventiva/correctiva, estética, nutrición, guardería/hotel canino y servicios funerarios.

**Restricciones de alcance:**
- Solo caninos (no otras especies)
- No incluye pasarela de pagos en línea integrada
- Solo versión web (no app móvil nativa)
- Despliegue en servidor web con URL pública accesible

---

## 2. ACTORES DEL SISTEMA

| Actor | Descripción |
|---|---|
| **Cliente** | Dueño de mascota. Puede registrarse, autenticarse, gestionar perfil de su canino y agendar/cancelar servicios |
| **Veterinario** | Profesional de la clínica. Puede registrarse, consultar su agenda y atender citas asignadas |
| **Administrador** | Gestiona usuarios, catálogo de servicios, disponibilidad y reportes |
| **Empleado** | Personal de soporte de la clínica. Acceso operativo limitado |

---

## 3. MÓDULOS Y REQUERIMIENTOS FUNCIONALES

### 3.1 Módulo de Gestión de Usuarios y Autenticación (RF01)

**Funcionalidades:**
- Registro de cuenta para Cliente y Veterinario con campos: nombre completo, correo electrónico (único), contraseña (encriptada)
- Inicio de sesión con validación de credenciales
- Cierre de sesión
- Actualización de datos personales del perfil
- Cambio de contraseña
- Eliminación de usuarios (solo Administrador)
- Creación y gestión del perfil del canino asociado al cliente: nombre, raza, edad, historial

**Entidades involucradas:**
- `USUARIO (id_usuario PK, nombre VARCHAR(80), correo VARCHAR(100) UK NOT NULL)`
- `CANINO (id_canino PK, id_usuario FK, nombre_canino VARCHAR(50) NOT NULL, raza VARCHAR(60), edad INT)`

**Reglas de negocio:**
- Un usuario puede tener N caninos registrados (relación 1:N)
- El correo debe ser único en el sistema
- Las contraseñas deben almacenarse encriptadas (nunca en texto plano)

---

### 3.2 Módulo de Agendamiento y Reservas (RF02)

**Funcionalidades:**
- Visualización del catálogo de servicios disponibles por categoría
- Consulta de disponibilidad de horarios por servicio y veterinario
- Creación de cita: seleccionar canino, servicio, veterinario disponible y fecha/hora
- Confirmación de cita con estado inicial `Programada`
- Consulta de citas activas e históricas del cliente
- Cancelación de cita por parte del cliente
- Registro de agenda por parte del veterinario
- Impresión/exportación de consulta de cita

**Entidades involucradas:**
- `CITA (id_cita PK, fecha DATETIME NOT NULL, estado VARCHAR(20) NOT NULL, id_canino FK, id_servicio FK, id_vet FK)`
- Estados válidos: `Programada`, `Atendida`, `Cancelada`

**Reglas de negocio:**
- Una cita une exactamente 1 canino + 1 servicio + 1 veterinario en una fecha/hora
- No se pueden crear citas solapadas para el mismo veterinario
- El flujo de agendamiento debe completarse en máximo 3 clics desde la pantalla de servicios

---

### 3.3 Módulo de Salud Preventiva y Correctiva (RF03)

**Funcionalidades:**
- Registro y gestión de los siguientes servicios médicos:
  - Esterilización
  - Vacunación
  - Desparasitación
  - Ecografías y Radiología
  - Cirugías
  - Laboratorios
- Registro del historial clínico del canino por servicio atendido
- Consulta de historial médico por canino

**Entidades involucradas:**
- `SERVICIO (id_servicio PK, nombre VARCHAR(80) NOT NULL, tipo VARCHAR(50) NOT NULL, precio DOUBLE)`
- `VETERINARIO (id_vet PK, nombre VARCHAR(80) NOT NULL, especialidad VARCHAR(60) NOT NULL)`
- Tipo de servicio para este módulo: `Salud`

---

### 3.4 Módulo de Estética y Relajación (RF04)

**Funcionalidades:**
- Agendamiento de citas para los siguientes servicios estéticos:
  - Peluquería
  - Corte de uñas
  - Limpieza bucal
  - Masajes
- Consulta de disponibilidad de horarios del servicio de estética

**Entidades involucradas:**
- `SERVICIO` con tipo `Estética`
- `VETERINARIO` con especialidad `Estética`

---

### 3.5 Módulo de Nutrición (RF05)

**Funcionalidades:**
- Programación de asesorías de nutrición canina
- Registro en talleres sobre alimentación canina
- Consulta de sesiones disponibles

**Entidades involucradas:**
- `SERVICIO` con tipo `Nutrición`

---

### 3.6 Módulo de Alojamiento – Guardería y Hotel Canino (RF06)

**Funcionalidades:**
- Consulta de disponibilidad de cupos para:
  - Guardería pasadía
  - Hotel canino (hospedaje)
- Reserva de cupo con fecha de entrada y salida
- Gestión de ocupación por parte del administrador
- Pago de reserva (registro de intención de pago, sin pasarela online)

**Entidades involucradas:**
- `SERVICIO` con tipo `Guardería`
- Tabla de reservas extiende el modelo de `CITA` o entidad separada `RESERVA`

---

### 3.7 Módulo de Servicios Funerarios (RF07)

**Funcionalidades:**
- Solicitud de recogida del canino fallecido
- Registro del proceso de inhumación
- Coordinación de entrega de cenizas
- Consulta del estado de la solicitud funeraria
- Pago de servicio funerario (registro, sin pasarela online)

**Entidades involucradas:**
- `SERVICIO` con tipo `Funeraria`

---

## 4. REQUERIMIENTOS NO FUNCIONALES

| ID | Categoría | Descripción | Métrica |
|---|---|---|---|
| RNF01 | Usabilidad | Interfaz gráfica amigable e intuitiva | El usuario puede navegar y agendar cualquier servicio en **máximo 3 clics** |
| RNF02 | Despliegue y Disponibilidad | El software debe estar instalado en servidor público y funcional para pruebas | **99% uptime** — accesible por URL pública en semanas 5 y 7 |
| RNF03 | Rendimiento | Procesamiento ágil de solicitudes | Tiempo de respuesta en registro y agendamiento **≤ 3 segundos** |
| RNF04 | Seguridad | Protección de datos personales | Contraseñas y datos sensibles **encriptados en base de datos** (nunca texto plano) |

---

## 5. MODELO DE DATOS – ENTIDADES PRINCIPALES

```sql
-- USUARIO
CREATE TABLE USUARIO (
  id_usuario   INT(11)      PRIMARY KEY AUTO_INCREMENT,
  nombre       VARCHAR(80)  NOT NULL,
  correo       VARCHAR(100) NOT NULL UNIQUE,
  contrasena   VARCHAR(255) NOT NULL  -- almacenar hash, nunca texto plano
);

-- CANINO
CREATE TABLE CANINO (
  id_canino     INT(11)     PRIMARY KEY AUTO_INCREMENT,
  id_usuario    INT(11)     NOT NULL,
  nombre_canino VARCHAR(50) NOT NULL,
  raza          VARCHAR(60),
  edad          INT,
  FOREIGN KEY (id_usuario) REFERENCES USUARIO(id_usuario)
);

-- VETERINARIO
CREATE TABLE VETERINARIO (
  id_vet       INT(11)     PRIMARY KEY AUTO_INCREMENT,
  nombre       VARCHAR(80) NOT NULL,
  especialidad VARCHAR(60) NOT NULL  -- Ej: Cirugía, Estética, Nutrición
);

-- SERVICIO
CREATE TABLE SERVICIO (
  id_servicio INT(11)     PRIMARY KEY AUTO_INCREMENT,
  nombre      VARCHAR(80) NOT NULL,
  tipo        VARCHAR(50) NOT NULL,  -- Salud | Estética | Nutrición | Guardería | Funeraria
  precio      DOUBLE
);

-- CITA
CREATE TABLE CITA (
  id_cita     INT(11)     PRIMARY KEY AUTO_INCREMENT,
  fecha       DATETIME    NOT NULL,
  estado      VARCHAR(20) NOT NULL,  -- Programada | Atendida | Cancelada
  id_canino   INT(11)     NOT NULL,
  id_servicio INT(11)     NOT NULL,
  id_vet      INT(11)     NOT NULL,
  FOREIGN KEY (id_canino)   REFERENCES CANINO(id_canino),
  FOREIGN KEY (id_servicio) REFERENCES SERVICIO(id_servicio),
  FOREIGN KEY (id_vet)      REFERENCES VETERINARIO(id_vet)
);
```

**Relaciones clave:**
- `USUARIO` 1:N `CANINO`
- `CANINO` N:1 `CITA`
- `SERVICIO` N:1 `CITA`
- `VETERINARIO` N:1 `CITA`

---

## 6. FLUJOS PRINCIPALES (CASOS DE USO)

### Flujo: Registro y autenticación
1. Usuario accede a la pantalla de registro
2. Completa: nombre, correo, contraseña
3. Sistema valida unicidad del correo
4. Sistema guarda contraseña encriptada
5. Usuario queda autenticado y redirigido al dashboard

### Flujo: Agendar cita (máx. 3 clics)
1. Cliente autenticado selecciona categoría de servicio (clic 1)
2. Selecciona servicio específico y veterinario disponible con horario (clic 2)
3. Confirma la cita con el canino registrado (clic 3)
4. Sistema crea registro en `CITA` con estado `Programada`
5. Cliente recibe confirmación en pantalla

### Flujo: Veterinario consulta agenda
1. Veterinario inicia sesión
2. Accede a su agenda diaria/semanal
3. Visualiza las citas asignadas con datos del canino y servicio
4. Puede registrar resultado/estado de la atención

---

## 7. CRITERIOS DE ACEPTACIÓN POR MÓDULO

| Módulo | Criterio de aceptación |
|---|---|
| Autenticación | El sistema permite registro, login, logout y cambio de contraseña sin errores |
| Agendamiento | El flujo completo de agendar una cita se completa en ≤ 3 clics |
| Salud | Se pueden agendar los 6 tipos de servicios médicos y guardar historial clínico |
| Estética | Las 4 categorías estéticas son agendables desde la interfaz |
| Nutrición | Se pueden programar asesorías y talleres |
| Alojamiento | El sistema muestra disponibilidad de cupos y permite reservar |
| Funeraria | Se puede registrar solicitud de recogida y consultar estado |
| Despliegue | El aplicativo carga correctamente vía URL pública y es 100% navegable |
| Seguridad | Las contraseñas están encriptadas en la base de datos |
| Rendimiento | Todas las operaciones responden en ≤ 3 segundos |

---

## 8. ARQUITECTURA SUGERIDA

- **Frontend:** Web responsive (HTML/CSS/JS o framework ligero)
- **Backend:** API REST con lógica de negocio para autenticación, agendamiento y módulos
- **Base de datos:** Relacional (MySQL / PostgreSQL) con las 5 entidades definidas
- **Despliegue:** Servidor web con URL pública (hosting compartido o VPS)
- **Seguridad:** Hash de contraseñas (bcrypt o similar), HTTPS en producción

---

## 9. RESTRICCIONES TÉCNICAS Y DE NEGOCIO

- El sistema **no** debe incluir módulos para especies distintas a caninos
- El sistema **no** debe integrar pasarela de pagos en línea (solo registro de intención)
- El sistema **no** debe desarrollarse como app móvil nativa
- Toda funcionalidad debe estar desplegada y accesible para las pruebas de **semana 7** (antes del 20 de abril de 2026)
- El código debe pasar peer review interno antes de merge a rama principal

---

## 10. GLOSARIO

| Término | Definición |
|---|---|
| Canino | Paciente del sistema. Mascota registrada bajo un usuario cliente |
| Cita | Evento que une un canino, un servicio y un veterinario en fecha/hora |
| Servicio | Procedimiento o atención ofrecida por la clínica (médico, estético, nutricional, guardería, funerario) |
| Estado de cita | Indicador del ciclo de vida: `Programada` → `Atendida` / `Cancelada` |
| Especialidad | Área de atención del veterinario (Cirugía, Estética, Nutrición, etc.) |
| Uptime | Porcentaje de tiempo que el servidor está disponible y accesible |
