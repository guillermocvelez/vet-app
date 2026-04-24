# Requerimientos Transversales y Arquitectura Base

> **Nota de Persistencia:** Para todo lo que genere persistencia de datos y backend, se trabajará exclusivamente con **Supabase**.


## 1. Arquitectura y Tecnologías
- **Frontend:** Vue.js (framework progresivo de JavaScript).
- **Backend y Base de Datos:** Supabase (PostgreSQL como servicio, Autenticación, Storage, etc.).
- **Despliegue:** Servidor web con URL pública (Netlify, Vercel o VPS) y HTTPS.
- **Seguridad:** Autenticación gestionada por Supabase (Row Level Security en base de datos).

## 2. Restricciones y No Funcionales
- Solo versión web, no móvil nativa.
- Sistema exclusivo para caninos (no otras especies).
- Sin pasarela de pagos en línea integrada, solo registro de intención de pago.
- Tiempo de respuesta de las operaciones ≤ 3 segundos (RNF03).
- Navegación amigable: Todo debe agendarse en máximo 3 clics (RNF01).
- Despliegue listo para semana 7, Uptime esperado 99% (RNF02).

## 3. Pasos de Implementación Inicial (Setup)
- [x] **Paso 1:** Inicializar proyecto de Frontend con Vue.js (Vite) e instalar cliente `@supabase/supabase-js`.
- [x] **Paso 2:** Configurar conexión de Supabase en `.env.local` y utilidades (`utils/supabase.ts`).
- [ ] **Paso 3:** Configurar el proyecto de Supabase (crear proyecto, obtener llaves).
- [ ] **Paso 4:** Ejecutar los scripts iniciales DDL en Supabase para la creación de las tablas principales y configurar RLS (Row Level Security).
- [ ] **Paso 5:** Configurar enrutamiento básico (Vue Router) y sistema de diseño/UI (ej. TailwindCSS o CSS puro).
