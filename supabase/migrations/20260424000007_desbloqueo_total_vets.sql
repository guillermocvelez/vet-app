-- migration: 20260424000007_desbloqueo_total_vets.sql

-- 1. Deshabilitar temporalmente RLS para limpiar
ALTER TABLE public.citas DISABLE ROW LEVEL SECURITY;

-- 2. Borrar absolutamente todas las políticas previas de citas
DROP POLICY IF EXISTS "Clientes pueden ver sus propias citas" ON public.citas;
DROP POLICY IF EXISTS "Clientes pueden agendar citas" ON public.citas;
DROP POLICY IF EXISTS "Clientes pueden cancelar/modificar sus citas" ON public.citas;
DROP POLICY IF EXISTS "Veterinarios pueden ver sus citas asignadas" ON public.citas;
DROP POLICY IF EXISTS "vets_select_citas" ON public.citas;
DROP POLICY IF EXISTS "vets_update_citas" ON public.citas;
DROP POLICY IF EXISTS "Acceso Veterinarios Citas" ON public.citas;

-- 3. Volver a habilitar RLS
ALTER TABLE public.citas ENABLE ROW LEVEL SECURITY;

-- 4. POLÍTICA PARA CLIENTES: Ver solo las suyas (basado en id_usuario)
CREATE POLICY "policy_clientes_citas" ON public.citas
FOR ALL USING (auth.uid() = id_usuario);

-- 5. POLÍTICA PARA VETERINARIOS: Ver y actualizar todas las citas
-- (Si el usuario existe en la tabla veterinarios, tiene acceso total a la tabla citas)
CREATE POLICY "policy_vets_citas_total" ON public.citas
FOR ALL USING (
  EXISTS (SELECT 1 FROM public.veterinarios WHERE id_usuario = auth.uid())
);

-- 6. Asegurar permisos en tablas relacionadas para evitar nulos en los JOINS
ALTER TABLE public.veterinarios DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.veterinarios ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Veterinarios son visibles para todos" ON public.veterinarios;
CREATE POLICY "vets_public_read" ON public.veterinarios FOR SELECT USING (true);

ALTER TABLE public.caninos DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.caninos ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "vets_select_caninos" ON public.caninos;
CREATE POLICY "vets_read_all_caninos" ON public.caninos FOR SELECT USING (
  EXISTS (SELECT 1 FROM public.veterinarios WHERE id_usuario = auth.uid())
  OR auth.uid() = id_usuario
);
