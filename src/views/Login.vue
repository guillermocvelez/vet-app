<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { supabase } from '../utils/supabase'

const router = useRouter()
const email = ref('')
const password = ref('')
const errorMsg = ref('')
const loading = ref(false)

const handleLogin = async () => {
  try {
    loading.value = true
    errorMsg.value = ''
    const { error } = await supabase.auth.signInWithPassword({
      email: email.value,
      password: password.value,
    })
    
    if (error) throw error
    
    const { data: { user } } = await supabase.auth.getUser()
    const { data: profile } = await supabase
      .from('usuarios')
      .select('rol')
      .eq('id', user.id)
      .single()
      
    if (profile?.rol === 'Veterinario') {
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
    <div class="w-full max-w-[450px]">
      <div class="text-center mb-10">
        <h1 class="text-4xl font-black text-primary font-display-md mb-2">VetApp</h1>
        <p class="font-body-md text-outline">Cuidado Clínico y Empatía</p>
      </div>

      <div class="bg-white p-10 rounded-2xl elevated-shadow border border-slate-100">
        <div class="mb-8">
          <h2 class="text-2xl font-bold text-on-surface font-headline-lg">Bienvenido</h2>
          <p class="font-body-md text-outline">Por favor ingresa tus datos para continuar.</p>
        </div>

        <form @submit.prevent="handleLogin" class="space-y-6">
          <div class="space-y-2">
            <label class="font-label-lg text-on-surface">Correo Electrónico</label>
            <input 
              type="email" 
              v-model="email" 
              required 
              placeholder="nombre@ejemplo.com"
              class="w-full px-4 py-3 rounded-xl border border-slate-200 focus:border-primary focus:ring-2 focus:ring-primary/20 outline-none transition-all"
            />
          </div>

          <div class="space-y-2">
            <label class="font-label-lg text-on-surface">Contraseña</label>
            <input 
              type="password" 
              v-model="password" 
              required 
              placeholder="••••••••"
              class="w-full px-4 py-3 rounded-xl border border-slate-200 focus:border-primary focus:ring-2 focus:ring-primary/20 outline-none transition-all"
            />
          </div>

          <div v-if="errorMsg" class="p-4 bg-error-container text-error rounded-xl text-sm font-label-sm">
            {{ errorMsg }}
          </div>

          <button 
            type="submit" 
            :disabled="loading"
            class="w-full bg-primary text-white py-4 rounded-xl font-bold elevated-shadow active:scale-[0.98] transition-all disabled:opacity-70"
          >
            {{ loading ? 'Iniciando sesión...' : 'Iniciar Sesión' }}
          </button>
        </form>

        <div class="mt-8 pt-8 border-t border-slate-100 text-center">
          <p class="font-body-md text-outline">
            ¿No tienes una cuenta? 
            <router-link to="/register" class="text-primary font-bold hover:underline">Regístrate gratis</router-link>
          </p>
        </div>
      </div>
    </div>
  </div>
</template>
