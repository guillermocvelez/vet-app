<script setup>
import { ref, onMounted } from 'vue'
import { supabase } from '../utils/supabase'

const reservas = ref([])
const loading = ref(true)

onMounted(async () => {
  const { data: { session } } = await supabase.auth.getSession()
  
  if (session) {
    const { data, error } = await supabase
      .from('reservas')
      .select(`
        *,
        caninos (nombre_canino, raza),
        servicios (nombre)
      `)
      .eq('id_usuario', session.user.id)
      .order('fecha_inicio', { ascending: false })

    if (!error) {
      reservas.value = data
    }
  }
  loading.value = false
})

const getStatusClass = (status) => {
  switch (status?.toLowerCase()) {
    case 'confirmada': return 'bg-secondary/10 text-secondary'
    case 'pendiente': return 'bg-amber-100 text-amber-800'
    case 'cancelada': return 'bg-error/10 text-error'
    default: return 'bg-slate-100 text-slate-600'
  }
}
</script>

<template>
  <div class="space-y-4">
    <div v-if="loading" class="flex justify-center py-12">
      <span class="material-symbols-outlined animate-spin text-primary text-3xl">sync</span>
    </div>

    <div v-else-if="reservas.length === 0" class="text-center py-12 bg-surface rounded-xl border border-dashed border-slate-200">
      <span class="material-symbols-outlined text-outline text-4xl mb-4">hotel</span>
      <p class="font-body-md text-outline">No se encontraron reservas de alojamiento.</p>
    </div>

    <div 
      v-for="res in reservas" 
      :key="res.id_reserva"
      class="flex flex-wrap lg:flex-nowrap items-center gap-6 p-6 rounded-xl border border-slate-100 hover:border-primary/20 transition-all bg-surface group"
    >
      <!-- Date Block -->
      <div class="flex flex-col items-center justify-center bg-white border border-slate-100 rounded-xl p-3 min-w-[100px] elevated-shadow transition-transform group-hover:scale-105">
        <span class="text-xs font-bold text-outline uppercase tracking-widest font-label-sm">
          {{ new Date(res.fecha_inicio).toLocaleDateString('es-CO', { month: 'short' }) }}
        </span>
        <span class="text-3xl font-bold text-primary font-display-md">
          {{ new Date(res.fecha_inicio).getDate() }}
        </span>
        <span class="text-xs font-bold text-on-surface font-label-lg">
          {{ new Date(res.fecha_inicio).toLocaleDateString('es-CO', { weekday: 'short' }) }}
        </span>
      </div>

      <!-- Info Block -->
      <div class="flex-1">
        <div class="flex items-center gap-2 mb-2">
          <span class="px-3 py-1 rounded-full text-xs font-bold font-label-sm" :class="getStatusClass(res.estado)">
            {{ res.estado || 'Pendiente' }}
          </span>
          <span class="text-outline text-sm flex items-center gap-1 font-body-md">
            <span class="material-symbols-outlined text-base">hotel</span>
            {{ res.servicios.nombre }}
          </span>
        </div>
        <h4 class="text-xl font-bold text-on-surface mb-1 font-headline-md">
          Estadía para {{ res.caninos.nombre_canino }}
        </h4>
        <div class="flex items-center gap-2 text-outline font-body-md">
          <span class="material-symbols-outlined text-sm">event</span>
          <span>Hasta {{ res.fecha_fin }}</span>
        </div>
      </div>

      <!-- Price/Action -->
      <div class="flex flex-col items-end gap-2">
        <div class="text-2xl font-black text-primary font-display-md">
          ${{ res.total?.toLocaleString() }}
        </div>
        <button class="text-primary font-bold text-sm hover:underline font-label-lg">Ver Detalles</button>
      </div>
    </div>
  </div>
</template>
