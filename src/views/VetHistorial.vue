<script setup>
import { ref, onMounted } from 'vue'
import { supabase } from '../utils/supabase'

const historial = ref([])
const loading = ref(true)
const session = ref(null)
const profile = ref(null)

const fetchHistorial = async (idVet) => {
  loading.value = true
  const { data, error } = await supabase
    .from('historial_clinico')
    .select(`
      id_historial,
      diagnostico,
      tratamiento,
      notas_medicas,
      fecha_registro,
      caninos ( nombre_canino, raza ),
      citas!inner (
        id_vet,
        servicios ( nombre )
      )
    `)
    .eq('citas.id_vet', idVet)
    .order('fecha_registro', { ascending: false })

  if (error) {
    console.error('Error fetching historial:', error)
  } else {
    historial.value = data || []
  }
  loading.value = false
}

onMounted(async () => {
  loading.value = true
  const { data: { session: currentSession } } = await supabase.auth.getSession()
  session.value = currentSession
  
  if (session.value) {
    const { data: vetData } = await supabase
      .from('veterinarios')
      .select('id_vet')
      .eq('id_usuario', session.value.user.id)
      .maybeSingle()
    
    if (vetData) {
      const numericId = Number(vetData.id_vet)
      profile.value = { id_vet: numericId }
      fetchHistorial(numericId)
    } else {
      loading.value = false
      console.warn('Este usuario no tiene un registro vinculado en la tabla veterinarios.')
    }
  }
})
</script>

<template>
  <div class="animate-fade">
    <div class="bento-grid">
      <!-- Header Section -->
      <div class="col-span-12 bg-white p-8 rounded-xl ambient-shadow border border-slate-100 flex items-center gap-6">
        <div class="w-16 h-16 rounded-full bg-primary/10 flex items-center justify-center text-primary">
          <span class="material-symbols-outlined text-4xl">history_edu</span>
        </div>
        <div>
          <h2 class="text-3xl font-bold text-primary font-headline-lg">Historial de Pacientes</h2>
          <p class="font-body-md text-outline mt-1">Registros clínicos de las citas que has atendido.</p>
        </div>
      </div>

      <!-- Main Content Area -->
      <div class="col-span-12 bg-white p-8 rounded-xl ambient-shadow border border-slate-100">
        
        <div class="flex justify-between items-center mb-8">
          <h3 class="text-2xl font-bold text-primary font-headline-md">Registros Médicos</h3>
          <button @click="() => fetchHistorial(profile?.id_vet)" class="text-primary font-bold flex items-center gap-2 hover:bg-surface-container-low px-4 py-2 rounded-lg transition-colors">
            <span class="material-symbols-outlined text-sm">refresh</span>
            <span>Actualizar</span>
          </button>
        </div>

        <div v-if="loading" class="flex flex-col items-center justify-center py-16 text-outline">
          <span class="material-symbols-outlined animate-spin text-4xl mb-4">sync</span>
          <p class="font-body-md">Cargando el historial de pacientes...</p>
        </div>

        <div v-else-if="profile && !profile.id_vet" class="flex flex-col items-center justify-center py-12 text-error bg-error/5 rounded-xl border border-dashed border-error/20">
          <span class="material-symbols-outlined text-4xl mb-4">person_search</span>
          <p class="font-bold">Error de vinculación profesional</p>
          <p class="text-sm px-8 text-center mt-2 opacity-80">No tienes un ID de veterinario asociado.</p>
        </div>

        <div v-else-if="historial.length === 0" class="flex flex-col items-center justify-center py-16 text-outline bg-surface rounded-xl border border-dashed border-slate-200">
          <span class="material-symbols-outlined text-5xl mb-4 opacity-50">folder_open</span>
          <p class="font-body-md text-lg">No hay registros médicos asociados a tus atenciones.</p>
        </div>

        <div v-else class="space-y-6">
          <div 
            v-for="item in historial" 
            :key="item.id_historial"
            class="flex flex-col md:flex-row gap-6 p-6 rounded-2xl border border-surface-variant hover:border-primary/30 transition-all bg-surface-bright group elevated-shadow"
          >
            <!-- Date/Patient Block -->
            <div class="flex flex-col md:w-1/4 md:border-r border-surface-variant pr-6">
              <div class="flex items-center gap-2 mb-4">
                <span class="material-symbols-outlined text-primary text-xl">event</span>
                <span class="text-sm font-bold text-outline font-label-lg uppercase tracking-wider">
                  {{ new Date(item.fecha_registro).toLocaleDateString('es-CO', { day: '2-digit', month: 'short', year: 'numeric' }) }}
                </span>
              </div>
              
              <div class="flex items-center gap-3">
                <div class="w-12 h-12 rounded-full bg-secondary/10 flex items-center justify-center text-secondary">
                  <span class="material-symbols-outlined">pets</span>
                </div>
                <div>
                  <h4 class="text-xl font-bold text-primary font-headline-md leading-tight">
                    {{ item.caninos?.nombre_canino }}
                  </h4>
                  <p class="font-body-md text-sm text-outline">{{ item.caninos?.raza || 'Mestizo' }}</p>
                </div>
              </div>

              <div class="mt-4">
                <span class="inline-block bg-primary/10 text-primary px-3 py-1 rounded-full text-xs font-bold font-label-sm uppercase tracking-wider">
                  {{ item.citas?.servicios?.nombre || 'Consulta' }}
                </span>
              </div>
            </div>

            <!-- Medical Info Block -->
            <div class="flex-1 space-y-4 pt-2 md:pt-0">
              <!-- Diagnóstico -->
              <div>
                <h5 class="text-xs font-bold text-outline uppercase tracking-wider font-label-sm mb-1 flex items-center gap-1">
                  <span class="material-symbols-outlined text-[14px]">description</span> Diagnóstico
                </h5>
                <p class="font-body-md text-on-surface bg-white p-3 rounded-xl border border-slate-100">
                  {{ item.diagnostico }}
                </p>
              </div>

              <!-- Tratamiento -->
              <div v-if="item.tratamiento">
                <h5 class="text-xs font-bold text-outline uppercase tracking-wider font-label-sm mb-1 flex items-center gap-1">
                  <span class="material-symbols-outlined text-[14px]">medication</span> Tratamiento
                </h5>
                <p class="font-body-md text-on-surface bg-white p-3 rounded-xl border border-slate-100">
                  {{ item.tratamiento }}
                </p>
              </div>

              <!-- Notas -->
              <div v-if="item.notas_medicas">
                <h5 class="text-xs font-bold text-outline uppercase tracking-wider font-label-sm mb-1 flex items-center gap-1">
                  <span class="material-symbols-outlined text-[14px]">event_note</span> Notas Adicionales
                </h5>
                <p class="font-body-md text-on-surface bg-white p-3 rounded-xl border border-slate-100 italic opacity-90">
                  {{ item.notas_medicas }}
                </p>
              </div>
            </div>
            
          </div>
        </div>

      </div>
    </div>
  </div>
</template>

<style scoped>
.animate-fade {
  animation: fadeIn 0.4s ease-out;
}

@keyframes fadeIn {
  from { opacity: 0; transform: translateY(15px); }
  to { opacity: 1; transform: translateY(0); }
}
</style>
