<script setup>
import { ref, onMounted } from 'vue'
import { supabase } from '../utils/supabase'

const solicitudes = ref([])
const loading = ref(true)

const steps = ['Solicitado', 'Recogido', 'En Proceso', 'Cenizas Listas', 'Entregado']

const fetchSolicitudes = async () => {
  loading.value = true
  const { data: { session } } = await supabase.auth.getSession()
  if (!session) return

  const { data, error } = await supabase
    .from('solicitudes_funerarias')
    .select(`
      id_solicitud,
      estado,
      direccion_recogida,
      created_at,
      caninos ( nombre_canino ),
      servicios ( nombre )
    `)
    .order('created_at', { ascending: false })

  if (!error) solicitudes.value = data
  loading.value = false
}

const getStepIndex = (estado) => steps.indexOf(estado)

onMounted(fetchSolicitudes)
</script>

<template>
  <div class="funeraria-list">
    <div v-if="loading">Cargando solicitudes...</div>
    <div v-else-if="solicitudes.length === 0" class="empty-state glass-panel">
      <p>No tienes solicitudes funerarias activas.</p>
    </div>

    <div v-else v-for="sol in solicitudes" :key="sol.id_solicitud" class="sol-card glass-panel">
      <div class="sol-header">
        <h3>Proceso de {{ sol.caninos?.nombre_canino }}</h3>
        <span class="date">{{ new Date(sol.created_at).toLocaleDateString() }}</span>
      </div>
      <p class="service-name">{{ sol.servicios?.nombre }}</p>

      <div class="tracker">
        <div 
          v-for="(step, index) in steps" 
          :key="step"
          :class="['step-item', index <= getStepIndex(sol.estado) ? 'active' : '']"
        >
          <div class="step-dot"></div>
          <span class="step-label">{{ step }}</span>
        </div>
      </div>

      <div class="recogida-info">
        <p><strong>Dirección:</strong> {{ sol.direccion_recogida }}</p>
      </div>
    </div>
  </div>
</template>

<style scoped>
.sol-card { padding: 2rem; border-radius: 16px; margin-bottom: 2rem; border-top: 2px solid rgba(255,255,255,0.1); }
.sol-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.5rem; }
.date { font-size: 0.8rem; color: #888; }
.service-name { color: #aaa; margin-bottom: 2rem; font-size: 0.9rem; }

.tracker { display: flex; justify-content: space-between; position: relative; margin: 2rem 0; }
.tracker::before {
  content: ''; position: absolute; top: 10px; left: 0; right: 0; height: 2px;
  background: rgba(255,255,255,0.1); z-index: 0;
}

.step-item { flex: 1; display: flex; flex-direction: column; align-items: center; gap: 0.8rem; z-index: 1; }
.step-dot { width: 22px; height: 22px; border-radius: 50%; background: #333; border: 3px solid #1a1a1a; transition: 0.3s; }
.step-label { font-size: 0.7rem; color: #666; text-align: center; }

.step-item.active .step-dot { background: #f3f4f6; box-shadow: 0 0 10px rgba(255,255,255,0.3); }
.step-item.active .step-label { color: #f3f4f6; font-weight: bold; }

.recogida-info { margin-top: 2rem; padding-top: 1rem; border-top: 1px solid rgba(255,255,255,0.05); font-size: 0.85rem; color: #888; }
.empty-state { padding: 3rem; text-align: center; }
</style>
