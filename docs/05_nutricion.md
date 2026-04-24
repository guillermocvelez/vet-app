# Módulo 5: Nutrición (RF05)

> **Nota de Persistencia:** Para todo lo que genere persistencia de datos y backend, se trabajará exclusivamente con **Supabase**.


## 1. Descripción
Gestiona la programación de asesorías nutricionales y participación en talleres de alimentación canina.

## 2. Requerimientos Funcionales
- Programación de asesorías de nutrición canina (citas 1 a 1).
- Registro en talleres sobre alimentación canina.
- Consulta de sesiones disponibles.

## 3. Entidades Involucradas
- `SERVICIO` (con `tipo = 'Nutrición'`)

## 4. Criterios de Aceptación
- El sistema permite programar adecuadamente asesorías (citas) y talleres.

## 5. Pasos de Implementación (Subrequerimientos)
- [ ] **Paso 1:** Agregar servicios de asesoría y talleres en la tabla `SERVICIO` con tipo `Nutrición`.
- [ ] **Paso 2:** (Opcional) Adaptar lógica de agendamiento si los "talleres" manejan múltiples cupos por sesión. Si son individuales, se maneja como cita normal.
- [ ] **Paso 3:** Añadir sección específica en el Frontend para visualizar y agendar las sesiones y talleres de nutrición.
- [ ] **Paso 4:** Validar que los talleres o citas se muestren en la agenda del cliente una vez confirmados.
