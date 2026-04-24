# Módulo 2: Agendamiento y Reservas (RF02)

> **Nota de Persistencia:** Para todo lo que genere persistencia de datos y backend, se trabajará exclusivamente con **Supabase**.


## 1. Descripción
Permite a los clientes agendar citas para los servicios de la clínica, seleccionando al veterinario y la fecha/hora. Los veterinarios pueden consultar su agenda respectiva.

## 2. Requerimientos Funcionales
- Visualización del catálogo de servicios disponibles por categoría.
- Consulta de disponibilidad de horarios por servicio y veterinario.
- Creación de cita: seleccionar canino, servicio, veterinario disponible y fecha/hora.
- Confirmación de cita con estado inicial `Programada`.
- Consulta de citas activas e históricas del cliente.
- Cancelación de cita por parte del cliente.
- Registro de agenda por parte del veterinario.
- Impresión/exportación de consulta de cita.

## 3. Reglas de Negocio
- Una cita une exactamente 1 canino + 1 servicio + 1 veterinario en una fecha/hora.
- No se pueden crear citas solapadas para el mismo veterinario.
- El flujo de agendamiento debe completarse en máximo 3 clics desde la pantalla de servicios.

## 4. Entidades Involucradas
- `SERVICIO (id_servicio PK, nombre VARCHAR(80) NOT NULL, tipo VARCHAR(50) NOT NULL, precio DOUBLE)`
- `VETERINARIO (id_vet PK, nombre VARCHAR(80) NOT NULL, especialidad VARCHAR(60) NOT NULL)`
- `CITA (id_cita PK, fecha DATETIME NOT NULL, estado VARCHAR(20) NOT NULL, id_canino FK, id_servicio FK, id_vet FK)`
  - Estados permitidos: `Programada`, `Atendida`, `Cancelada`.

## 5. Flujos de Usuario (Casos de Uso)
**Flujo: Agendar cita**
1. Cliente autenticado selecciona categoría de servicio (clic 1).
2. Selecciona servicio específico y veterinario disponible con horario (clic 2).
3. Confirma la cita con el canino registrado (clic 3).
4. Sistema crea registro en `CITA` con estado `Programada`.
5. Cliente recibe confirmación en pantalla.

**Flujo: Veterinario consulta agenda**
1. Veterinario inicia sesión.
2. Accede a su agenda diaria/semanal.
3. Visualiza las citas asignadas con datos del canino y servicio.
4. Puede registrar resultado/estado de la atención.

## 6. Criterios de Aceptación
- El flujo completo de agendar una cita se completa en ≤ 3 clics.

## 7. Pasos de Implementación (Subrequerimientos)
- [ ] **Paso 1:** Crear modelos `SERVICIO`, `VETERINARIO` y `CITA` en la base de datos.
- [ ] **Paso 2:** Desarrollar endpoints para listar servicios y veterinarios.
- [ ] **Paso 3:** Implementar lógica backend de consulta de disponibilidad de horarios (evitando solapamientos).
- [ ] **Paso 4:** Crear endpoint para registrar una nueva cita en estado `Programada`.
- [ ] **Paso 5:** Desarrollar interfaz UI de cliente para el flujo de agendamiento cumpliendo la regla de los 3 clics.
- [ ] **Paso 6:** Crear sección UI en perfil de cliente para consultar o cancelar sus citas.
- [ ] **Paso 7:** Desarrollar interfaz UI para el dashboard del veterinario (consulta de agenda).
- [ ] **Paso 8:** Implementar función backend/frontend para exportar o imprimir comprobante de la cita.
