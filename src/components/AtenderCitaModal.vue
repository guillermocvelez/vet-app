<script setup>
import { ref } from 'vue'
import { supabase } from '../utils/supabase'

const props = defineProps({
  cita: {
    type: Object,
    required: true
  }
})

const emit = defineEmits(['close', 'success'])

const form = ref({
  diagnostico: '',
  tratamiento: '',
  notas_medicas: ''
})

const loading = ref(false)
const errorMsg = ref('')

const handleSubmit = async () => {
  if (!form.value.diagnostico) {
    errorMsg.value = 'El diagnóstico es obligatorio.'
    return
  }

  loading.value = true
  errorMsg.value = ''

  try {
    // 1. Insertar en historial_clinico
    const { error: histError } = await supabase
      .from('historial_clinico')
      .insert({
        id_cita: props.cita.id_cita,
        id_canino: props.cita.id_canino,
        diagnostico: form.value.diagnostico,
        tratamiento: form.value.tratamiento,
        notas_medicas: form.value.notas_medicas
      })

    if (histError) throw histError

    // 2. Actualizar estado de la cita
    const { error: citaError } = await supabase
      .from('citas')
      .update({ estado: 'Atendida' })
      .eq('id_cita', props.cita.id_cita)

    if (citaError) throw citaError

    emit('success')
    emit('close')
  } catch (err) {
    console.error('Error al guardar historial:', err)
    errorMsg.value = 'Error al guardar el historial médico.'
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="fixed inset-0 z-[1000] flex items-center justify-center p-4" @click.self="emit('close')">
    <!-- Backdrop -->
    <div class="absolute inset-0 bg-on-background/40 backdrop-blur-sm transition-opacity"></div>

    <!-- Modal Content -->
    <div class="relative w-full max-w-2xl bg-white rounded-[32px] overflow-hidden elevated-shadow animate-fade border border-surface-variant">
      <!-- Header -->
      <header class="p-8 pb-4 flex justify-between items-start">
        <div class="flex gap-4">
          <div class="w-14 h-14 rounded-2xl bg-primary/10 flex items-center justify-center text-primary">
            <span class="material-symbols-outlined text-3xl">medical_information</span>
          </div>
          <div>
            <h2 class="text-2xl font-bold text-primary font-headline-lg leading-tight">Atender Cita</h2>
            <div class="flex items-center gap-2 mt-1">
              <span class="bg-secondary/10 text-secondary px-3 py-0.5 rounded-full text-xs font-bold font-label-sm uppercase tracking-wider">
                {{ cita.servicios?.nombre }}
              </span>
              <span class="text-outline text-sm font-body-md flex items-center gap-1">
                <span class="material-symbols-outlined text-base">pets</span>
                {{ cita.caninos?.nombre_canino }}
              </span>
            </div>
          </div>
        </div>
        <button 
          @click="emit('close')" 
          class="p-2 hover:bg-surface-container rounded-full text-outline transition-colors active:scale-90"
        >
          <span class="material-symbols-outlined">close</span>
        </button>
      </header>

      <!-- Body -->
      <form @submit.prevent="handleSubmit" class="p-8 pt-4 space-y-6">
        <!-- Diagnóstico -->
        <div class="space-y-2">
          <label for="diagnostico" class="flex items-center gap-2 text-sm font-bold text-primary font-label-lg">
            <span class="material-symbols-outlined text-lg">description</span>
            Diagnóstico Médico *
          </label>
          <textarea 
            id="diagnostico" 
            v-model="form.diagnostico" 
            placeholder="Describe el hallazgo clínico principal..."
            rows="3"
            required
            class="w-full bg-surface-container-low border border-outline-variant rounded-2xl p-4 focus:border-primary focus:ring-1 focus:ring-primary transition-all text-on-surface font-body-md placeholder:text-outline/50 resize-none"
          ></textarea>
        </div>

        <!-- Tratamiento -->
        <div class="space-y-2">
          <label for="tratamiento" class="flex items-center gap-2 text-sm font-bold text-primary font-label-lg">
            <span class="material-symbols-outlined text-lg">medication</span>
            Tratamiento y Receta
          </label>
          <textarea 
            id="tratamiento" 
            v-model="form.tratamiento" 
            placeholder="Medicamentos, dosis, frecuencia y recomendaciones..."
            rows="3"
            class="w-full bg-surface-container-low border border-outline-variant rounded-2xl p-4 focus:border-primary focus:ring-1 focus:ring-primary transition-all text-on-surface font-body-md placeholder:text-outline/50 resize-none"
          ></textarea>
        </div>

        <!-- Notas -->
        <div class="space-y-2">
          <label for="notas" class="flex items-center gap-2 text-sm font-bold text-primary font-label-lg">
            <span class="material-symbols-outlined text-lg">event_note</span>
            Notas del Paciente
          </label>
          <textarea 
            id="notas" 
            v-model="form.notas_medicas" 
            placeholder="Observaciones de comportamiento, peso, pulso, etc."
            rows="2"
            class="w-full bg-surface-container-low border border-outline-variant rounded-2xl p-4 focus:border-primary focus:ring-1 focus:ring-primary transition-all text-on-surface font-body-md placeholder:text-outline/50 resize-none"
          ></textarea>
        </div>

        <!-- Error Message -->
        <div v-if="errorMsg" class="flex items-center gap-2 p-4 bg-error/10 text-error rounded-xl border border-error/20 animate-fade">
          <span class="material-symbols-outlined">error</span>
          <span class="text-sm font-bold font-body-md">{{ errorMsg }}</span>
        </div>

        <!-- Actions -->
        <div class="flex items-center justify-end gap-4 pt-4">
          <button 
            type="button" 
            @click="emit('close')" 
            class="px-6 py-3 rounded-xl font-bold text-outline hover:bg-surface-container transition-colors active:scale-95"
            :disabled="loading"
          >
            Cancelar
          </button>
          <button 
            type="submit" 
            class="flex items-center gap-2 px-8 py-3 bg-primary text-white rounded-xl font-bold elevated-shadow hover:bg-primary-container transition-all active:scale-95 disabled:opacity-50 disabled:pointer-events-none"
            :disabled="loading"
          >
            <span v-if="loading" class="material-symbols-outlined animate-spin text-lg">sync</span>
            <span>{{ loading ? 'Guardando...' : 'Finalizar Atención' }}</span>
          </button>
        </div>
      </form>
    </div>
  </div>
</template>

<style scoped>
.animate-fade {
  animation: fadeIn 0.4s ease-out;
}

@keyframes fadeIn {
  from { opacity: 0; transform: translateY(20px); }
  to { opacity: 1; transform: translateY(0); }
}
</style>
