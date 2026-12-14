const { spawn } = require('node:child_process');
const net = require('node:net');
const path = require('node:path');
const readline = require('node:readline');

const services = [
  { name: 'Gateway', port: 3000, folder: 'api-gateway' },
  { name: 'Auth', port: 5000, folder: 'services/auth-service' },
  { name: 'Education', port: 5001, folder: 'services/education-service' },
  { name: 'Identity', port: 5002, folder: 'services/identity-service' },
  { name: 'Government', port: 5003, folder: 'services/government-service' },
  {
    name: 'AI',
    port: 5004,
    folder: 'services/ai-service',
    command: 'powershell.exe',
    args: ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', 'run.ps1'],
  },
  { name: 'Health', port: 5005, folder: 'services/health-service' },
  { name: 'Islamic', port: 5006, folder: 'services/islamic-service' },
  { name: 'Alerts & Safety', port: 5007, folder: 'services/alerts-service' },
  { name: 'Finance', port: 5008, folder: 'services/finance-service' },
  { name: 'News', port: 5009, folder: 'services/news-service' },
];

const children = [];
let stopping = false;

function portIsOpen(port) {
  return new Promise(resolve => {
    const socket = net.createConnection({ host: '127.0.0.1', port });
    const finish = open => {
      socket.removeAllListeners();
      socket.destroy();
      resolve(open);
    };
    socket.setTimeout(500);
    socket.once('connect', () => finish(true));
    socket.once('timeout', () => finish(false));
    socket.once('error', () => finish(false));
  });
}

async function waitForPort(port, timeoutMs = 20000) {
  const deadline = Date.now() + timeoutMs;
  while (Date.now() < deadline) {
    if (await portIsOpen(port)) return true;
    await new Promise(resolve => setTimeout(resolve, 250));
  }
  return false;
}

function prefixLines(stream, name, target) {
  const lines = readline.createInterface({ input: stream });
  lines.on('line', line => target.write(`[${name}] ${line}\n`));
}

function startService(service) {
  const child = spawn(
    service.command || process.execPath,
    service.args || ['server.js'],
    {
      cwd: path.join(__dirname, service.folder),
      stdio: ['ignore', 'pipe', 'pipe'],
      windowsHide: true,
    },
  );

  prefixLines(child.stdout, service.name, process.stdout);
  prefixLines(child.stderr, service.name, process.stderr);
  child.on('error', error => {
    console.error(`[${service.name}] could not start: ${error.message}`);
  });
  child.on('exit', code => {
    if (!stopping && code) {
      console.error(`[${service.name}] stopped with code ${code}.`);
    }
  });
  children.push(child);
}

async function showStatus() {
  console.log('\nPakistanOne backend status');
  for (const service of services) {
    const running = await portIsOpen(service.port);
    console.log(
      `${service.name.padEnd(18)} ${running ? 'RUNNING' : 'NOT RUNNING'} (${service.port})`,
    );
  }
}

async function main() {
  console.log('Starting PakistanOne backend services...');
  for (const service of services) {
    if (await portIsOpen(service.port)) {
      console.log(`[${service.name}] already running on port ${service.port}.`);
    } else {
      startService(service);
    }
  }

  await Promise.all(services.map(service => waitForPort(service.port)));
  await showStatus();
}

function stopAll() {
  if (stopping) return;
  stopping = true;
  console.log('\nStopping services started by this command...');
  for (const child of children) child.kill();
  setTimeout(() => process.exit(0), 1000).unref();
}

process.on('SIGINT', stopAll);
process.on('SIGTERM', stopAll);

main().catch(error => {
  console.error(`Backend launcher failed: ${error.message}`);
  stopAll();
  process.exitCode = 1;
});
