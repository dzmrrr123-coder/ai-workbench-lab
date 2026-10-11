# Vue Template

Modern Vue 3 starter with Vite, TypeScript, Tailwind CSS, Pinia, and Vue Router.

## Stack

- **Vue 3** - Progressive framework (Composition API)
- **Vite 5** - Build tool & dev server
- **TypeScript** - Type safety
- **Tailwind CSS 3** - Utility-first styling
- **Pinia** - State management
- **Vue Router 4** - Routing
- **ESLint + Prettier** - Code quality
- **Vitest + Vue Test Utils** - Testing

## Quick Start

```bash
# Install dependencies
npm install

# Start dev server
npm run dev

# Run tests
npm run test

# Build for production
npm run build

# Preview production build
npm run preview

# Lint
npm run lint

# Format
npm run format
```

## Project Structure

```
src/
├── components/     # Reusable components
├── views/          # Page components (routed)
├── stores/         # Pinia stores
├── router/         # Vue Router config
├── test/           # Test setup & utilities
├── App.vue         # Root component
├── main.ts         # Entry point
└── index.css       # Global styles (Tailwind imports)
```

## Path Aliases

```json
// tsconfig.json
"paths": {
  "@/*": ["src/*"]
}
```

Usage: `import { useCounterStore } from '@/stores/counter'`

## Key Features

### Pinia Store (src/stores/counter.ts)
```typescript
const store = useCounterStore()
store.increment()
store.count // reactive
```

### Vue Router (src/router/index.ts)
```typescript
// Routes defined in router/index.ts
<router-link to="/about">About</router-link>
<RouterView />
```

### Composition API
```vue
<script setup lang="ts">
import { ref } from 'vue'
const count = ref(0)
</script>
```

## GitHub Actions CI

Included workflow: `.github/workflows/ci.yml`

## Customization

- **Tailwind**: Edit `tailwind.config.js`
- **ESLint**: Edit `.eslintrc.cjs`
- **Prettier**: Edit `.prettierrc`
- **Vite**: Edit `vite.config.ts`
- **Pinia**: Add stores in `src/stores/`
- **Router**: Add routes in `src/router/index.ts`

## Docker

```bash
docker build -t my-app .
docker run --rm -p 8080:80 my-app
```

Two stages: `node:22-alpine` builds, `nginx:1.27-alpine` serves `dist/` on
port 80.

**This is also the fix for the history-mode problem below.** The bundled
`nginx.conf` contains:

```nginx
location / {
    try_files $uri $uri/ /index.html;
}
```

Without it, `/about` returns 404 and `<RouterView />` renders nothing — with no
console error, so it looks like a broken component rather than a hosting
problem.

## Deployment note: history-mode routing

The router uses `createWebHistory`, so the server must rewrite unknown paths to
`index.html`. Otherwise a request for `/index.html` matches no route and
`<RouterView />` renders nothing — with no console error, so it looks like a
broken component rather than a hosting problem.

- `npm run preview` (Vite) already handles this.
- nginx: `try_files $uri $uri/ /index.html;`
- If you must avoid rewrites, switch to `createWebHashMemory`... use
  `createWebHashHistory` instead.

## Testing note

The bundled tests mount components directly with `@vue/test-utils`, so they do
not exercise routing. A broken route can pass every unit test and still render an
empty page — see the deployment note above.