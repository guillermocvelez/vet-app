-- migration: 20260424000008_desbloqueo_reservas_vets.sql

-- POLÍTICA PARA VETERINARIOS: Ver todas las reservas de guardería
-- (Si el usuario existe en la tabla veterinarios, tiene acceso a la tabla reservas)
CREATE POLICY "policy_vets_reservas_total" ON public.reservas
FOR ALL USING (
  EXISTS (SELECT 1 FROM public.veterinarios WHERE id_usuario = auth.uid())
);
