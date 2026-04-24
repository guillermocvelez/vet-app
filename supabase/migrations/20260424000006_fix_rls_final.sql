-- migration: 20260424000006_fix_rls_final.sql

-- Limpieza de políticas previas
DROP POLICY IF EXISTS "Veterinarios pueden ver sus citas asignadas" ON public.citas;
DROP POLICY IF EXISTS "Veterinarios pueden actualizar sus citas asignadas" ON public.citas;
DROP POLICY IF EXISTS "Veterinarios pueden ver perfiles de dueños" ON public.usuarios;
DROP POLICY IF EXISTS "Acceso Veterinarios Citas" ON public.citas;
DROP POLICY IF EXISTS "Acceso Veterinarios a Usuarios" ON public.usuarios;

-- 1. Política de Citas: Permitir lectura a veterinarios asignados
CREATE POLICY "vets_select_citas" ON public.citas
FOR SELECT USING (
  id_vet IN (SELECT id_vet FROM public.veterinarios WHERE id_usuario = auth.uid())
);

-- 2. Política de Citas: Permitir actualización (atender cita) a veterinarios asignados
CREATE POLICY "vets_update_citas" ON public.citas
FOR UPDATE USING (
  id_vet IN (SELECT id_vet FROM public.veterinarios WHERE id_usuario = auth.uid())
);

-- 3. Política de Usuarios: Permitir que CUALQUIER veterinario vea los perfiles (para ver nombres de dueños)
CREATE POLICY "vets_select_usuarios" ON public.usuarios
FOR SELECT USING (
  EXISTS (SELECT 1 FROM public.veterinarios WHERE id_usuario = auth.uid())
);

-- 4. Política de Caninos: Permitir que CUALQUIER veterinario vea los caninos
CREATE POLICY "vets_select_caninos" ON public.caninos
FOR SELECT USING (
  EXISTS (SELECT 1 FROM public.veterinarios WHERE id_usuario = auth.uid())
);
