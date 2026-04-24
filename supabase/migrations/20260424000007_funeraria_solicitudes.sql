-- migration: 20260424000007_funeraria_solicitudes.sql

-- 1. Insertar servicios funerarios
INSERT INTO public.servicios (nombre, tipo, precio) VALUES
('Servicio Funerario Integral', 'Funeraria', 850000),
('Cremación Individual + Urna', 'Funeraria', 600000),
('Cremación Colectiva', 'Funeraria', 250000)
ON CONFLICT DO NOTHING;

-- 2. Tabla: SOLICITUDES_FUNERARIAS
CREATE TABLE IF NOT EXISTS public.solicitudes_funerarias (
    id_solicitud SERIAL PRIMARY KEY,
    id_usuario UUID REFERENCES public.usuarios(id) ON DELETE CASCADE NOT NULL,
    id_canino INT REFERENCES public.caninos(id_canino) ON DELETE CASCADE NOT NULL,
    id_servicio INT REFERENCES public.servicios(id_servicio) ON DELETE RESTRICT NOT NULL,
    direccion_recogida TEXT NOT NULL,
    estado VARCHAR(20) DEFAULT 'Solicitado' CHECK (estado IN ('Solicitado', 'Recogido', 'En Proceso', 'Cenizas Listas', 'Entregado', 'Cancelado')),
    intencion_pago VARCHAR(30) DEFAULT 'Pendiente',
    notas TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Habilitar RLS
ALTER TABLE public.solicitudes_funerarias ENABLE ROW LEVEL SECURITY;

-- Políticas
CREATE POLICY "Usuarios pueden ver sus solicitudes funerarias" ON public.solicitudes_funerarias
    FOR SELECT USING (auth.uid() = id_usuario);

CREATE POLICY "Usuarios pueden crear sus solicitudes funerarias" ON public.solicitudes_funerarias
    FOR INSERT WITH CHECK (auth.uid() = id_usuario);

-- 3. Trigger para actualizar updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER trg_update_solicitudes_funerarias_updated_at
    BEFORE UPDATE ON public.solicitudes_funerarias
    FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
