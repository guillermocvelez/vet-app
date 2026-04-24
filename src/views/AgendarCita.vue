<script setup>
import { ref, onMounted, computed } from 'vue'
import { supabase } from '../utils/supabase'
import { useRouter } from 'vue-router'

const router = useRouter()
const session = ref(null)
const step = ref(1)

const servicios = ref([])
const veterinarios = ref([])
const caninos = ref([])

const selectedServicio = ref(null)
const selectedVet = ref(null)
const selectedDate = ref(new Date().toISOString().split('T')[0])
const selectedTime = ref('')
const selectedCanino = ref(null)

const loading = ref(false)
const errorMsg = ref('')
const successMsg = ref('')

const availableTimes = ['09:00', '10:00', '11:00', '12:00', '14:00', '15:00', '16:00', '17:00']

const serviceIcons = {
  'Salud': 'vaccines',
  'Estética': 'spa',
  'Nutrición': 'nutrition',
  'Alojamiento': 'hotel',
  'Guardería': 'hotel',
  'Funeraria': 'auto_awesome',
}

const serviceColors = {
  'Salud': { bg: 'bg-blue-50', text: 'text-blue-600', border: 'border-blue-200', badge: 'bg-blue-100 text-blue-700', icon: 'text-blue-500' },
  'Estética': { bg: 'bg-purple-50', text: 'text-purple-600', border: 'border-purple-200', badge: 'bg-purple-100 text-purple-700', icon: 'text-purple-500' },
  'Nutrición': { bg: 'bg-emerald-50', text: 'text-emerald-600', border: 'border-emerald-200', badge: 'bg-emerald-100 text-emerald-700', icon: 'text-emerald-500' },
}

const groupedServicios = computed(() => {
  const groups = {}
  servicios.value.forEach(srv => {
    if (!groups[srv.tipo]) groups[srv.tipo] = []
    groups[srv.tipo].push(srv)
  })
  return groups
})

const loadingData = ref(true)

const filteredVeterinarios = computed(() => {
  if (!selectedServicio.value) return []
  const tipo = (selectedServicio.value.tipo || '').toLowerCase()
  
  return veterinarios.value.map(vet => {
    const specialty = (vet.especialidad || '').toLowerCase()
    let recommended = false
    
    if (tipo.includes('salud') || tipo.includes('médica')) {
      recommended = specialty.includes('salud') || specialty.includes('médica') || specialty.includes('preventiva') || specialty.includes('general')
    } else if (tipo.includes('estética') || tipo.includes('belleza')) {
      recommended = specialty.includes('estética') || specialty.includes('bienestar') || specialty.includes('peluquería') || specialty.includes('belleza')
    } else if (tipo.includes('nutrición')) {
      recommended = specialty.includes('nutrición') || specialty.includes('alimentación') || specialty.includes('dieta')
    }
    
    return { ...vet, recommended }
  }).sort((a, b) => b.recommended - a.recommended) // Poner los recomendados primero
})

