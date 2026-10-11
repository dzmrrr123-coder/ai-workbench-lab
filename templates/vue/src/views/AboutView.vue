<script setup lang="ts">
</script>

<template>
  <div class="min-h-screen flex flex-col items-center justify-center p-4">
    <div class="bg-white rounded-lg shadow-md p-8 max-w-2xl w-full">
      <h1 class="text-2xl font-bold text-gray-900 mb-6 text-center">About</h1>
      
      <div class="prose max-w-none text-gray-600">
        <h2 class="text-xl font-semibold text-gray-900 mb-3">Tech Stack</h2>
        <ul class="list-disc list-inside space-y-2">
          <li><strong>Vue 3</strong> - Progressive JavaScript Framework</li>
          <li><strong>TypeScript</strong> - Type-safe JavaScript</li>
          <li><strong>Vite</strong> - Next Generation Frontend Tooling</li>
          <li><strong>Tailwind CSS</strong> - Utility-first CSS Framework</li>
          <li><strong>Pinia</strong> - Intuitive State Management</li>
          <li><strong>Vue Router</strong> - Official Router for Vue.js</li>
        </ul>
        
        <h2 class="text-xl font-semibold text-gray-900 mt-6 mb-3">Features</h2>
        <ul class="list-disc list-inside space-y-2">
          <li>Composition API with <code>&lt;script setup&gt;</code></li>
          <li>TypeScript strict mode enabled</li>
          <li>Path aliases (@/ for src/)</li>
          <li>Vitest + Vue Test Utils for testing</li>
          <li>ESLint + Prettier for code quality</li>
          <li>GitHub Actions CI pipeline</li>
        </ul>
      </div>
      
      <div class="border-t pt-4 text-center text-sm text-gray-500 mt-6">
        <p>Built with Vue 3 + TypeScript + Tailwind CSS</p>
      </div>
    </div>
  </div>
</template>

<style scoped>
/* About view styles */
</style>