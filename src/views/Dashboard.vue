<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { supabase } from '../utils/supabase'
import CaninoList from '../components/CaninoList.vue'
import MisCitas from '../components/MisCitas.vue'
import HistorialMedico from '../components/HistorialMedico.vue'
import MisReservas from '../components/MisReservas.vue'
import MisFunerarias from '../components/MisFunerarias.vue'
import MisEsteticas from '../components/MisEsteticas.vue'

const router = useRouter()
const session = ref(null)
const profile = ref(null)
const currentTab = ref('caninos')

onMounted(async () => {
  const { data } = await supabase.auth.getSession()
  session.value = data.session
  
  if (session.value) {
    const { data: userData } = await supabase
      .from('usuarios')
      .select('*')
      .eq('id', session.value.user.id)
      .maybeSingle()
      
    profile.value = userData
  }
})

const tabs = [
  { id: 'caninos', label: 'Mis Mascotas', icon: 'pets' },
  { id: 'citas', label: 'Mis Citas', icon: 'calendar_today' },
  { id: 'estetica', label: 'Estética', icon: 'spa' },
  { id: 'reservas', label: 'Alojamiento', icon: 'hotel' },
  { id: 'funeraria', label: 'Funeraria', icon: 'auto_awesome' },
  { id: 'historial', label: 'Historial Médico', icon: 'clinical_notes' },
]
</script>

<template>
  <div class="animate-fade">
    <div class="bento-grid">
      <!-- Quick Actions / Tonal Card -->
      <div class="col-span-12 lg:col-span-4 flex flex-col gap-6">
        <div 
          @click="router.push('/agendar')"
          class="bg-primary-container text-white p-8 rounded-xl elevated-shadow relative overflow-hidden group cursor-pointer"
        >
          <div class="relative z-10">
            <h3 class="text-2xl font-bold mb-2 font-headline-md">Agendar Cita</h3>
            <p class="font-body-md opacity-90 mb-6">Encuentra el mejor especialista para tu mascota hoy.</p>
            <span class="material-symbols-outlined text-4xl">calendar_month</span>
          </div>
          <div class="absolute -right-4 -bottom-4 opacity-10 group-hover:scale-110 transition-transform duration-500">
            <span class="material-symbols-outlined text-[120px]">medical_services</span>
          </div>
        </div>

        <div class="bg-white p-8 rounded-xl ambient-shadow border border-slate-100 flex flex-col items-center justify-center text-center">
          <div class="w-16 h-16 rounded-full bg-secondary-container/20 flex items-center justify-center text-secondary mb-4">
             <span class="material-symbols-outlined text-3xl">pets</span>
          </div>
          <h3 class="text-xl font-bold text-primary font-headline-md mb-2">Cuidado Integral</h3>
          <p class="font-body-md text-outline">Gestiona todas las necesidades de tus mascotas desde un solo lugar.</p>
        </div>
      </div>

      <!-- Main Content Area with Tabs -->
      <div class="col-span-12 lg:col-span-8 bg-white p-8 rounded-xl ambient-shadow border border-slate-100">
        <div class="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-8">
          <div class="flex gap-2 overflow-x-auto pb-2 scrollbar-hide max-w-full">
            <button 
              v-for="tab in tabs" 
              :key="tab.id"
              @click="currentTab = tab.id"
              class="flex items-center gap-2 px-4 py-2 rounded-full transition-all whitespace-nowrap font-label-lg"
              :class="currentTab === tab.id ? 'bg-primary text-white shadow-md' : 'text-outline hover:bg-surface-container'"
            >
              <span class="material-symbols-outlined text-sm">{{ tab.icon }}</span>
              <span>{{ tab.label }}</span>
            </button>
          </div>
        </div>

        <div class="tab-content min-h-[400px]">
          <div v-if="session" :key="currentTab" class="animate-fade">
            <CaninoList v-if="currentTab === 'caninos'" :userId="session.user.id" />
            <MisCitas v-if="currentTab === 'citas'" />
            <MisEsteticas v-if="currentTab === 'estetica'" />
            <MisReservas v-if="currentTab === 'reservas'" />
            <MisFunerarias v-if="currentTab === 'funeraria'" />
            <HistorialMedico v-if="currentTab === 'historial'" />
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.scrollbar-hide::-webkit-scrollbar {
  display: none;
}
.scrollbar-hide {
  -ms-overflow-style: none;
  scrollbar-width: none;
}
</style>
