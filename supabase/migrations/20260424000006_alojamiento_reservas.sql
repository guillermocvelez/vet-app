-- migration: 20260424000006_alojamiento_reservas.sql

-- 1. Agregar capacidad a la tabla de servicios
ALTER TABLE public.servicios ADD COLUMN IF NOT EXISTS capacidad INT DEFAULT 1;

-- 2. Actualizar servicios existentes con capacidad lógica
UPDATE public.servicios SET capacidad = 20 WHERE tipo = 'Salud';
UPDATE public.servicios SET capacidad = 5 WHERE tipo = 'Estética';

-- 3. Insertar servicios de Alojamiento
INSERT INTO public.servicios (nombre, tipo, precio, capacidad) VALUES
('Guardería Pasadía', 'Guardería', 30000, 30),
('Hotel Canino Standard', 'Guardería', 50000, 15),
('Hotel Canino Suite', 'Guardería', 80000, 5)
ON CONFLICT DO NOTHING;

-- 4. Tabla: RESERVAS (Para rangos de fechas)
CREATE TABLE IF NOT EXISTS public.reservas (
    id_reserva SERIAL PRIMARY KEY,
    id_usuario UUID REFERENCES public.usuarios(id) ON DELETE CASCADE NOT NULL,
    id_canino INT REFERENCES public.caninos(id_canino) ON DELETE CASCADE NOT NULL,
    id_servicio INT REFERENCES public.servicios(id_servicio) ON DELETE RESTRICT NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    estado VARCHAR(20) DEFAULT 'Programada' CHECK (estado IN ('Programada', 'En Curso', 'Completada', 'Cancelada')),
    intencion_pago VARCHAR(30) DEFAULT 'Pendiente', -- Efectivo, Transferencia, Pendiente
    total DOUBLE PRECISION,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    CONSTRAINT check_fechas CHECK (fecha_fin >= fecha_inicio)
);

-- Habilitar RLS
ALTER TABLE public.reservas ENABLE ROW LEVEL SECURITY;

-- Políticas
CREATE POLICY "Usuarios pueden ver sus reservas" ON public.reservas
    FOR SELECT USING (auth.uid() = id_usuario);

CREATE POLICY "Usuarios pueden crear sus reservas" ON public.reservas
    FOR INSERT WITH CHECK (auth.uid() = id_usuario);

CREATE POLICY "Usuarios pueden actualizar sus reservas" ON public.reservas
    FOR UPDATE USING (auth.uid() = id_usuario);

-- 5. Función para verificar disponibilidad en un rango de fechas
CREATE OR REPLACE FUNCTION check_disponibilidad(p_servicio_id INT, p_inicio DATE, p_fin DATE)
RETURNS INT AS $$
DECLARE
    v_capacidad INT;
    v_ocupados INT;
BEGIN
    -- Obtener capacidad total del servicio
    SELECT capacidad INTO v_capacidad FROM public.servicios WHERE id_servicio = p_servicio_id;
    
    -- Contar reservas que se solapan en el rango
    -- Una reserva se solapa si: (inicio_reserva <= p_fin) AND (fin_reserva >= p_inicio)
    SELECT COUNT(*) INTO v_ocupados
    FROM public.reservas
    WHERE id_servicio = p_servicio_id
      AND estado != 'Cancelada'
      AND fecha_inicio <= p_fin
      AND fecha_fin >= p_inicio;
      
    RETURN v_capacidad - v_ocupados;
END;
$$ LANGUAGE plpgsql;
