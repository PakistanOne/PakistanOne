const { spawn } = require('node:child_process');
const path = require('node:path');

const services = [
  ['Gateway', 'api-gateway'],
  ['Auth', 'services/auth-service'],
  ['Education', 'services/education-service'],
  ['Identity', 'services/identity-service'],
  ['Government', 'services/government-service'],
  ['Health', 'services/health-service'],
  ['Islamic', 'services/islamic-service'],
  ['Alerts', 'services/alerts-service'],
];

const children = services.map(([name, folder]) => {
  const child = spawn('node', ['server.js'], {
    cwd: path.join(__dirname, folder),
    stdio: ['inherit', 'pipe', 'pipe'],
  });

  const write = stream => stream.on('data', data => {
    process.stdout.write(`[${name}] ${data}`);
  });

  write(child.stdout);
  write(child.stderr);
  child.on('exit', code => {
    if (code && !stopping) {
      console.error(`[${name}] stopped with code ${code}.`);
    }
  });
  return child;
});

let stopping = false;
function stopAll() {
  if (stopping) return;
  stopping = true;
  console.log('\nStopping PakistanOne backend services...');
  children.forEach(child => child.kill());
}

process.on('SIGINT', stopAll);
process.on('SIGTERM', stopAll);
