# Módulo 6: Alojamiento – Guardería y Hotel Canino (RF06)

> **Nota de Persistencia:** Para todo lo que genere persistencia de datos y backend, se trabajará exclusivamente con **Supabase**.


## 1. Descripción
Módulo para el manejo de ocupación y hospedaje de caninos en modalidades de pasadía o estadía extendida.

## 2. Requerimientos Funcionales
- Consulta de disponibilidad de cupos para: 
  - Guardería pasadía
  - Hotel canino (hospedaje por días)
- Reserva de cupo especificando fecha de entrada y fecha de salida.
- Gestión de ocupación global por parte del administrador.
- Pago de reserva (registro de intención de pago, sin pasarela online).

## 3. Entidades Involucradas
- `SERVICIO` (con `tipo = 'Guardería'`)
- Tabla de reservas: Se requiere un modelo que soporte rangos de fecha, como una tabla `RESERVA` o adaptar el modelo `CITA` con `fecha_fin`.

## 4. Criterios de Aceptación
- El sistema muestra la disponibilidad de cupos en tiempo real y permite reservar exitosamente.

## 5. Pasos de Implementación (Subrequerimientos)
- [ ] **Paso 1:** Definir y crear esquema en base de datos para manejar rangos de fecha (`RESERVA`) y cupos máximos de la clínica.
- [ ] **Paso 2:** Implementar algoritmo en el Backend que consulte los cupos ocupados vs la capacidad total en un rango de fechas.
- [ ] **Paso 3:** Desarrollar endpoint para registrar la reserva (incluyendo la intención de pago registrada).
- [ ] **Paso 4:** Crear módulo administrativo (UI) para que el personal/admin visualice la ocupación actual de guardería/hotel.
- [ ] **Paso 5:** Desarrollar vistas de usuario final para consulta visual de disponibilidad (ej. calendario) y creación de reserva.
