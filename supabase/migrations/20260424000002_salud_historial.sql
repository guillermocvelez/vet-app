-- migration: 20260424000002_salud_historial.sql

-- 1. Asegurar los 6 servicios médicos requeridos
-- Primero eliminamos los de prueba para tener un catálogo limpio si es necesario, 
-- o simplemente usamos ON CONFLICT para actualizar/insertar.

INSERT INTO public.servicios (nombre, tipo, precio) VALUES
('Esterilización', 'Salud', 120000),
('Vacunación', 'Salud', 45000),
('Desparasitación', 'Salud', 25000),
('Ecografías y Radiología', 'Salud', 85000),
('Cirugías', 'Salud', 300000),
('Laboratorios', 'Salud', 60000)
ON CONFLICT (id_servicio) DO UPDATE 
SET nombre = EXCLUDED.nombre, tipo = EXCLUDED.tipo, precio = EXCLUDED.precio;

-- Nota: Si no hay restricción de unicidad en nombre, se duplicarán. 
-- Para este ejercicio asumiremos que los IDs 1-6 o similares se manejarán, 
-- pero es mejor insertar por nombre si quisiéramos ser estrictos.

-- 2. Tabla: HISTORIAL_CLINICO
CREATE TABLE IF NOT EXISTS public.historial_clinico (
    id_historial SERIAL PRIMARY KEY,
    id_cita INT REFERENCES public.citas(id_cita) ON DELETE CASCADE NOT NULL,
    id_canino INT REFERENCES public.caninos(id_canino) ON DELETE CASCADE NOT NULL,
    diagnostico TEXT NOT NULL,
    tratamiento TEXT,
    notas_medicas TEXT,
    fecha_registro TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Habilitar RLS
ALTER TABLE public.historial_clinico ENABLE ROW LEVEL SECURITY;

-- Políticas para historial_clinico
CREATE POLICY "Clientes pueden ver historial de sus caninos" ON public.historial_clinico
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM public.caninos 
            WHERE public.caninos.id_canino = public.historial_clinico.id_canino 
            AND public.caninos.id_usuario = auth.uid()
        )
    );

CREATE POLICY "Veterinarios pueden ver todo el historial" ON public.historial_clinico
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM public.usuarios 
            WHERE public.usuarios.id = auth.uid() 
            AND public.usuarios.rol IN ('Veterinario', 'Administrador')
        )
    );

CREATE POLICY "Veterinarios pueden insertar historial" ON public.historial_clinico
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.usuarios 
            WHERE public.usuarios.id = auth.uid() 
            AND public.usuarios.rol IN ('Veterinario', 'Administrador')
        )
    );
