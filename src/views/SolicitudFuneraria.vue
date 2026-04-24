<script setup>
import { ref, onMounted } from 'vue'
import { supabase } from '../utils/supabase'
import { useRouter } from 'vue-router'

const router = useRouter()
const session = ref(null)

const caninos = ref([])
const services = ref([])

const selectedCanino = ref(null)
const selectedService = ref(null)
const direccion = ref('')
const intencionPago = ref('Pendiente')
const notas = ref('')

const loading = ref(false)
const errorMsg = ref('')
const successMsg = ref('')

onMounted(async () => {
  const { data: { session: currentSession } } = await supabase.auth.getSession()
  session.value = currentSession
  if (!session.value) {
    router.push('/login')
    return
  }

  const [resCaninos, resServices] = await Promise.all([
    supabase.from('caninos').select('*').eq('id_usuario', session.value.user.id),
    supabase.from('servicios').select('*').eq('tipo', 'Funeraria')
  ])

  caninos.value = resCaninos.data || []
  services.value = resServices.data || []
})

const submitSolicitud = async () => {
  if (!selectedCanino.value || !selectedService.value || !direccion.value) {
    errorMsg.value = "Por favor completa los campos obligatorios."
    return
  }

  loading.value = true
  errorMsg.value = ''
  
  const { error } = await supabase.from('solicitudes_funerarias').insert([{
    id_usuario: session.value.user.id,
    id_canino: selectedCanino.value.id_canino,
    id_servicio: selectedService.value.id_servicio,
    direccion_recogida: direccion.value,
    intencion_pago: intencionPago.value,
    notas: notas.value
  }])

  loading.value = false
  if (error) {
    errorMsg.value = error.message
  } else {
    successMsg.value = "¡Solicitud recibida. Te acompañamos en este proceso.!"
    setTimeout(() => router.push('/dashboard'), 3000)
  }
}
</script>

<template>
  <div class="funeraria-layout animation-fade">
    <div class="header">
      <button @click="router.push('/dashboard')" class="btn-back">← Volver</button>
      <h1>🕊️ Acompañamiento Funerario</h1>
      <p>Estamos aquí para apoyarte en el último adiós a tu mejor amigo.</p>
    </div>

    <div v-if="errorMsg" class="error-alert">{{ errorMsg }}</div>
    <div v-if="successMsg" class="success-alert">{{ successMsg }}</div>

    <div class="form-container glass-panel">
      <div class="input-group">
        <label>¿A quién despedimos?</label>
        <select v-model="selectedCanino" class="select-input">
          <option v-for="c in caninos" :key="c.id_canino" :value="c">{{ c.nombre_canino }}</option>
        </select>
      </div>

      <div class="input-group">
        <label>Tipo de Servicio</label>
        <div class="service-options">
          <div 
            v-for="srv in services" 
            :key="srv.id_servicio"
            :class="['service-card', selectedService?.id_servicio === srv.id_servicio ? 'selected' : '']"
            @click="selectedService = srv"
          >
            <h4>{{ srv.nombre }}</h4>
            <p class="price">${{ srv.precio.toLocaleString() }}</p>
          </div>
        </div>
      </div>

      <div class="input-group">
        <label>Dirección de Recogida</label>
        <input type="text" v-model="direccion" placeholder="Ej: Calle 123 #45-67, Apto 101" />
      </div>

      <div class="input-group">
        <label>Notas o Requerimientos Especiales</label>
        <textarea v-model="notas" placeholder="Ej: Recoger después de las 6pm, traer transportadora extra..."></textarea>
      </div>

      <div class="input-group">
        <label>Intención de Pago</label>
        <select v-model="intencionPago">
          <option value="Pendiente">Pagar en la clínica</option>
          <option value="Transferencia">Transferencia</option>
          <option value="Efectivo">Efectivo</option>
        </select>
      </div>

      <button @click="submitSolicitud" class="btn-submit" :disabled="loading">
        {{ loading ? 'Enviando...' : 'Confirmar Solicitud' }}
      </button>
    </div>
  </div>
</template>

<style scoped>
.funeraria-layout {
  max-width: 700px;
  margin: 0 auto;
  text-align: left;
}
.header { margin-bottom: 2rem; }
.header h1 { color: #f3f4f6; font-size: 2.2rem; margin-bottom: 0.5rem; }
.header p { color: #9ca3af; font-style: italic; }

.form-container { padding: 2.5rem; border-radius: 20px; display: flex; flex-direction: column; gap: 1.5rem; }

.input-group { display: flex; flex-direction: column; gap: 0.5rem; }
.input-group label { font-size: 0.9rem; color: #d1d5db; font-weight: bold; }

input, select, textarea {
  padding: 0.9rem; border-radius: 10px; border: 1px solid rgba(255,255,255,0.1);
  background: rgba(0,0,0,0.4); color: white; font-family: inherit;
}
textarea { height: 100px; resize: none; }

.service-options { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 1rem; }
.service-card {
  padding: 1rem; border-radius: 12px; border: 1px solid rgba(255,255,255,0.05);
  background: rgba(255,255,255,0.02); cursor: pointer; transition: 0.2s;
}
.service-card:hover { border-color: rgba(255,255,255,0.2); }
.service-card.selected { background: rgba(255,255,255,0.1); border-color: white; }
.service-card h4 { margin: 0; font-size: 1rem; color: #e5e7eb; }
.price { margin-top: 0.5rem; color: #9ca3af; font-size: 0.9rem; }

.btn-submit {
  margin-top: 1rem; padding: 1rem; border-radius: 10px; border: none;
  background: #f3f4f6; color: #111827; font-weight: bold; cursor: pointer; transition: 0.3s;
}
.btn-submit:hover { background: white; transform: translateY(-2px); }
.btn-submit:disabled { opacity: 0.5; }

.btn-back { background: none; border: none; color: #888; cursor: pointer; margin-bottom: 1rem; }

.error-alert { padding: 1rem; background: rgba(239, 68, 68, 0.1); color: #ef4444; border-radius: 8px; margin-bottom: 1rem; }
.success-alert { padding: 1rem; background: rgba(74, 222, 128, 0.1); color: #4ade80; border-radius: 8px; margin-bottom: 1rem; }

.animation-fade { animation: fadeIn 0.5s ease-out; }
@keyframes fadeIn { from { opacity: 0; } to { opacity: 1; } }
</style>
