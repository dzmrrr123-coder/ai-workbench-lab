<script setup lang="ts">
import { useCounterStore } from '@/stores/counter'
import { ref } from 'vue'

const counterStore = useCounterStore()
const localCount = ref(0)

function incrementLocal() {
  localCount.value++
}
</script>

<template>
  <div class="min-h-screen flex flex-col items-center justify-center p-4">
    <div class="bg-white rounded-lg shadow-md p-8 max-w-md w-full">
      <h1 class="text-2xl font-bold text-gray-900 mb-6 text-center">Vue 3 + Vite + TS + Tailwind</h1>
      
      <div class="space-y-6">
        <!-- Pinia Store Counter -->
        <div class="border-t pt-6">
          <h2 class="text-lg font-semibold text-gray-700 mb-4 text-center">Pinia Store Counter</h2>
          <div class="text-center">
            <p class="text-gray-600 mb-4">Count: <span class="font-mono text-3xl font-bold text-green-600">{{ counterStore.count }}</span></p>
            <div class="flex gap-2 justify-center">
              <button class="px-4 py-2 bg-green-600 text-white rounded-lg hover:bg-green-700 transition-colors" @click="counterStore.increment">
                Increment
              </button>
              <button class="px-4 py-2 bg-red-600 text-white rounded-lg hover:bg-red-700 transition-colors" @click="counterStore.decrement">
                Decrement
              </button>
              <button class="px-4 py-2 bg-gray-200 text-gray-700 rounded-lg hover:bg-gray-300 transition-colors" @click="counterStore.reset">
                Reset
              </button>
            </div>
          </div>
        </div>
        
        <!-- Local Component State -->
        <div class="border-t pt-6">
          <h2 class="text-lg font-semibold text-gray-700 mb-4 text-center">Local Component State</h2>
          <div class="text-center">
            <p class="text-gray-600 mb-4">Count: <span class="font-mono text-3xl font-bold text-blue-600">{{ localCount }}</span></p>
            <button class="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors" @click="incrementLocal">
              Increment Local
            </button>
          </div>
        </div>
      </div>
      
      <div class="border-t pt-4 text-center text-sm text-gray-500">
        <p>Built with Vue 3 + TypeScript + Tailwind CSS + Pinia + Vue Router</p>
        <p class="mt-1">Run <code class="bg-gray-100 px-1 rounded">npm run dev</code> to start</p>
      </div>
    </div>
  </div>
</template>

<style scoped>
/* Home view styles */
</style>