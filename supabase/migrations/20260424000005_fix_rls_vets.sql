-- migration: 20260424000005_fix_rls_vets.sql

-- 1. Políticas para la tabla CITAS (permitir a los veterinarios ver y actualizar sus citas)
CREATE POLICY "Veterinarios pueden ver sus citas asignadas" ON public.citas
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM public.veterinarios v 
            WHERE v.id_usuario = auth.uid() 
            AND v.id_vet = public.citas.id_vet
        )
    );

CREATE POLICY "Veterinarios pueden actualizar sus citas asignadas" ON public.citas
    FOR UPDATE USING (
        EXISTS (
            SELECT 1 FROM public.veterinarios v 
            WHERE v.id_usuario = auth.uid() 
            AND v.id_vet = public.citas.id_vet
        )
    );

-- 2. Políticas para la tabla CANINOS (permitir a los veterinarios ver los caninos en sus citas)
CREATE POLICY "Veterinarios pueden ver caninos asignados a sus citas" ON public.caninos
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM public.veterinarios v
            JOIN public.citas c ON c.id_vet = v.id_vet
            WHERE v.id_usuario = auth.uid()
            AND c.id_canino = public.caninos.id_canino
        )
        OR 
        EXISTS (
            SELECT 1 FROM public.usuarios u
            WHERE u.id = auth.uid() AND u.rol = 'Veterinario'
        )
    );

-- 3. Políticas para la tabla USUARIOS (permitir a los veterinarios ver los dueños de sus pacientes)
CREATE POLICY "Veterinarios pueden ver perfiles de dueños" ON public.usuarios
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM public.usuarios u
            WHERE u.id = auth.uid() AND u.rol = 'Veterinario'
        )
    );
