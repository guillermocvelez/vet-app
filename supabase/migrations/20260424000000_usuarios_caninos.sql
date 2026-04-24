-- migration: 01_usuarios_caninos.sql

-- Activar la extensión uuid-ossp si no existe
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Tabla: USUARIOS
CREATE TABLE IF NOT EXISTS public.usuarios (
    id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    rol VARCHAR(20) DEFAULT 'Cliente' CHECK (rol IN ('Cliente', 'Veterinario', 'Administrador', 'Empleado')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Habilitar RLS en usuarios
ALTER TABLE public.usuarios ENABLE ROW LEVEL SECURITY;

-- Políticas de usuarios
CREATE POLICY "Los usuarios pueden ver su propio perfil" ON public.usuarios
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Los usuarios pueden actualizar su propio perfil" ON public.usuarios
    FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Los usuarios pueden insertar su perfil" ON public.usuarios
    FOR INSERT WITH CHECK (auth.uid() = id);

-- Tabla: CANINOS
CREATE TABLE IF NOT EXISTS public.caninos (
    id_canino SERIAL PRIMARY KEY,
    id_usuario UUID REFERENCES public.usuarios(id) ON DELETE CASCADE NOT NULL,
    nombre_canino VARCHAR(50) NOT NULL,
    raza VARCHAR(60),
    edad INT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Habilitar RLS en caninos
ALTER TABLE public.caninos ENABLE ROW LEVEL SECURITY;

-- Políticas de caninos
CREATE POLICY "Clientes pueden ver sus caninos" ON public.caninos
    FOR SELECT USING (auth.uid() = id_usuario);

CREATE POLICY "Clientes pueden insertar sus caninos" ON public.caninos
    FOR INSERT WITH CHECK (auth.uid() = id_usuario);

CREATE POLICY "Clientes pueden actualizar sus caninos" ON public.caninos
    FOR UPDATE USING (auth.uid() = id_usuario);

CREATE POLICY "Clientes pueden eliminar sus caninos" ON public.caninos
    FOR DELETE USING (auth.uid() = id_usuario);

-- Función para insertar automáticamente en public.usuarios al registrar un nuevo usuario en auth.users
CREATE OR REPLACE FUNCTION public.handle_new_user() 
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.usuarios (id, nombre, rol)
  VALUES (new.id, COALESCE(new.raw_user_meta_data->>'nombre', 'Sin Nombre'), 'Cliente');
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger asociado
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();
