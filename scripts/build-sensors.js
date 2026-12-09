// Compila o leitor de sensores (LibreHardwareMonitor) antes do build do app.
// Nunca derruba o build: se o dotnet não estiver disponível ou der erro, o app sai sem os sensores extras.
const { spawnSync } = require('child_process');
const path = require('path');
const fs = require('fs');

const root = path.resolve(__dirname, '..');
const out = path.join(root, 'src-tauri', 'resources', 'sensors');
try {
  fs.mkdirSync(out, { recursive: true });
  const r = spawnSync(
    'dotnet',
    ['publish', path.join(root, 'sensors', 'ClearSensors.csproj'), '-c', 'Release', '-o', out],
    { stdio: 'inherit', shell: process.platform === 'win32' }
  );
  console.log('[sensores]', r.status === 0 ? 'compilado com sucesso' : 'não compilou, o app segue sem eles');
} catch (e) {
  console.log('[sensores] ignorado:', e && e.message);
}
process.exit(0);
