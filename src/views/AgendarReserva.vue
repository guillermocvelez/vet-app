<script setup>
import { ref, onMounted, watch } from 'vue'
import { supabase } from '../utils/supabase'
import { useRouter } from 'vue-router'

const router = useRouter()
const session = ref(null)

const step = ref(1)
const services = ref([])
const caninos = ref([])

const selectedService = ref(null)
const fechaInicio = ref(new Date().toISOString().split('T')[0])
const fechaFin = ref(new Date().toISOString().split('T')[0])
const selectedCanino = ref(null)
const intencionPago = ref('Pendiente')

const availability = ref(null)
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

  const [resServices, resCaninos] = await Promise.all([
    supabase.from('servicios').select('*').eq('tipo', 'Guardería'),
    supabase.from('caninos').select('*').eq('id_usuario', session.value.user.id)
  ])

  services.value = resServices.data || []
  caninos.value = resCaninos.data || []
})

const checkAvailability = async () => {
  if (!selectedService.value || !fechaInicio.value || !fechaFin.value) return

  loading.value = true
  const { data, error } = await supabase.rpc('check_disponibilidad', {
    p_servicio_id: selectedService.value.id_servicio,
    p_inicio: fechaInicio.value,
    p_fin: fechaFin.value
  })

  if (!error) {
    availability.value = data
  }
  loading.value = false
}

watch([selectedService, fechaInicio, fechaFin], () => {
  if (step.value === 2) checkAvailability()
})

const selectService = (srv) => {
  selectedService.value = srv
  step.value = 2
  checkAvailability()
}

const confirmReservation = async () => {
  if (availability.value <= 0) {
    errorMsg.value = "No hay cupos disponibles para estas fechas."
    return
  }

  loading.value = true
  errorMsg.value = ''
  
  const inicio = new Date(fechaInicio.value)
  const fin = new Date(fechaFin.value)
  const diffTime = Math.abs(fin - inicio)
  const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24)) + 1
  const total = diffDays * selectedService.value.precio

  const { error } = await supabase.from('reservas').insert([{
    id_usuario: session.value.user.id,
    id_canino: selectedCanino.value.id_canino,
    id_servicio: selectedService.value.id_servicio,
    fecha_inicio: fechaInicio.value,
    fecha_fin: fechaFin.value,
    intencion_pago: intencionPago.value,
    total: total
  }])

  loading.value = false
  if (error) {
    errorMsg.value = error.message
  } else {
    successMsg.value = "¡Reserva realizada con éxito!"
    setTimeout(() => router.push('/dashboard'), 2000)
  }
}
</script>

