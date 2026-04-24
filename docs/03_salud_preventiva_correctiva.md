# Módulo 3: Salud Preventiva y Correctiva (RF03)

> **Nota de Persistencia:** Para todo lo que genere persistencia de datos y backend, se trabajará exclusivamente con **Supabase**.


## 1. Descripción
Maneja el agendamiento y la gestión del historial médico para los servicios de salud de la clínica.

## 2. Requerimientos Funcionales
- Registro y gestión de servicios médicos: 
  - Esterilización
  - Vacunación
  - Desparasitación
  - Ecografías y Radiología
  - Cirugías
  - Laboratorios
- Registro del historial clínico del canino por servicio atendido.
- Consulta de historial médico por canino.

## 3. Entidades Involucradas
- `SERVICIO` (con `tipo = 'Salud'`)
- `VETERINARIO` (con especialidad en áreas médicas).
- Se requerirá un modelo adicional (Ej: `HISTORIAL_CLINICO`) relacionado al `CANINO` y la `CITA` para guardar notas del veterinario.

## 4. Criterios de Aceptación
- Se pueden agendar los 6 tipos de servicios médicos.
- Se puede guardar y consultar el historial clínico.

## 5. Pasos de Implementación (Subrequerimientos)
- [ ] **Paso 1:** Poblar catálogo en la base de datos con los 6 servicios médicos iniciales.
- [ ] **Paso 2:** Crear tabla/entidad `HISTORIAL_CLINICO` vinculada a la Cita o al Canino.
- [ ] **Paso 3:** Modificar flujo del veterinario (Frontend/Backend) para agregar notas médicas o diagnóstico tras atender la cita.
- [ ] **Paso 4:** Desarrollar endpoint para que el cliente o veterinario consulte el historial clínico de un canino.
- [ ] **Paso 5:** Implementar UI en el perfil del cliente y veterinario para listar el historial médico.
