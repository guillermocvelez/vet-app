import { createRouter, createWebHistory } from 'vue-router'
import { supabase } from '../utils/supabase'

import Login from '../views/Login.vue'
import Register from '../views/Register.vue'
import Dashboard from '../views/Dashboard.vue'
import AgendarCita from '../views/AgendarCita.vue'
import VetDashboard from '../views/VetDashboard.vue'
import AgendarReserva from '../views/AgendarReserva.vue'
import SolicitudFuneraria from '../views/SolicitudFuneraria.vue'
import VetHistorial from '../views/VetHistorial.vue'

const routes = [
  { path: '/', redirect: '/login' },
  { path: '/login', component: Login, name: 'Login' },
  { path: '/register', component: Register, name: 'Register' },
  { 
    path: '/dashboard', 
    component: Dashboard, 
    name: 'Dashboard',
    meta: { requiresAuth: true }
  },
  { 
    path: '/agendar', 
    component: AgendarCita, 
    name: 'Agendar',
    meta: { requiresAuth: true }
  },
  { 
    path: '/reservar-alojamiento', 
    component: AgendarReserva, 
    name: 'AgendarReserva',
    meta: { requiresAuth: true }
  },
  { 
    path: '/servicio-funerario', 
    component: SolicitudFuneraria, 
    name: 'SolicitudFuneraria',
    meta: { requiresAuth: true }
  },
  { 
    path: '/vet-dashboard', 
    component: VetDashboard, 
    name: 'VetDashboard',
    meta: { requiresAuth: true }
  },
  { 
    path: '/vet-historial', 
    component: VetHistorial, 
    name: 'VetHistorial',
    meta: { requiresAuth: true }
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

// Navigation Guard
router.beforeEach(async (to, from, next) => {
  const requiresAuth = to.matched.some(record => record.meta.requiresAuth)
  const { data: { session } } = await supabase.auth.getSession()

  if (requiresAuth && !session) {
    next('/login')
  } else if ((to.name === 'Login' || to.name === 'Register') && session) {
    // Si ya tiene sesión, redirigir según su rol
    const { data: profile } = await supabase
      .from('usuarios')
      .select('rol')
      .eq('id', session.user.id)
      .single()
      
    if (profile?.rol === 'Veterinario') {
      next('/vet-dashboard')
    } else {
      next('/dashboard')
    }
  } else {
    next()
  }
})

export default router
