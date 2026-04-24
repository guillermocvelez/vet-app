<script setup>
import { ref, onMounted } from 'vue'
import { supabase } from '../utils/supabase'

const historial = ref([])
const loading = ref(true)

const fetchHistorial = async () => {
  loading.value = true
  const { data: { session } } = await supabase.auth.getSession()
  
  if (!session) return

  const { data, error } = await supabase
    .from('historial_clinico')
    .select(`
      id_historial,
      diagnostico,
      tratamiento,
      notas_medicas,
      fecha_registro,
      caninos ( nombre_canino, raza ),
      citas (
        servicios ( nombre )
      )
    `)
    .order('fecha_registro', { ascending: false })

  if (!error && data) {
    historial.value = data
  }
  loading.value = false
}

onMounted(() => {
  fetchHistorial()
})
</script>

<template>
  <div class="historial-container">
    <div v-if="loading" class="loading">Cargando historial médico...</div>
    
    <div v-else-if="historial.length === 0" class="empty-state glass-panel">
      <div class="empty-icon">📋</div>
      <p>Aún no hay registros en el historial médico de tus mascotas.</p>
    </div>

    <div v-else class="historial-list">
      <div v-for="item in historial" :key="item.id_historial" class="historial-card glass-panel">
        <div class="card-header">
          <div class="pet-info">
            <span class="pet-name">{{ item.caninos?.nombre_canino }}</span>
            <span class="pet-breed">{{ item.caninos?.raza || 'Mestizo' }}</span>
          </div>
          <div class="date-info">
            {{ new Date(item.fecha_registro).toLocaleDateString('es-CO', { day: '2-digit', month: 'long', year: 'numeric' }) }}
          </div>
        </div>

        <div class="card-body">
          <div class="service-tag">{{ item.citas?.servicios?.nombre }}</div>
          
          <div class="detail-section">
            <label>Diagnóstico:</label>
            <p>{{ item.diagnostico }}</p>
          </div>

          <div class="detail-section" v-if="item.tratamiento">
            <label>Tratamiento:</label>
            <p>{{ item.tratamiento }}</p>
          </div>

          <div class="detail-section" v-if="item.notas_medicas">
            <label>Notas Adicionales:</label>
            <p class="notes">{{ item.notas_medicas }}</p>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.historial-container {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
  animation: fadeIn 0.5s ease-out;
}

.historial-list {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
}

.historial-card {
  border-radius: 16px;
  overflow: hidden;
  text-align: left;
  border-left: 4px solid #3b82f6;
  transition: transform 0.2s;
}

.historial-card:hover {
  transform: translateX(5px);
}

.card-header {
  padding: 1rem 1.5rem;
  background: rgba(255, 255, 255, 0.03);
  display: flex;
  justify-content: space-between;
  align-items: center;
  border-bottom: 1px solid rgba(255, 255, 255, 0.05);
}

.pet-name {
  font-weight: bold;
  font-size: 1.1rem;
  color: #4ade80;
  margin-right: 0.5rem;
}

.pet-breed {
  font-size: 0.85rem;
  color: #888;
}

.date-info {
  font-size: 0.85rem;
  color: #aaa;
}

.card-body {
  padding: 1.5rem;
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.service-tag {
  display: inline-block;
  background: rgba(59, 130, 246, 0.1);
  color: #60a5fa;
  padding: 0.3rem 0.8rem;
  border-radius: 20px;
  font-size: 0.8rem;
  font-weight: bold;
  width: fit-content;
}

.detail-section label {
  display: block;
  font-size: 0.75rem;
  text-transform: uppercase;
  color: #666;
  font-weight: bold;
  margin-bottom: 0.3rem;
}

.detail-section p {
  margin: 0;
  color: #eee;
  line-height: 1.5;
}

.notes {
  font-style: italic;
  color: #bbb !important;
}

.empty-state {
  padding: 4rem 2rem;
  text-align: center;
  border-radius: 20px;
}

.empty-icon {
  font-size: 4rem;
  margin-bottom: 1rem;
}

.loading {
  padding: 2rem;
  color: #888;
}

@keyframes fadeIn {
  from { opacity: 0; }
  to { opacity: 1; }
}
</style>
