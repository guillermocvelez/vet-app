<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { supabase } from '../utils/supabase'

const router = useRouter()
const nombre = ref('')
const email = ref('')
const password = ref('')
const role = ref('Cliente')
const especialidad = ref('')
const errorMsg = ref('')
const loading = ref(false)

const handleRegister = async () => {
  try {
    loading.value = true
    errorMsg.value = ''
    
    const { data, error } = await supabase.auth.signUp({
      email: email.value,
      password: password.value,
      options: {
        data: {
          nombre: nombre.value,
          rol: role.value,
          especialidad: role.value === 'Veterinario' ? especialidad.value : null
        }
      }
    })
    
    if (error) throw error
    
    if (role.value === 'Veterinario') {
      router.push('/vet-dashboard')
    } else {
      router.push('/dashboard')
    }
  } catch (error) {
    errorMsg.value = error.message
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="min-h-screen flex items-center justify-center p-6 animate-fade bg-surface">
    <div class="w-full max-w-[500px]">
      <div class="text-center mb-10">
        <h1 class="text-4xl font-black text-primary font-display-md mb-2">VetApp</h1>
        <p class="font-body-md text-outline">Crea tu perfil profesional hoy.</p>
      </div>

      <div class="bg-white p-10 rounded-2xl elevated-shadow border border-slate-100">
        <div class="mb-8 text-center">
          <h2 class="text-2xl font-bold text-on-surface font-headline-lg">Únete a la Familia</h2>
          <p class="font-body-md text-outline">Gestiona todo lo relacionado con mascotas en un solo lugar.</p>
        </div>

        <form @submit.prevent="handleRegister" class="space-y-6">
          <div class="space-y-2">
            <label class="font-label-lg text-on-surface">Nombre Completo</label>
            <input type="text" v-model="nombre" required placeholder="Ej. Juan Pérez" class="w-full px-4 py-3 rounded-xl border border-slate-200 focus:border-primary focus:ring-2 focus:ring-primary/20 outline-none transition-all" />
          </div>

          <div class="space-y-2">
            <label class="font-label-lg text-on-surface">Correo Electrónico</label>
            <input type="email" v-model="email" required placeholder="juan@ejemplo.com" class="w-full px-4 py-3 rounded-xl border border-slate-200 focus:border-primary focus:ring-2 focus:ring-primary/20 outline-none transition-all" />
          </div>

          <div class="space-y-2">
            <label class="font-label-lg text-on-surface">Unirse como</label>
            <div class="flex gap-4">
              <label 
                class="flex-1 flex items-center justify-center p-4 rounded-xl border-2 cursor-pointer transition-all font-label-lg"
                :class="role === 'Cliente' ? 'border-primary bg-primary/5 text-primary' : 'border-slate-100 text-outline hover:border-slate-200'"
              >
                <input type="radio" v-model="role" value="Cliente" class="hidden" />
                <span>Cliente / Dueño</span>
              </label>
              <label 
                class="flex-1 flex items-center justify-center p-4 rounded-xl border-2 cursor-pointer transition-all font-label-lg"
                :class="role === 'Veterinario' ? 'border-secondary bg-secondary/5 text-secondary' : 'border-slate-100 text-outline hover:border-slate-200'"
              >
                <input type="radio" v-model="role" value="Veterinario" class="hidden" />
                <span>Veterinario</span>
              </label>
            </div>
          </div>

          <div v-if="role === 'Veterinario'" class="space-y-2 animate-fade">
            <label class="font-label-lg text-on-surface">Especialidad Médica</label>
            <input type="text" v-model="especialidad" required placeholder="Ej. Cirugía, Dermatología" class="w-full px-4 py-3 rounded-xl border border-slate-200 focus:border-primary focus:ring-2 focus:ring-primary/20 outline-none transition-all" />
          </div>

          <div class="space-y-2">
            <label class="font-label-lg text-on-surface">Contraseña</label>
            <input type="password" v-model="password" required placeholder="••••••••" minlength="6" class="w-full px-4 py-3 rounded-xl border border-slate-200 focus:border-primary focus:ring-2 focus:ring-primary/20 outline-none transition-all" />
          </div>

          <div v-if="errorMsg" class="p-4 bg-error-container text-error rounded-xl text-sm font-label-sm">
            {{ errorMsg }}
          </div>

          <button 
            type="submit" 
            :disabled="loading"
            class="w-full bg-primary text-white py-4 rounded-xl font-bold elevated-shadow active:scale-[0.98] transition-all disabled:opacity-70"
          >
            {{ loading ? 'Creando Cuenta...' : 'Registrarse Ahora' }}
          </button>
        </form>

        <div class="mt-8 pt-8 border-t border-slate-100 text-center">
          <p class="font-body-md text-outline">
            ¿Ya tienes una cuenta? 
            <router-link to="/login" class="text-primary font-bold hover:underline">Iniciar Sesión</router-link>
          </p>
        </div>
      </div>
    </div>
  </div>
</template>


