<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { supabase } from './utils/supabase'

const route = useRoute()
const router = useRouter()
const userRole = ref(null)
const profile = ref(null)

const showShell = computed(() => {
  const publicPages = ['Login', 'Register']
  return !publicPages.includes(route.name)
})

onMounted(async () => {
  const { data: { session } } = await supabase.auth.getSession()
  if (session) {
    const { data: userData } = await supabase
      .from('usuarios')
      .select('*')
      .eq('id', session.user.id)
      .single()
    profile.value = userData
    userRole.value = userData?.rol
  }
})

const handleLogout = async () => {
  await supabase.auth.signOut()
  userRole.value = null
  profile.value = null
  router.push('/login')
}

// Navigation items based on role (Translated to Spanish)
const clientNav = [
  { to: '/dashboard', icon: 'dashboard', label: 'Panel' },
  // Las pestañas internas se manejarán en Dashboard.vue
]

const vetNav = [
  { to: '/vet-dashboard', icon: 'dashboard', label: 'Agenda Médica' },
  { to: '/vet-historial', icon: 'history', label: 'Historial Pacientes' },
]

const currentNav = computed(() => userRole.value === 'Veterinario' ? vetNav : clientNav)
</script>

<template>
  <div class="min-h-screen bg-background">
    <!-- Sidebar Navigation Shell -->
    <aside v-if="showShell" class="fixed left-0 top-0 h-full w-64 bg-[#F9F7F2] border-r border-slate-200 flex flex-col pt-4 pb-8 z-50">
      <div class="px-6 mb-10">
        <h1 class="text-2xl font-black text-primary font-headline-lg">VetApp</h1>
        <p class="text-sm font-label-sm text-slate-500 uppercase tracking-wider">Cuidado Clínico</p>
      </div>

      <nav class="flex-1 flex flex-col px-3 space-y-1">
        <router-link 
          v-for="item in currentNav" 
          :key="item.to" 
          :to="item.to"
          class="flex items-center gap-3 px-3 py-3 rounded-lg transition-all duration-200 font-label-lg"
          :class="route.path === item.to ? 'bg-blue-50 text-primary border-r-4 border-primary' : 'text-slate-600 hover:bg-slate-100 hover:text-primary'"
        >
          <span class="material-symbols-outlined">{{ item.icon }}</span>
          <span>{{ item.label }}</span>
        </router-link>
      </nav>

      <div class="px-3 mt-auto space-y-1 border-t border-slate-200 pt-6">
        <button 
          v-if="userRole !== 'Veterinario'"
          @click="router.push('/agendar')"
          class="w-full mb-4 bg-primary text-white py-3 px-4 rounded-xl font-label-lg elevated-shadow flex items-center justify-center gap-2 active:scale-95 duration-150"
        >
          <span class="material-symbols-outlined" style="font-variation-settings: 'FILL' 1;">add_circle</span>
          <span>Agendar Cita</span>
        </button>
        
        <button @click="handleLogout" class="w-full flex items-center gap-3 px-3 py-3 rounded-lg text-error hover:bg-red-50 transition-all font-label-lg">
          <span class="material-symbols-outlined">logout</span>
          <span>Cerrar Sesión</span>
        </button>
      </div>
    </aside>

    <!-- Main Content Area -->
    <main :class="{ 'ml-64': showShell }" class="min-h-screen p-6 lg:p-12 max-w-[1440px] mx-auto">
      <!-- Top Header Navigation -->
      <header v-if="showShell" class="flex justify-between items-center mb-12">
        <div class="flex flex-col">
          <h2 class="text-3xl font-bold text-primary font-display-md">
            ¡Hola, {{ profile?.nombre || 'Usuario' }}!
          </h2>
          <p class="font-body-md text-outline">
            {{ userRole === 'Veterinario' ? 'Revisa tu agenda de pacientes para hoy.' : 'Gestiona la salud y citas de tus mascotas.' }}
          </p>
        </div>
        
        <div class="flex items-center gap-6">
          <div class="relative">
            <span class="material-symbols-outlined text-outline cursor-pointer p-2 hover:bg-surface-container rounded-full transition-colors">notifications</span>
          </div>
          <div class="flex items-center gap-3 bg-white p-2 pr-4 rounded-full ambient-shadow border border-slate-100 cursor-pointer hover:bg-slate-50 transition-colors">
            <div class="w-10 h-10 rounded-full bg-primary-fixed flex items-center justify-center text-primary font-bold">
              {{ profile?.nombre?.charAt(0) || 'U' }}
            </div>
            <div class="hidden lg:block text-left">
              <p class="font-label-lg text-on-surface">{{ profile?.nombre }}</p>
              <p class="text-[11px] font-label-sm text-outline uppercase tracking-tighter">{{ userRole }}</p>
            </div>
          </div>
        </div>
      </header>

      <!-- View Content -->
      <router-view v-slot="{ Component }">
        <transition name="fade" mode="out-in">
          <component :is="Component" />
        </transition>
      </router-view>
    </main>
  </div>
</template>

<style scoped>
.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.2s ease, transform 0.2s ease;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
  transform: translateY(10px);
}
</style>
