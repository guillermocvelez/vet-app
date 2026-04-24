# Módulo 4: Estética y Relajación (RF04)

> **Nota de Persistencia:** Para todo lo que genere persistencia de datos y backend, se trabajará exclusivamente con **Supabase**.


## 1. Descripción
Permite gestionar servicios orientados al embellecimiento y relajación canina.

## 2. Requerimientos Funcionales
- Agendamiento de citas para servicios estéticos: 
  - Peluquería
  - Corte de uñas
  - Limpieza bucal
  - Masajes
- Consulta de disponibilidad de horarios específicos para este tipo de servicios.

## 3. Entidades Involucradas
- `SERVICIO` (con `tipo = 'Estética'`)
- `VETERINARIO` o Personal (con `especialidad = 'Estética'`)

## 4. Criterios de Aceptación
- Las 4 categorías estéticas mencionadas son agendables correctamente desde la interfaz.

## 5. Pasos de Implementación (Subrequerimientos)
- [ ] **Paso 1:** Poblar la tabla `SERVICIO` con los 4 servicios de estética.
- [ ] **Paso 2:** Registrar personal en `VETERINARIO` que tenga la especialidad asignada para atender estética.
- [ ] **Paso 3:** Implementar en el Frontend la navegación correspondiente a la categoría "Estética" en el catálogo.
- [ ] **Paso 4:** Asegurar mediante validaciones en Backend/Frontend que las citas de estética se asignan exclusivamente al personal correcto.
