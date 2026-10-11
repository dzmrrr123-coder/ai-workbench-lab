import { useState } from 'react'
import './App.css'

function App() {
  const [count, setCount] = useState(0)

  return (
    <div className="min-h-screen bg-gray-50 flex flex-col items-center justify-center p-4">
      <div className="bg-white rounded-lg shadow-md p-8 max-w-md w-full">
        <h1 className="text-2xl font-bold text-gray-900 mb-6 text-center">React + Vite + TS + Tailwind</h1>
        <div className="space-y-4">
          <div className="text-center">
            <p className="text-gray-600 mb-2">Count: <span className="font-mono text-3xl font-bold text-blue-600">{count}</span></p>
            <div className="flex gap-2 justify-center">
              <button
                onClick={() => setCount(c => c + 1)}
                className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors"
              >
                Increment
              </button>
              <button
                onClick={() => setCount(0)}
                className="px-4 py-2 bg-gray-200 text-gray-700 rounded-lg hover:bg-gray-300 transition-colors"
              >
                Reset
              </button>
            </div>
          </div>
          <div className="border-t pt-4 text-center text-sm text-gray-500">
            <p>Built with React 18 + TypeScript + Tailwind CSS</p>
            <p className="mt-1">Run <code className="bg-gray-100 px-1 rounded">npm run dev</code> to start</p>
          </div>
        </div>
      </div>
    </div>
  )
}

export default App