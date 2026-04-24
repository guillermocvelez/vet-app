# Módulo 7: Servicios Funerarios (RF07)

> **Nota de Persistencia:** Para todo lo que genere persistencia de datos y backend, se trabajará exclusivamente con **Supabase**.


## 1. Descripción
Permite a los usuarios gestionar el proceso final de vida de sus mascotas con acompañamiento.

## 2. Requerimientos Funcionales
- Solicitud de recogida del canino fallecido.
- Registro del proceso de inhumación o similares.
- Coordinación de entrega de cenizas.
- Consulta del estado de la solicitud funeraria por parte del cliente.
- Pago de servicio funerario (registro de intención, sin pasarela online).

## 3. Entidades Involucradas
- `SERVICIO` (con `tipo = 'Funeraria'`)
- Es necesario un modelo adicional, ej. `SOLICITUD_FUNERARIA`, para manejar los diferentes estados y la dirección de recogida.

## 4. Criterios de Aceptación
- El sistema permite registrar de forma correcta la solicitud de recogida.
- El cliente puede consultar el estado de su solicitud (ej. En proceso, Cenizas listas).

## 5. Pasos de Implementación (Subrequerimientos)
- [ ] **Paso 1:** Añadir los servicios funerarios al catálogo en base de datos.
- [ ] **Paso 2:** Crear modelo `SOLICITUD_FUNERARIA` que incluya campos como: estado del proceso, dirección de recogida e intención de pago.
- [ ] **Paso 3:** Desarrollar endpoint para que el cliente cree una solicitud de recogida funeraria.
- [ ] **Paso 4:** Desarrollar endpoint para consulta y actualización de los estados de la solicitud.
- [ ] **Paso 5:** Desarrollar UI administrativa para que los empleados avancen el estado de las solicitudes (ej. marcar como 'entregado').
- [ ] **Paso 6:** Desarrollar UI del cliente para solicitar el servicio, registrar la intención de pago y ver el progreso de la solicitud.