<template>
  <div class="animate-fade">
    <div class="max-w-4xl mx-auto">
      <!-- Stepper / Progress -->
      <div class="flex items-center justify-center gap-4 mb-12">
        <div 
          class="w-10 h-10 rounded-full flex items-center justify-center font-bold transition-all"
          :class="step >= 1 ? 'bg-primary text-white elevated-shadow' : 'bg-surface-container text-outline'"
        >1</div>
        <div class="w-12 h-1 bg-surface-container rounded-full overflow-hidden">
          <div class="h-full bg-primary transition-all duration-500" :style="{ width: step > 1 ? '100%' : '0%' }"></div>
        </div>
        <div 
          class="w-10 h-10 rounded-full flex items-center justify-center font-bold transition-all"
          :class="step >= 2 ? 'bg-primary text-white elevated-shadow' : 'bg-surface-container text-outline'"
        >2</div>
        <div class="w-12 h-1 bg-surface-container rounded-full overflow-hidden">
          <div class="h-full bg-primary transition-all duration-500" :style="{ width: step > 2 ? '100%' : '0%' }"></div>
        </div>
        <div 
          class="w-10 h-10 rounded-full flex items-center justify-center font-bold transition-all"
          :class="step >= 3 ? 'bg-primary text-white elevated-shadow' : 'bg-surface-container text-outline'"
        >3</div>
      </div>

      <div v-if="errorMsg" class="mb-6 p-4 bg-error-container text-error rounded-xl font-label-sm">
        {{ errorMsg }}
      </div>
      <div v-if="successMsg" class="mb-6 p-4 bg-secondary-container text-secondary rounded-xl font-label-sm">
        {{ successMsg }}
      </div>

      <!-- Step 1: Select Service -->
      <div v-if="step === 1" class="grid grid-cols-1 md:grid-cols-2 gap-6 animate-fade">
        <div 
          v-for="srv in services" 
          :key="srv.id_servicio"
          @click="selectService(srv)"
          class="bg-white p-8 rounded-2xl ambient-shadow border border-slate-100 cursor-pointer group hover:border-primary transition-all"
        >
          <div class="w-14 h-14 rounded-2xl bg-primary-container/10 flex items-center justify-center text-primary mb-6 group-hover:scale-110 transition-transform">
            <span class="material-symbols-outlined text-3xl">hotel</span>
          </div>
          <h3 class="text-xl font-bold text-on-surface mb-2 font-headline-md">{{ srv.nombre }}</h3>
          <p class="font-body-md text-outline mb-6">Alojamiento y cuidado de calidad para la comodidad de tu mascota.</p>
          <div class="flex justify-between items-end">
            <div class="text-xs uppercase tracking-widest text-outline font-label-sm">Precio por día</div>
            <div class="text-2xl font-black text-primary font-display-md">${{ srv.precio.toLocaleString() }}</div>
          </div>
        </div>
      </div>

      <!-- Step 2: Config Dates -->
      <div v-if="step === 2" class="bg-white p-10 rounded-2xl ambient-shadow border border-slate-100 animate-fade">
        <h3 class="text-2xl font-bold text-primary mb-8 font-headline-lg">Seleccionar Periodo de Reserva</h3>
        
        <div class="grid grid-cols-1 md:grid-cols-2 gap-8 mb-10">
          <div class="space-y-2">
            <label class="font-label-lg text-on-surface">Fecha de Inicio</label>
            <input type="date" v-model="fechaInicio" :min="new Date().toISOString().split('T')[0]" class="w-full px-4 py-3 rounded-xl border border-slate-200 focus:border-primary focus:ring-2 focus:ring-primary/20 outline-none transition-all bg-white" />
          </div>
          <div class="space-y-2">
            <label class="font-label-lg text-on-surface">Fecha de Fin</label>
            <input type="date" v-model="fechaFin" :min="fechaInicio" class="w-full px-4 py-3 rounded-xl border border-slate-200 focus:border-primary focus:ring-2 focus:ring-primary/20 outline-none transition-all bg-white" />
          </div>
        </div>

        <div v-if="availability !== null" class="p-6 rounded-xl border-2 mb-10 transition-all" :class="availability > 0 ? 'bg-secondary/5 border-secondary/20' : 'bg-error/5 border-error/20'">
          <div class="flex items-center gap-3">
            <span class="material-symbols-outlined" :class="availability > 0 ? 'text-secondary' : 'text-error'">
              {{ availability > 0 ? 'check_circle' : 'error' }}
            </span>
            <span class="font-bold" :class="availability > 0 ? 'text-secondary' : 'text-error'">
              {{ availability > 0 ? `${availability} cupos disponibles` : 'No hay disponibilidad para estas fechas' }}
            </span>
          </div>
        </div>

        <div class="flex justify-between">
          <button @click="step = 1" class="font-bold text-outline hover:text-primary transition-all">Volver a servicios</button>
          <button 
            @click="step = 3" 
            :disabled="availability <= 0 || loading"
            class="bg-primary text-white px-10 py-4 rounded-xl font-bold elevated-shadow active:scale-95 transition-all disabled:opacity-50"
          >
            Siguiente Paso
          </button>
        </div>
      </div>

      <!-- Step 3: Confirmation -->
      <div v-if="step === 3" class="bg-white p-10 rounded-2xl ambient-shadow border border-slate-100 animate-fade">
        <h3 class="text-2xl font-bold text-primary mb-8 font-headline-lg">Confirmar Reserva</h3>
        
        <div class="bg-surface p-8 rounded-xl border border-slate-100 mb-8 space-y-4">
          <div class="flex justify-between border-b border-slate-200 pb-4">
            <span class="text-outline font-label-lg">Servicio</span>
            <span class="font-bold text-on-surface">{{ selectedService.nombre }}</span>
          </div>
          <div class="flex justify-between border-b border-slate-200 pb-4">
            <span class="text-outline font-label-lg">Duración</span>
            <span class="font-bold text-on-surface">{{ fechaInicio }} al {{ fechaFin }}</span>
          </div>
        </div>

        <div class="space-y-6">
          <div class="space-y-2">
            <label class="font-label-lg text-on-surface">Seleccionar Mascota</label>
            <select v-model="selectedCanino" class="w-full px-4 py-3 rounded-xl border border-slate-200 focus:border-primary focus:ring-2 focus:ring-primary/20 outline-none transition-all bg-white">
              <option v-for="c in caninos" :key="c.id_canino" :value="c">{{ c.nombre_canino }} ({{ c.raza }})</option>
            </select>
          </div>

          <div class="space-y-2">
            <label class="font-label-lg text-on-surface">Método de Pago</label>
            <select v-model="intencionPago" class="w-full px-4 py-3 rounded-xl border border-slate-200 focus:border-primary focus:ring-2 focus:ring-primary/20 outline-none transition-all bg-white">
              <option value="Pendiente">Pagar en clínica</option>
              <option value="Transferencia">Transferencia Bancaria</option>
              <option value="Efectivo">Efectivo</option>
            </select>
          </div>
        </div>

        <div class="flex justify-between mt-12 pt-8 border-t border-slate-100">
          <button @click="step = 2" class="font-bold text-outline hover:text-primary transition-all">Volver</button>
          <button 
            @click="confirmReservation" 
            :disabled="!selectedCanino || loading"
            class="bg-primary text-white px-12 py-4 rounded-xl font-bold elevated-shadow active:scale-95 transition-all"
          >
            {{ loading ? 'Procesando...' : 'Confirmar Reserva' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>


