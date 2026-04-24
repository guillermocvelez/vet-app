-- migration: 20260424000003_registro_veterinarios.sql

-- Actualizar la función handle_new_user para soportar roles y especialidad
CREATE OR REPLACE FUNCTION public.handle_new_user() 
RETURNS TRIGGER AS $$
BEGIN
  -- Insertar en la tabla usuarios con el rol proporcionado en metadata o 'Cliente' por defecto
  INSERT INTO public.usuarios (id, nombre, rol)
  VALUES (
    new.id, 
    COALESCE(new.raw_user_meta_data->>'nombre', 'Sin Nombre'), 
    COALESCE(new.raw_user_meta_data->>'rol', 'Cliente')
  );
  
  -- Si el rol es Veterinario, crear entrada en la tabla veterinarios
  IF (COALESCE(new.raw_user_meta_data->>'rol', 'Cliente') = 'Veterinario') THEN
    INSERT INTO public.veterinarios (nombre, especialidad, id_usuario)
    VALUES (
      COALESCE(new.raw_user_meta_data->>'nombre', 'Dr. Invitado'),
      COALESCE(new.raw_user_meta_data->>'especialidad', 'Salud General'),
      new.id
    );
  END IF;

  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
