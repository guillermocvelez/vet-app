-- migration: 20260424000004_estetica_servicios.sql

-- 1. Insertar servicios de estética
INSERT INTO public.servicios (nombre, tipo, precio) VALUES
('Peluquería Canina', 'Estética', 45000),
('Corte de Uñas', 'Estética', 15000),
('Limpieza Bucal', 'Estética', 25000),
('Masaje Relajante', 'Estética', 35000)
ON CONFLICT DO NOTHING;

-- 2. Asegurar personal de estética
INSERT INTO public.veterinarios (nombre, especialidad) VALUES
('Marta Sánchez', 'Estética y Bienestar'),
('Diego Torres', 'Estética y Masoterapia')
ON CONFLICT DO NOTHING;
