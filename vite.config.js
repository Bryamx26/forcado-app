import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  server: {
    host: true,
    // changeOrigin: false garde le Host du navigateur, que l'API compare à l'Origin (server/security.js).
    proxy: { '/api': { target: process.env.API_URL || 'http://localhost:3001', changeOrigin: false } },
  },
});
