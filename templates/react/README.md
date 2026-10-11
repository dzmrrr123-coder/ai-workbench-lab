# React Template

Modern React starter with Vite, TypeScript, and Tailwind CSS.

## Stack

- **React 18** - UI library
- **Vite 5** - Build tool & dev server
- **TypeScript** - Type safety
- **Tailwind CSS 3** - Utility-first styling
- **ESLint + Prettier** - Code quality
- **Vitest + React Testing Library** - Testing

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
├── hooks/          # Custom hooks
├── test/           # Test setup & utilities
├── App.tsx         # Main app component
├── main.tsx        # Entry point
└── index.css       # Global styles (Tailwind imports)
```

## Path Aliases

```json
// tsconfig.json
"paths": {
  "@/*": ["src/*"]
}
```

Usage: `import { Button } from '@/components/Button'`

## GitHub Actions CI

Included workflow: `.github/workflows/ci.yml` (run `npm run lint`, `npm run test`, `npm run build`)

## Customization

- **Tailwind**: Edit `tailwind.config.js`
- **ESLint**: Edit `.eslintrc.cjs`
- **Prettier**: Edit `.prettierrc`
- **Vite**: Edit `vite.config.ts`

## Docker

```bash
docker build -t my-app .
docker run --rm -p 8080:80 my-app
```

Two stages: `node:22-alpine` builds, `nginx:1.27-alpine` serves `dist/` on
port 80. `nginx.conf` sets `try_files ... /index.html` so deep links fall back
to the SPA rather than 404.