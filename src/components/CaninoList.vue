<script setup>
import { ref, onMounted } from 'vue'
import { supabase } from '../utils/supabase'

const props = defineProps({
  userId: {
    type: String,
    required: true
  }
})

const caninos = ref([])
const loading = ref(true)
const showForm = ref(false)

// Form data
const nombre_canino = ref('')
const raza = ref('')
const edad = ref('')

const fetchCaninos = async () => {
  loading.value = true
  const { data, error } = await supabase
    .from('caninos')
    .select('*')
    .order('created_at', { ascending: false })
    
  if (!error && data) {
    caninos.value = data
  }
  loading.value = false
}

onMounted(() => {
  fetchCaninos()
})

const addCanino = async () => {
  if (!nombre_canino.value) return
  
  const { error } = await supabase
    .from('caninos')
    .insert([
      { 
        id_usuario: props.userId,
        nombre_canino: nombre_canino.value,
        raza: raza.value,
        edad: parseInt(edad.value) || null
      }
    ])
    
  if (!error) {
    nombre_canino.value = ''
    raza.value = ''
    edad.value = ''
    showForm.value = false
    fetchCaninos()
  } else {
    alert("Error al registrar canino: " + error.message)
  }
}

const deleteCanino = async (id) => {
  if (confirm('¿Estás seguro de eliminar este registro?')) {
    const { error } = await supabase
      .from('caninos')
      .delete()
      .eq('id_canino', id)
      
    if (!error) {
      fetchCaninos()
    }
  }
}
</script>

<template>
  <div class="animate-fade">
    <div class="flex justify-between items-center mb-8">
      <h3 class="text-2xl font-bold text-primary font-headline-lg">Mis Mascotas</h3>
      <button 
        @click="showForm = !showForm" 
        class="bg-primary/5 text-primary px-4 py-2 rounded-lg font-bold font-label-lg hover:bg-primary/10 transition-all border border-primary/20"
      >
        {{ showForm ? 'Cancelar' : '+ Añadir Mascota' }}
      </button>
    </div>

    <!-- Registration Form -->
    <div v-if="showForm" class="bg-surface p-8 rounded-xl border border-slate-100 mb-8 animate-fade">
      <h4 class="text-lg font-bold text-on-surface mb-6 font-headline-md">Registrar Nueva Mascota</h4>
      <form @submit.prevent="addCanino" class="space-y-6">
        <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div class="space-y-1">
            <label class="text-xs font-bold text-outline font-label-sm">Nombre</label>
            <input type="text" v-model="nombre_canino" placeholder="Ej. Max" required class="input-field" />
          </div>
          <div class="space-y-1">
            <label class="text-xs font-bold text-outline font-label-sm">Raza</label>
            <input type="text" v-model="raza" placeholder="Ej. Labrador" class="input-field" />
          </div>
          <div class="space-y-1">
            <label class="text-xs font-bold text-outline font-label-sm">Edad</label>
            <input type="number" v-model="edad" placeholder="Años" min="0" class="input-field" />
          </div>
        </div>
        <div class="flex justify-end">
          <button type="submit" class="bg-primary text-white px-8 py-3 rounded-xl font-bold elevated-shadow active:scale-95 transition-all">
            Guardar Registro
          </button>
        </div>
      </form>
    </div>

    <!-- List -->
    <div v-if="loading" class="flex justify-center py-12">
      <span class="material-symbols-outlined animate-spin text-primary text-3xl">sync</span>
    </div>
    
    <div v-else-if="caninos.length === 0 && !showForm" class="text-center py-12 bg-surface rounded-xl border border-dashed border-slate-200">
      <p class="font-body-md text-outline">Aún no tienes mascotas registradas.</p>
    </div>

    <div v-else class="grid grid-cols-1 md:grid-cols-2 gap-6">
      <div 
        v-for="canino in caninos" 
        :key="canino.id_canino" 
        class="bg-white p-6 rounded-2xl ambient-shadow border border-slate-100 flex items-center gap-4 group hover:border-primary/20 transition-all"
      >
        <div class="w-16 h-16 rounded-full bg-surface-container flex items-center justify-center text-2xl group-hover:scale-110 transition-transform">
          🐾
        </div>
        <div class="flex-1">
          <h4 class="text-lg font-bold text-on-surface font-headline-md">{{ canino.nombre_canino }}</h4>
          <p class="font-body-md text-outline">
            {{ canino.raza || 'Mestizo' }} • {{ canino.edad ? canino.edad + ' años' : 'Edad desconocida' }}
          </p>
        </div>
        <button 
          @click="deleteCanino(canino.id_canino)" 
          class="p-2 text-outline hover:text-error hover:bg-error/10 rounded-lg transition-all"
        >
          <span class="material-symbols-outlined">delete</span>
        </button>
      </div>
    </div>
  </div>
</template>

<style scoped>
.input-field {
  @apply w-full px-4 py-2.5 rounded-lg border border-slate-200 focus:border-primary focus:ring-2 focus:ring-primary/20 outline-none transition-all bg-white font-body-md;
}
</style>
