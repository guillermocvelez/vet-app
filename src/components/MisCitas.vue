<script setup>
import { ref, onMounted } from 'vue'
import { supabase } from '../utils/supabase'

const citas = ref([])
const loading = ref(true)

onMounted(async () => {
  loading.value = true
  const { data: { session } } = await supabase.auth.getSession()
  
  if (session) {
    console.log('Buscando citas para usuario:', session.user.id)
    const { data, error } = await supabase
      .from('citas')
      .select(`
        *,
        caninos (nombre_canino, raza),
        servicios!inner (nombre, tipo),
        veterinarios (nombre)
      `)
      .eq('id_usuario', session.user.id)
      .in('servicios.tipo', ['Salud', 'Nutrición'])
      .order('fecha', { ascending: false })

    if (error) {
      console.error('Error al cargar citas:', error)
    } else {
      console.log('Citas cargadas:', data)
      citas.value = data || []
    }
  } else {
    console.warn('No hay sesión activa al intentar cargar citas.')
  }
  loading.value = false
})
</script>

<template>
  <div class="space-y-4">
    <div v-if="loading" class="flex justify-center py-12">
      <span class="material-symbols-outlined animate-spin text-primary text-3xl">sync</span>
    </div>

    <div v-else-if="citas.length === 0" class="text-center py-12 bg-surface rounded-xl border border-dashed border-slate-200">
      <span class="material-symbols-outlined text-outline text-4xl mb-4">calendar_month</span>
      <p class="font-body-md text-outline">No tienes citas programadas.</p>
    </div>

    <div 
      v-for="cita in citas" 
      :key="cita.id_cita"
      class="flex flex-wrap lg:flex-nowrap items-center gap-6 p-6 rounded-xl border border-slate-100 hover:border-primary/20 transition-all bg-surface group"
    >
      <!-- Date Block -->
      <div class="flex flex-col items-center justify-center bg-white border border-slate-100 rounded-xl p-3 min-w-[100px] elevated-shadow transition-transform group-hover:scale-105">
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

      <!-- Info Block -->
      <div class="flex-1">
        <div class="flex items-center gap-2 mb-2">
          <span class="bg-primary/10 text-primary px-3 py-1 rounded-full text-xs font-bold font-label-sm">
            {{ cita.servicios?.nombre || 'Servicio' }}
          </span>
          <span class="text-outline text-sm flex items-center gap-1 font-body-md">
            <span class="material-symbols-outlined text-base">person</span>
            {{ cita.veterinarios?.nombre || 'Veterinario' }}
          </span>
        </div>
        <h4 class="text-xl font-bold text-on-surface mb-1 font-headline-md">
          Consulta para {{ cita.caninos?.nombre_canino || 'mascota' }}
        </h4>
        <div class="flex items-center gap-2 text-outline font-body-md">
          <span class="material-symbols-outlined text-sm">info</span>
          <span>{{ cita.estado || 'Programada' }}</span>
        </div>
      </div>

      <!-- Action -->
      <div class="flex gap-3">
        <button class="font-bold text-outline px-4 py-2 rounded-lg border border-slate-200 hover:bg-white transition-all font-label-lg">Reprogramar</button>
      </div>
    </div>
  </div>
</template>