const formattedDate = computed(() => {
  if (!selectedDate.value) return ''
  const d = new Date(selectedDate.value + 'T12:00:00')
  return d.toLocaleDateString('es-CO', { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' })
})

onMounted(async () => {
  loadingData.value = true
  const { data: { session: s } } = await supabase.auth.getSession()
  session.value = s
  if (!session.value) { router.push('/login'); return }

  try {
    const [resS, resV, resC] = await Promise.all([
      supabase.from('servicios').select('*'),
      supabase.from('veterinarios').select('*'),
      supabase.from('caninos').select('*').eq('id_usuario', session.value.user.id),
    ])
    
    if (resS.error) console.error('Error fetching servicios:', resS.error)
    if (resV.error) console.error('Error fetching veterinarios:', resV.error)
    if (resC.error) console.error('Error fetching caninos:', resC.error)

    servicios.value = resS.data || []
    veterinarios.value = resV.data || []
    caninos.value = resC.data || []
    
    console.log('Veterinarios cargados:', veterinarios.value)
  } catch (e) {
    console.error('Fetch error:', e)
  } finally {
    loadingData.value = false
  }
})

const selectService = (srv) => { 
  if (srv.tipo === 'Alojamiento' || srv.tipo === 'Guardería') {
    router.push('/reservar-alojamiento');
    return;
  }
  if (srv.tipo === 'Funeraria') {
    router.push('/servicio-funerario');
    return;
  }
  selectedServicio.value = srv
  step.value = 2 
}

const selectVet = (vet) => {
  selectedVet.value = vet
  step.value = 3
}

const selectTimeSlot = (time) => {
  if (!selectedDate.value) { 
    errorMsg.value = 'Por favor selecciona una fecha primero'
    return 
  }
  selectedTime.value = time
  errorMsg.value = ''
  step.value = 4
}

const confirmAppointment = async (canino) => {
  loading.value = true; errorMsg.value = ''
  const datetimeStr = new Date(`${selectedDate.value}T${selectedTime.value}:00`).toISOString()
  const { error } = await supabase.from('citas').insert([{
    fecha: datetimeStr,
    id_canino: canino.id_canino,
    id_servicio: selectedServicio.value.id_servicio,
    id_vet: selectedVet.value.id_vet,
    id_usuario: session.value.user.id
  }])
  loading.value = false
  if (error) {
    errorMsg.value = error.message.includes('solapamiento') || error.message.includes('asignada')
      ? 'Ese horario ya está ocupado. Por favor, selecciona otro.'
      : error.message
  } else {
    successMsg.value = '¡Cita agendada exitosamente!'
    setTimeout(() => router.push('/dashboard'), 2200)
  }
}

const steps = [
  { n: 1, label: 'Servicio', icon: 'medical_services' },
  { n: 2, label: 'Veterinario', icon: 'stethoscope' },
  { n: 3, label: 'Horario', icon: 'calendar_today' },
  { n: 4, label: 'Mascota', icon: 'pets' },
]
</script>

<template>
  <div class="animate-fade booking-wrapper">

    <!-- Page Header -->
    <div class="flex items-center gap-4 mb-8">
      <button @click="router.push('/dashboard')" class="back-btn">
        <span class="material-symbols-outlined">arrow_back</span>
      </button>
      <div>
        <h1 class="text-3xl font-bold text-primary font-headline-lg">Agendar Cita</h1>
        <p class="text-sm text-outline font-body-md mt-0.5">Reserva el servicio ideal para tu mascota</p>
      </div>
    </div>

    <!-- Stepper -->
    <div class="stepper-bar">
      <template v-for="(s, i) in steps" :key="s.n">
        <div class="stepper-item" :class="{ active: step >= s.n, done: step > s.n }">
          <div class="stepper-circle">
            <span v-if="step > s.n" class="material-symbols-outlined text-sm">check</span>
            <span v-else class="material-symbols-outlined text-sm">{{ s.icon }}</span>
          </div>
          <span class="stepper-label">{{ s.label }}</span>
        </div>
        <div v-if="i < steps.length - 1" class="stepper-line" :class="{ active: step > s.n }"></div>
      </template>
    </div>

    <!-- Loading Overlay -->
    <div v-if="loadingData" class="loading-overlay">
      <div class="loading-spinner"></div>
      <p>Cargando información...</p>
    </div>

    <!-- Alerts -->
    <transition name="slide-down">
      <div v-if="errorMsg" class="alert-bar error">
        <span class="material-symbols-outlined">error</span>
        {{ errorMsg }}
      </div>
    </transition>
    <transition name="slide-down">
      <div v-if="successMsg" class="alert-bar success">
        <span class="material-symbols-outlined">check_circle</span>
        {{ successMsg }}
      </div>
    </transition>

    <!-- ─── STEP 1: Selección de Servicio ─── -->
    <transition name="fade-step" mode="out-in">
      <div v-if="step === 1" key="step1">
        <div v-for="(servs, tipo) in groupedServicios" :key="tipo" class="mb-10">
          <div class="category-header">
            <span class="material-symbols-outlined category-icon" :class="serviceColors[tipo]?.icon || 'text-primary'">
              {{ serviceIcons[tipo] || 'star' }}
            </span>
            <h2 class="category-title">{{ tipo }}</h2>
          </div>
          <div class="services-grid">
            <button
              v-for="srv in servs"
              :key="srv.id_servicio"
              class="service-card"
              :class="[serviceColors[tipo]?.border || 'border-slate-200', serviceColors[tipo]?.bg || 'bg-slate-50']"
              @click="selectService(srv)"
            >
              <div class="service-card-top">
                <span class="service-badge" :class="serviceColors[tipo]?.badge || 'bg-slate-100 text-slate-600'">
                  {{ srv.tipo }}
                </span>
                <span v-if="srv.es_grupal" class="service-badge bg-amber-100 text-amber-700">Grupal</span>
              </div>
              <div class="service-icon-wrap" :class="serviceColors[tipo]?.bg || 'bg-slate-100'">
                <span class="material-symbols-outlined text-3xl" :class="serviceColors[tipo]?.icon || 'text-primary'"
                  style="font-variation-settings: 'FILL' 1;">
                  {{ serviceIcons[tipo] || 'star' }}
                </span>
              </div>
              <h3 class="service-name">{{ srv.nombre }}</h3>
              <p class="service-price" :class="serviceColors[tipo]?.text || 'text-primary'">
                ${{ srv.precio.toLocaleString() }}
              </p>
              <div class="service-cta" :class="serviceColors[tipo]?.text || 'text-primary'">
                Elegir
                <span class="material-symbols-outlined text-sm">arrow_forward</span>
              </div>
            </button>
          </div>
        </div>
      </div>
    </transition>

    <!-- ─── STEP 2: Selección de Veterinario ─── -->
    <transition name="fade-step" mode="out-in">
      <div v-if="step === 2" key="step2" class="step-layout">
        <div class="step-sidebar">
          <div class="context-card">
            <div class="context-label">Servicio</div>
            <div class="context-value">{{ selectedServicio?.nombre }}</div>
            <div class="context-price text-primary font-bold">${{ selectedServicio?.precio?.toLocaleString() }}</div>
          </div>
          <button @click="step = 1" class="change-btn">
            <span class="material-symbols-outlined text-sm">edit</span>
            Cambiar servicio
          </button>
        </div>

        <div class="step-main">
          <h3 class="section-title mb-4">Elige un especialista</h3>
          <p class="text-outline font-body-md mb-6">Puedes elegir cualquier especialista de nuestra lista</p>
          
          <div class="vets-grid-selection">
            <button 
              v-for="vet in filteredVeterinarios" 
              :key="vet.id_vet" 
              class="vet-select-card"
              :class="{ 'recommended-border': vet.recommended }"
              @click="selectVet(vet)"
            >
              <div v-if="vet.recommended" class="recommended-badge">
                <span class="material-symbols-outlined text-[10px]">star</span>
                Recomendado
              </div>
              <div class="vet-avatar-large">
                <span class="material-symbols-outlined text-3xl" style="font-variation-settings: 'FILL' 1;">person</span>
              </div>
              <div class="text-center">
                <p class="vet-name">{{ vet.nombre }}</p>
                <p class="vet-specialty">{{ vet.especialidad }}</p>
              </div>
              <div class="vet-cta">
                Seleccionar
                <span class="material-symbols-outlined text-sm">chevron_right</span>
              </div>
            </button>
          </div>
        </div>
      </div>
    </transition>

    <!-- ─── STEP 3: Selección de Horario ─── -->
    <transition name="fade-step" mode="out-in">
      <div v-if="step === 3" key="step3" class="step-layout">
        <div class="step-sidebar">
          <div class="context-card">
            <div class="context-label">Veterinario</div>
            <div class="context-value">{{ selectedVet?.nombre }}</div>
            <p class="text-xs text-outline mt-1">{{ selectedVet?.especialidad }}</p>
          </div>
          <div class="date-card">
            <label class="field-label">
              <span class="material-symbols-outlined text-base">calendar_month</span>
              Fecha de la cita
            </label>
            <input
              type="date"
              v-model="selectedDate"
              :min="new Date().toISOString().split('T')[0]"
              class="date-input"
            />
            <p v-if="selectedDate" class="date-readable">{{ formattedDate }}</p>
          </div>
          <button @click="step = 2" class="change-btn">
            <span class="material-symbols-outlined text-sm">person</span>
            Cambiar veterinario
          </button>
        </div>

        <div class="step-main">
          <h3 class="section-title mb-4">Horarios disponibles</h3>
          <p class="text-outline font-body-md mb-6">Selecciona la hora que más te convenga para el {{ formattedDate }}</p>
          
          <div class="time-selection-grid">
            <button
              v-for="t in availableTimes"
              :key="t"
              class="time-pill-large"
              :class="{ 'selected': selectedTime === t }"
              @click="selectTimeSlot(t)"
            >
              <span class="material-symbols-outlined text-base">schedule</span>
              {{ t }}
            </button>
          </div>
        </div>
      </div>
    </transition>

    <!-- ─── STEP 4: Mascota + Confirmación ─── -->
    <transition name="fade-step" mode="out-in">
      <div v-if="step === 4" key="step4" class="step-layout">
        <!-- Left: Summary -->
        <div class="step-sidebar">
          <div class="summary-card">
            <h3 class="section-title mb-4">Resumen de tu cita</h3>
            <div class="summary-list">
              <div class="summary-row">
                <span class="material-symbols-outlined text-primary">medical_services</span>
                <div>
                  <p class="summary-row-label">Servicio</p>
                  <p class="summary-row-value">{{ selectedServicio?.nombre }}</p>
                </div>
              </div>
              <div class="summary-row">
                <span class="material-symbols-outlined text-primary">stethoscope</span>
                <div>
                  <p class="summary-row-label">Especialista</p>
                  <p class="summary-row-value">{{ selectedVet?.nombre }}</p>
                </div>
              </div>
              <div class="summary-row">
                <span class="material-symbols-outlined text-primary">schedule</span>
                <div>
                  <p class="summary-row-label">Fecha y hora</p>
                  <p class="summary-row-value">{{ formattedDate }} · {{ selectedTime }}</p>
                </div>
              </div>
              <div class="summary-row">
                <span class="material-symbols-outlined text-primary">payments</span>
                <div>
                  <p class="summary-row-label">Costo</p>
                  <p class="summary-row-value font-bold text-primary">${{ selectedServicio?.precio?.toLocaleString() }}</p>
                </div>
              </div>
            </div>
          </div>
          <button @click="step = 3" class="change-btn">
            <span class="material-symbols-outlined text-sm">edit</span>
            Editar horario
          </button>
        </div>

        <!-- Right: Pet selection -->
        <div class="step-main">
          <h3 class="section-title">¿Para qué mascota es la cita?</h3>
          <p class="text-outline font-body-md mb-6">Selecciona a tu compañero para confirmar la reserva</p>

          <div v-if="caninos.length === 0" class="empty-state">
            <span class="material-symbols-outlined text-4xl text-slate-300">pets</span>
            <p>No tienes mascotas registradas.</p>
            <button @click="router.push('/dashboard')" class="change-btn mt-2">Agregar mascota</button>
          </div>

          <div v-else class="caninos-grid">
            <button
              v-for="c in caninos"
              :key="c.id_canino"
              class="canino-card"
              :class="{ 'opacity-50 pointer-events-none': loading, 'selected': selectedCanino?.id_canino === c.id_canino }"
              @click="selectedCanino = c; confirmAppointment(c)"
            >
              <div class="canino-paw">🐾</div>
              <div class="canino-details">
                <p class="canino-name">{{ c.nombre_canino }}</p>
                <p class="canino-breed">{{ c.raza || 'Mestizo' }}</p>
              </div>
              <div v-if="loading && selectedCanino?.id_canino === c.id_canino" class="loading-spinner-sm"></div>
              <span v-else class="material-symbols-outlined text-slate-300 group-hover:text-primary">chevron_right</span>
            </button>
          </div>
        </div>
      </div>
    </transition>

  </div>
</template>

<style scoped>
/* ── Layout ── */
.booking-wrapper { max-width: 1000px; margin: 0 auto; }

/* ── Back button ── */
.back-btn {
  width: 40px; height: 40px;
  border-radius: 50%;
  border: 1px solid #e2e8f0;
  background: white;
  display: flex; align-items: center; justify-content: center;
  cursor: pointer;
  transition: all 0.2s;
  flex-shrink: 0;
}
.back-btn:hover { background: #f1f5f9; border-color: #cbd5e1; }

/* ── Stepper ── */
.stepper-bar {
  display: flex;
  align-items: center;
  background: white;
  border: 1px solid #e2e8f0;
  border-radius: 16px;
  padding: 20px 32px;
  margin-bottom: 2rem;
  box-shadow: 0px 4px 20px rgba(0,0,0,0.04);
}
.stepper-item {
  display: flex; align-items: center; gap: 10px;
  flex-direction: row;
}
.stepper-circle {
  width: 36px; height: 36px; border-radius: 50%;
  background: #f1f5f9; color: #94a3b8;
  display: flex; align-items: center; justify-content: center;
  transition: all 0.3s;
  flex-shrink: 0;
}
.stepper-item.active .stepper-circle {
  background: var(--color-primary, #2563eb);
  color: white;
  box-shadow: 0 0 0 4px rgba(37,99,235,0.15);
}
.stepper-item.done .stepper-circle {
  background: #22c55e; color: white;
}
.stepper-label {
  font-size: 0.875rem; font-weight: 600;
  color: #94a3b8;
  white-space: nowrap;
}
.stepper-item.active .stepper-label,
.stepper-item.done .stepper-label { color: #1e293b; }
.stepper-line {
  flex: 1; height: 2px;
  background: #e2e8f0;
  margin: 0 16px;
  transition: background 0.3s;
  min-width: 40px;
}
.stepper-line.active { background: #22c55e; }

/* ── Alerts ── */
.alert-bar {
  display: flex; align-items: center; gap: 10px;
  padding: 14px 20px; border-radius: 12px;
  margin-bottom: 1.5rem; font-weight: 500;
}
.alert-bar.error { background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; }
.alert-bar.success { background: #f0fdf4; color: #16a34a; border: 1px solid #bbf7d0; }

/* ── Step transitions ── */
.fade-step-enter-active, .fade-step-leave-active { transition: opacity 0.2s, transform 0.2s; }
.fade-step-enter-from { opacity: 0; transform: translateX(16px); }
.fade-step-leave-to { opacity: 0; transform: translateX(-16px); }
.slide-down-enter-active, .slide-down-leave-active { transition: all 0.25s; }
.slide-down-enter-from, .slide-down-leave-to { opacity: 0; transform: translateY(-8px); }

/* ── Step 1: Services ── */
.category-header {
  display: flex; align-items: center; gap: 8px;
  margin-bottom: 1rem;
}
.category-icon { font-size: 1.25rem; }
.category-title {
  font-size: 1rem; font-weight: 700; color: #475569;
  text-transform: uppercase; letter-spacing: 0.08em;
}
.services-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
  gap: 1rem;
}
.service-card {
  border-radius: 16px; border-width: 1px; border-style: solid;
  padding: 20px; cursor: pointer; text-align: left;
  transition: all 0.25s; background: white;
}
.service-card:hover { transform: translateY(-3px); box-shadow: 0 8px 30px rgba(0,0,0,0.08); }
.service-card-top { display: flex; gap: 6px; margin-bottom: 16px; flex-wrap: wrap; }
.service-badge {
  font-size: 0.7rem; font-weight: 700; padding: 3px 9px;
  border-radius: 999px; text-transform: uppercase; letter-spacing: 0.05em;
}
.service-icon-wrap {
  width: 52px; height: 52px; border-radius: 14px;
  display: flex; align-items: center; justify-content: center;
  margin-bottom: 14px;
}
.service-name { font-size: 1rem; font-weight: 700; color: #1e293b; margin-bottom: 6px; }
.service-price { font-size: 1.25rem; font-weight: 800; margin-bottom: 14px; }
.service-cta {
  display: flex; align-items: center; gap: 4px;
  font-size: 0.8rem; font-weight: 700;
}

/* ── Step 2 & 3 Layout ── */
.step-layout { display: grid; grid-template-columns: 280px 1fr; gap: 1.5rem; align-items: start; }
.step-sidebar { display: flex; flex-direction: column; gap: 1rem; }

/* Context card */
.context-card {
  background: white; border: 1px solid #e2e8f0;
  border-radius: 16px; padding: 20px;
  box-shadow: 0 4px 20px rgba(0,0,0,0.04);
}
.context-label { font-size: 0.75rem; font-weight: 600; color: #94a3b8; text-transform: uppercase; margin-bottom: 4px; }
.context-value { font-size: 1rem; font-weight: 700; color: #1e293b; margin-bottom: 4px; }
.context-price { font-size: 1.1rem; }

/* Date card */
.date-card {
  background: white; border: 1px solid #e2e8f0;
  border-radius: 16px; padding: 20px;
  box-shadow: 0 4px 20px rgba(0,0,0,0.04);
}
.field-label {
  display: flex; align-items: center; gap: 6px;
  font-size: 0.8rem; font-weight: 700; color: #475569;
  margin-bottom: 10px; text-transform: uppercase; letter-spacing: 0.05em;
}
.date-input {
  width: 100%; padding: 10px 14px; border-radius: 10px;
  border: 1px solid #e2e8f0; font-size: 0.95rem;
  font-family: inherit; color: #1e293b;
  outline: none; transition: border-color 0.2s;
}
.date-input:focus { border-color: var(--color-primary, #2563eb); }
.date-readable { font-size: 0.78rem; color: #64748b; margin-top: 8px; font-style: italic; }

/* Change btn */
.change-btn {
  display: flex; align-items: center; gap: 6px;
  font-size: 0.8rem; font-weight: 600; color: #64748b;
  padding: 10px 16px; border-radius: 10px;
  border: 1px dashed #cbd5e1; background: transparent;
  cursor: pointer; transition: all 0.2s;
  justify-content: center;
}
.change-btn:hover { background: #f8fafc; color: #1e293b; }

/* ── Common Step Layout ── */
.step-main { min-width: 0; }
.section-title { font-size: 1.15rem; font-weight: 700; color: #1e293b; }
.empty-state {
  display: flex; flex-direction: column; align-items: center;
  justify-content: center; gap: 8px; padding: 48px 24px;
  background: #f8fafc; border-radius: 16px; color: #94a3b8;
  text-align: center;
}

/* ── Step 2: Vet Selection ── */
.vets-grid-selection {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: 1.25rem;
}
.vet-select-card {
  background: white; border: 1px solid #e2e8f0;
  border-radius: 20px; padding: 24px;
  display: flex; flex-direction: column; align-items: center;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  cursor: pointer; position: relative; overflow: hidden;
}
.recommended-border {
  border-color: #fcd34d !important;
}
.recommended-badge {
  position: absolute; top: 0; right: 0;
  background: #fef3c7; color: #b45309;
  font-size: 0.65rem; font-weight: 800;
  padding: 4px 12px; border-bottom-left-radius: 12px;
  display: flex; align-items: center; gap: 4px;
  text-transform: uppercase; letter-spacing: 0.05em;
  border-left: 1px solid #fcd34d;
  border-bottom: 1px solid #fcd34d;
}
.vet-select-card:hover {
  border-color: var(--color-primary, #2563eb);
  transform: translateY(-5px);
  box-shadow: 0 12px 30px rgba(37,99,235,0.1);
}
.vet-avatar-large {
  width: 64px; height: 64px; border-radius: 50%;
  background: #eff6ff; color: #2563eb;
  display: flex; align-items: center; justify-content: center;
  margin-bottom: 16px;
}
.vet-cta {
  margin-top: 20px; font-size: 0.8rem; font-weight: 700;
  color: var(--color-primary, #2563eb);
  display: flex; align-items: center; gap: 4px;
  opacity: 0.7; transition: opacity 0.2s;
}
.vet-select-card:hover .vet-cta { opacity: 1; }

/* ── Step 3: Time Selection ── */
.time-selection-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(140px, 1fr));
  gap: 12px;
}
.time-pill-large {
  display: flex; align-items: center; justify-content: center; gap: 8px;
  padding: 16px; border-radius: 12px;
  border: 1px solid #e2e8f0; background: white;
  font-weight: 600; color: #475569;
  cursor: pointer; transition: all 0.2s;
}
.time-pill-large:hover { border-color: var(--color-primary, #2563eb); background: #f8fafc; }
.time-pill-large.selected {
  background: var(--color-primary, #2563eb);
  color: white; border-color: transparent;
  box-shadow: 0 8px 20px rgba(37,99,235,0.25);
}

.loading-overlay {
  display: flex; flex-direction: column; align-items: center; justify-content: center;
  gap: 1rem; padding: 3rem; background: rgba(255,255,255,0.8);
  border-radius: 16px; margin-bottom: 2rem;
  color: #64748b; font-weight: 600;
}
.loading-spinner {
  width: 40px; height: 40px;
  border: 4px solid #f1f5f9;
  border-top-color: var(--color-primary, #2563eb);
  border-radius: 50%;
  animation: spin 1s linear infinite;
}

.loading-spinner-sm {
  width: 16px; height: 16px;
  border: 2px solid #e2e8f0;
  border-top-color: var(--color-primary, #2563eb);
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}

@keyframes spin { to { transform: rotate(360deg); } }

/* ── Step 4: Summary + Caninos ── */
.summary-card {
  background: white; border: 1px solid #e2e8f0;
  border-radius: 16px; padding: 24px;
  box-shadow: 0 4px 20px rgba(0,0,0,0.04);
}
.summary-list { display: flex; flex-direction: column; gap: 16px; }
.summary-row { display: flex; align-items: flex-start; gap: 12px; }
.summary-row-label { font-size: 0.75rem; color: #94a3b8; font-weight: 600; text-transform: uppercase; margin: 0 0 2px; }
.summary-row-value { font-size: 0.9rem; color: #1e293b; font-weight: 600; margin: 0; }

.caninos-grid { display: flex; flex-direction: column; gap: 10px; }
.canino-card {
  display: flex; align-items: center; gap: 16px;
  padding: 18px 20px; border-radius: 14px;
  border: 1px solid #e2e8f0; background: white;
  cursor: pointer; transition: all 0.2s; text-align: left;
  width: 100%;
}
.canino-card:hover, .canino-card.selected {
  border-color: var(--color-primary, #2563eb);
  background: #eff6ff;
  transform: translateX(4px);
}
.canino-paw { font-size: 1.5rem; flex-shrink: 0; }
.canino-details { flex: 1; }
.canino-name { font-size: 1rem; font-weight: 700; color: #1e293b; margin: 0; }
.canino-breed { font-size: 0.82rem; color: #64748b; margin: 2px 0 0; }

/* ── Responsive ── */
@media (max-width: 680px) {
  .step-layout { grid-template-columns: 1fr; }
  .stepper-label { display: none; }
  .stepper-bar { padding: 16px 20px; }
  .vets-grid-selection { grid-template-columns: 1fr; }
}
</style>
