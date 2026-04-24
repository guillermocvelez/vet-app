<script setup>
import { ref, onMounted } from 'vue'
import { supabase } from '../utils/supabase'
import { useRouter } from 'vue-router'
import AtenderCitaModal from '../components/AtenderCitaModal.vue'

const router = useRouter()
const agenda = ref([])
const loading = ref(true)
const session = ref(null)
const profile = ref(null)
const showModal = ref(false)
const selectedCita = ref(null)

const currentTab = ref('consultas')
const reservas = ref([])
const loadingReservas = ref(false)

const fetchReservas = async () => {
  loadingReservas.value = true
  const { data, error } = await supabase
    .from('reservas')
    .select(`
      *,
      caninos (nombre_canino, raza),
      servicios (nombre),
      usuarios (nombre)
    `)
    .order('fecha_inicio', { ascending: false })
    
  if (!error) {
    reservas.value = data || []
  }
  loadingReservas.value = false
}

const fetchAgenda = async (idVet) => {
  loading.value = true
  console.log('[DEBUG] PRUEBA DE FUERZA BRUTA: Trayendo TODAS las citas de la tabla...')
  
  const { data, error } = await supabase
    .from('citas')
    .select('*')
    
  if (error) {
    console.error('¡ERROR DE SUPABASE!', error)
  } else {
    console.log('--- INSPECCIÓN DE DATOS (TODAS LAS CITAS) ---')
    console.table(data)
    console.log('Tu id_vet buscado es:', idVet)
    
    // Intentar filtrar manualmente en JS para ver qué pasa
    const manualFilter = data?.filter(c => Number(c.id_vet) === Number(idVet))
    console.log('Filtrado manual en JS por id_vet:', manualFilter)
    
    agenda.value = data?.filter(c => c.estado === 'Programada' && Number(c.id_vet) === Number(idVet)) || []
  }
  loading.value = false
}

onMounted(async () => {
  loading.value = true
  const { data: { session: currentSession } } = await supabase.auth.getSession()
  session.value = currentSession
  
  if (session.value) {
    // 1. Perfil de usuario
    const { data: userData } = await supabase
      .from('usuarios')
      .select('*')
      .eq('id', session.value.user.id)
      .single()
    profile.value = userData

    // 2. Obtener el entero id_vet
    const { data: vetData } = await supabase
      .from('veterinarios')
      .select('id_vet')
      .eq('id_usuario', session.value.user.id)
      .maybeSingle()
    
      if (vetData) {
        const numericId = Number(vetData.id_vet)
        console.log('Vinculación exitosa. ID Veterinario (entero):', numericId)
        profile.value.id_vet = numericId
        fetchAgenda(numericId)
      } else {
        loading.value = false
        console.warn('Este usuario no tiene un registro vinculado en la tabla veterinarios.')
      }
      fetchReservas()
  }
})

const abrirModalAtencion = (cita) => {
  selectedCita.value = cita
  showModal.value = true
}

const handleAtencionSuccess = () => {
  if (profile.value?.id_vet) {
    fetchAgenda(profile.value.id_vet)
  }
}
</script>

