-- migration: 20260424000005_nutricion_talleres.sql

-- 1. Agregar columna para identificar servicios grupales
ALTER TABLE public.servicios ADD COLUMN IF NOT EXISTS es_grupal BOOLEAN DEFAULT FALSE;

-- 2. Insertar servicios de Nutrición
INSERT INTO public.servicios (nombre, tipo, precio, es_grupal) VALUES
('Asesoría Nutricional Personalizada', 'Nutrición', 60000, FALSE),
('Taller de Cocina Natural para Perros', 'Nutrición', 40000, TRUE),
('Taller de Alimentación BARF', 'Nutrición', 45000, TRUE)
ON CONFLICT DO NOTHING;

-- 3. Actualizar función de solapamiento para soportar servicios grupales
CREATE OR REPLACE FUNCTION check_cita_overlap()
RETURNS TRIGGER AS $$
DECLARE
    conflicting_cita_id INT;
    v_es_grupal BOOLEAN;
BEGIN
    -- Obtener si el servicio de la nueva cita es grupal
    SELECT es_grupal INTO v_es_grupal FROM public.servicios WHERE id_servicio = NEW.id_servicio;

    -- Si NO es grupal, verificar que el veterinario no tenga otra cita individual
    -- Si es grupal, permitimos múltiples registros en el mismo horario
    IF NOT v_es_grupal THEN
        SELECT id_cita INTO conflicting_cita_id
        FROM public.citas c
        JOIN public.servicios s ON c.id_servicio = s.id_servicio
        WHERE c.id_vet = NEW.id_vet
          AND c.fecha = NEW.fecha
          AND c.estado != 'Cancelada'
          AND s.es_grupal = FALSE -- Solo choca con otras citas individuales
          AND c.id_cita != COALESCE(NEW.id_cita, -1);

        IF FOUND THEN
            RAISE EXCEPTION 'El especialista ya tiene una cita individual asignada en ese horario.';
        END IF;
    END IF;

    -- Nota: Podríamos agregar un límite de cupos para los talleres aquí en el futuro.
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
