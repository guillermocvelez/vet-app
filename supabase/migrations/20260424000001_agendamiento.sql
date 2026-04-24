-- migration: 20260424000001_agendamiento.sql

-- 1. Tabla: SERVICIOS
CREATE TABLE IF NOT EXISTS public.servicios (
    id_servicio SERIAL PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    tipo VARCHAR(50) NOT NULL, -- Salud, Estética, Nutrición, Guardería, Funeraria
    precio DOUBLE PRECISION
);

ALTER TABLE public.servicios ENABLE ROW LEVEL SECURITY;

-- Los servicios son públicos para lectura
CREATE POLICY "Servicios son visibles para todos" ON public.servicios
    FOR SELECT USING (true);

-- 2. Tabla: VETERINARIOS
CREATE TABLE IF NOT EXISTS public.veterinarios (
    id_vet SERIAL PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    especialidad VARCHAR(60) NOT NULL,
    id_usuario UUID REFERENCES public.usuarios(id) ON DELETE SET NULL -- Opcional: link al usuario si inician sesión
);

ALTER TABLE public.veterinarios ENABLE ROW LEVEL SECURITY;

-- Los veterinarios son públicos para lectura
CREATE POLICY "Veterinarios son visibles para todos" ON public.veterinarios
    FOR SELECT USING (true);

-- 3. Tabla: CITAS
CREATE TABLE IF NOT EXISTS public.citas (
    id_cita SERIAL PRIMARY KEY,
    fecha TIMESTAMP WITH TIME ZONE NOT NULL,
    estado VARCHAR(20) DEFAULT 'Programada' CHECK (estado IN ('Programada', 'Atendida', 'Cancelada')),
    id_canino INT REFERENCES public.caninos(id_canino) ON DELETE CASCADE NOT NULL,
    id_servicio INT REFERENCES public.servicios(id_servicio) ON DELETE RESTRICT NOT NULL,
    id_vet INT REFERENCES public.veterinarios(id_vet) ON DELETE RESTRICT NOT NULL,
    id_usuario UUID REFERENCES public.usuarios(id) ON DELETE CASCADE NOT NULL, -- Para simplificar RLS
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

ALTER TABLE public.citas ENABLE ROW LEVEL SECURITY;

-- Políticas de Citas para Clientes (Dueños de las mascotas)
CREATE POLICY "Clientes pueden ver sus propias citas" ON public.citas
    FOR SELECT USING (auth.uid() = id_usuario);

CREATE POLICY "Clientes pueden agendar citas" ON public.citas
    FOR INSERT WITH CHECK (auth.uid() = id_usuario);

CREATE POLICY "Clientes pueden cancelar/modificar sus citas" ON public.citas
    FOR UPDATE USING (auth.uid() = id_usuario);

-- 4. Trigger para evitar solapamiento de fechas con el mismo veterinario
CREATE OR REPLACE FUNCTION check_cita_overlap()
RETURNS TRIGGER AS $$
DECLARE
    conflicting_cita_id INT;
BEGIN
    SELECT id_cita INTO conflicting_cita_id
    FROM public.citas
    WHERE id_vet = NEW.id_vet
      AND fecha = NEW.fecha
      AND estado != 'Cancelada'
      AND id_cita != COALESCE(NEW.id_cita, -1);

    IF FOUND THEN
        RAISE EXCEPTION 'El veterinario ya tiene una cita asignada en ese horario.';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_check_cita_overlap ON public.citas;
CREATE TRIGGER trg_check_cita_overlap
BEFORE INSERT OR UPDATE ON public.citas
FOR EACH ROW EXECUTE PROCEDURE check_cita_overlap();

-- 5. Insertar Datos Semilla (Seed Data)
INSERT INTO public.servicios (nombre, tipo, precio) VALUES
('Consulta General', 'Salud', 50000),
('Vacunación Antirrábica', 'Salud', 35000),
('Desparasitación', 'Salud', 25000),
('Baño y Peluquería', 'Estética', 45000),
('Limpieza Dental', 'Estética', 80000),
('Asesoría Nutricional', 'Nutrición', 60000)
ON CONFLICT DO NOTHING;

INSERT INTO public.veterinarios (nombre, especialidad) VALUES
('Dr. Roberto Gómez', 'Salud Preventiva'),
('Dra. Ana López', 'Estética y Dermatología'),
('Dr. Carlos Ruiz', 'Nutrición')
ON CONFLICT DO NOTHING;