<template>
  <div class="animate-fade">
    <div class="bento-grid">
      <!-- Stats Sidebar -->
      <div class="col-span-12 lg:col-span-4 flex flex-col gap-6">
        <div class="bg-secondary text-white p-8 rounded-xl elevated-shadow relative overflow-hidden">
          <div class="relative z-10">
            <p class="text-xs uppercase tracking-widest opacity-80 font-label-sm mb-2">Carga de Hoy</p>
            <h3 class="text-4xl font-bold font-display-md mb-1">{{ currentTab === 'consultas' ? agenda.length : reservas.length }}</h3>
            <p class="font-body-md opacity-90">{{ currentTab === 'consultas' ? 'Citas pendientes' : 'Reservas activas' }}</p>
          </div>
          <div class="absolute -right-4 -bottom-4 opacity-10">
            <span class="material-symbols-outlined text-[120px]">{{ currentTab === 'consultas' ? 'calendar_today' : 'hotel' }}</span>
          </div>
        </div>

        <div class="bg-white p-8 rounded-xl ambient-shadow border border-slate-100 flex flex-col items-center justify-center text-center">
          <div class="w-16 h-16 rounded-full bg-primary-container/10 flex items-center justify-center text-primary mb-4">
             <span class="material-symbols-outlined text-3xl">medical_services</span>
          </div>
          <h3 class="text-xl font-bold text-primary font-headline-md mb-2">Panel Profesional</h3>
          <p class="font-body-md text-outline">Gestiona tu agenda médica y atiende a tus pacientes con eficiencia.</p>
        </div>
      </div>

      <!-- Main Agenda Area -->
        <div class="col-span-12 lg:col-span-8 bg-white p-8 rounded-xl ambient-shadow border border-slate-100">
        
        <!-- Tabs Navigation -->
        <div class="flex flex-col sm:flex-row justify-between items-start sm:items-center mb-8 gap-4">
          <div class="flex bg-surface-container rounded-xl p-1 w-full sm:w-auto">
            <button 
              @click="currentTab = 'consultas'"
              class="flex-1 sm:flex-none px-6 py-2 rounded-lg font-bold text-sm transition-all"
              :class="currentTab === 'consultas' ? 'bg-white text-primary elevated-shadow' : 'text-outline hover:text-on-surface'"
            >
              Consultas Médicas
            </button>
            <button 
              @click="currentTab = 'guarderia'"
              class="flex-1 sm:flex-none px-6 py-2 rounded-lg font-bold text-sm transition-all"
              :class="currentTab === 'guarderia' ? 'bg-white text-primary elevated-shadow' : 'text-outline hover:text-on-surface'"
            >
              Guardería
            </button>
          </div>
          
          <button 
            @click="currentTab === 'consultas' ? fetchAgenda(profile?.id_vet) : fetchReservas()" 
            class="text-primary font-bold flex items-center gap-2 hover:underline"
          >
            <span class="material-symbols-outlined text-sm">refresh</span>
            <span>Actualizar</span>
          </button>
        </div>

        <!-- Consultas View -->
        <div v-if="currentTab === 'consultas'">
          <div v-if="loading" class="flex flex-col items-center justify-center py-12 text-outline">
            <span class="material-symbols-outlined animate-spin text-4xl mb-4">sync</span>
            <p>Cargando tu agenda...</p>
          </div>

          <div v-else-if="profile && !profile.id_vet" class="flex flex-col items-center justify-center py-12 text-error bg-error/5 rounded-xl border border-dashed border-error/20">
            <span class="material-symbols-outlined text-4xl mb-4">person_search</span>
            <p class="font-bold">Error de vinculación profesional</p>
            <p class="text-sm px-8 text-center mt-2 opacity-80">Tu usuario tiene el rol "Veterinario", pero no está vinculado a ningún registro en la tabla de especialistas. Contacta al administrador para vincular tu ID: {{ session?.user.id }}</p>
          </div>

          <div v-else-if="agenda.length === 0" class="flex flex-col items-center justify-center py-12 text-outline bg-surface rounded-xl border border-dashed border-slate-200">
            <span class="material-symbols-outlined text-4xl mb-4">event_available</span>
            <p>No tienes citas programadas para hoy.</p>
          </div>

          <div v-else class="space-y-4">
            <div 
              v-for="cita in agenda" 
              :key="cita.id_cita"
              class="flex flex-wrap lg:flex-nowrap items-center gap-6 p-6 rounded-xl border border-slate-100 hover:border-primary/20 transition-all bg-surface group"
            >
              <!-- Date/Time Block -->
              <div class="flex flex-col items-center justify-center bg-white border border-slate-100 rounded-xl p-3 min-w-[100px] elevated-shadow group-hover:scale-105 transition-transform">
                <span class="text-xs font-bold text-outline uppercase tracking-widest font-label-sm">
                  {{ new Date(cita.fecha).toLocaleDateString('es-CO', { month: 'short' }) }}
                </span>
                <span class="text-3xl font-bold text-primary font-display-md">
                  {{ new Date(cita.fecha).getDate() }}
                </span>
                <span class="text-sm font-bold text-on-surface font-label-lg">
                  {{ new Date(cita.fecha).toLocaleTimeString('es-CO', { hour: '2-digit', minute: '2-digit' }) }}
                </span>
              </div>

              <!-- Patient Info -->
              <div class="flex-1">
                <div class="flex items-center gap-2 mb-2">
                  <span class="bg-primary/10 text-primary px-3 py-1 rounded-full text-xs font-bold font-label-sm">
                    {{ cita.servicios?.nombre }}
                  </span>
                  <span class="text-outline text-sm flex items-center gap-1 font-body-md">
                    <span class="material-symbols-outlined text-base">pets</span>
                    {{ cita.caninos?.raza || 'Paciente' }}
                  </span>
                </div>
                <h4 class="text-xl font-bold text-on-surface mb-1 font-headline-md">
                  {{ cita.caninos?.nombre_canino }}
                </h4>
                <p class="font-body-md text-outline">Dueño: {{ cita.usuarios?.nombre }}</p>
              </div>

              <!-- Actions -->
              <div class="flex gap-3 w-full lg:w-auto">
                <button 
                  @click="abrirModalAtencion(cita)"
                  class="flex-1 lg:flex-none font-bold bg-primary text-white px-6 py-2.5 rounded-lg active:scale-95 duration-150 elevated-shadow hover:bg-primary-container transition-colors"
                >
                  Atender Paciente
                </button>
              </div>
            </div>
          </div>
        </div>

        <!-- Guarderia View -->
        <div v-if="currentTab === 'guarderia'">
          <div v-if="loadingReservas" class="flex flex-col items-center justify-center py-12 text-outline">
            <span class="material-symbols-outlined animate-spin text-4xl mb-4">sync</span>
            <p>Cargando reservas...</p>
          </div>

          <div v-else-if="reservas.length === 0" class="flex flex-col items-center justify-center py-12 text-outline bg-surface rounded-xl border border-dashed border-slate-200">
            <span class="material-symbols-outlined text-4xl mb-4">hotel</span>
            <p>No hay reservas de guardería activas.</p>
          </div>

          <div v-else class="space-y-4">
            <div 
              v-for="res in reservas" 
              :key="res.id_reserva"
              class="flex flex-wrap lg:flex-nowrap items-center gap-6 p-6 rounded-xl border border-slate-100 hover:border-secondary/20 transition-all bg-surface group"
            >
              <!-- Date Block -->
              <div class="flex flex-col items-center justify-center bg-white border border-slate-100 rounded-xl p-3 min-w-[100px] elevated-shadow group-hover:scale-105 transition-transform">
                <span class="text-xs font-bold text-outline uppercase tracking-widest font-label-sm">
                  Inicio
                </span>
                <span class="text-3xl font-bold text-secondary font-display-md">
                  {{ new Date(res.fecha_inicio).getDate() }}
                </span>
                <span class="text-xs font-bold text-on-surface font-label-lg mt-1">
                  {{ new Date(res.fecha_inicio).toLocaleDateString('es-CO', { month: 'short' }) }}
                </span>
              </div>

              <!-- Info Block -->
              <div class="flex-1">
                <div class="flex items-center gap-2 mb-2">
                  <span class="bg-secondary/10 text-secondary px-3 py-1 rounded-full text-xs font-bold font-label-sm">
                    {{ res.estado || 'Pendiente' }}
                  </span>
                  <span class="text-outline text-sm flex items-center gap-1 font-body-md">
                    <span class="material-symbols-outlined text-base">hotel</span>
                    {{ res.servicios?.nombre || 'Guardería' }}
                  </span>
                </div>
                <h4 class="text-xl font-bold text-on-surface mb-1 font-headline-md">
                  Estadía para {{ res.caninos?.nombre_canino }}
                </h4>
                <div class="flex items-center gap-2 text-outline font-body-md">
                  <span class="material-symbols-outlined text-sm">event</span>
                  <span>Hasta {{ res.fecha_fin }}</span>
                </div>
              </div>
              
              <div class="flex-none text-right">
                <div class="text-xs text-outline mb-1 font-label-sm">Dueño</div>
                <div class="font-bold text-on-surface">{{ res.usuarios?.nombre }}</div>
              </div>
            </div>
          </div>
        </div>

      </div>
    </div>

    <AtenderCitaModal 
      v-if="showModal" 
      :cita="selectedCita" 
      @close="showModal = false"
      @success="handleAtencionSuccess"
    />
  </div>
</template>
