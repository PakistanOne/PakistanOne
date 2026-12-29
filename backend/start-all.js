const { spawn } = require('node:child_process');
const { randomBytes } = require('node:crypto');
const { existsSync, mkdirSync } = require('node:fs');
const net = require('node:net');
const path = require('node:path');
const readline = require('node:readline');

const localConfig = path.join(__dirname, '.env.local');
if (existsSync(localConfig)) process.loadEnvFile(localConfig);

function localPort(value, fallback) {
  const port = Number(value || fallback);
  if (!Number.isInteger(port) || port < 1 || port > 65535) throw new Error('Invalid local port.');
  return port;
}

const gatewayPort = localPort(process.env.LOCAL_GATEWAY_PORT, 3000);
const mongoPort = localPort(process.env.LOCAL_MONGO_PORT, 27018);
const services = [
  ['Auth', 'auth', 5000],
  ['Education', 'education', 5001],
  ['Identity', 'identity', 5002],
  ['Government', 'government', 5003],
  ['AI', 'ai', 5004],
  ['Health', 'health', 5005],
  ['Islamic', 'islamic', 5006],
  ['Alerts', 'alerts', 5007],
  ['Finance', 'finance', 5008],
  ['News', 'news', 5009],
  ['Gateway', 'gateway', gatewayPort],
];

const children = [];
const failed = new Set();
let stopping = false;

function stopAll(code = 0) {
  if (stopping) return;
  stopping = true;
  process.exitCode = code;
  for (const child of children) child.kill();
}

function start(name, command, args, options) {
  const child = spawn(command, args, {
    stdio: ['ignore', 'pipe', 'pipe'], windowsHide: true, ...options,
  });
  children.push(child);
  for (const [stream, target] of [[child.stdout, process.stdout], [child.stderr, process.stderr]]) {
    readline.createInterface({ input: stream }).on('line', line => target.write(`[${name}] ${line}\n`));
  }
  child.on('error', error => {
    if (stopping) return;
    failed.add(name);
    console.error(`[${name}] could not start: ${error.message}`);
  });
  child.on('exit', (code, signal) => {
    if (stopping) return;
    failed.add(name);
    console.error(`[${name}] stopped (${code ?? signal}). Other services are still running. Check the messages above.`);
  });
}

function portIsOpen(port) {
  return new Promise(resolve => {
    const socket = net.createConnection({ host: '127.0.0.1', port });
    function finish(open) {
      socket.destroy();
      resolve(open);
    }
    socket.on('error', () => finish(false));
    socket.once('connect', () => finish(true));
    socket.setTimeout(500, () => finish(false));
  });
}

async function waitForPort(port, name) {
  const deadline = Date.now() + 45000;
  while (!stopping && !failed.has(name) && Date.now() < deadline) {
    if (await portIsOpen(port)) return true;
    await new Promise(resolve => setTimeout(resolve, 250));
  }
  return false;
}

async function main() {
  const allPorts = [...services.map(([, , port]) => port), mongoPort];
  if (new Set(allPorts).size !== allPorts.length) throw new Error('Local ports must be distinct.');
  const open = await Promise.all(services.map(async ([name, , port]) => (await portIsOpen(port)) ? `${name} (${port})` : null));
  const occupied = open.filter(Boolean);
  if (occupied.length) {
    throw new Error(`Local service ports are already in use: ${occupied.join(', ')}. Use the already-running backend, or stop it before starting another.`);
  }

  const aiDirectory = path.join(__dirname, 'services', 'ai-service');
  const python = process.env.LOCAL_AI_PYTHON || path.join(
    aiDirectory, '.venv', process.platform === 'win32' ? 'Scripts/python.exe' : 'bin/python',
  );
  if (!existsSync(python)) throw new Error('Set LOCAL_AI_PYTHON or set up the AI virtual environment first.');

  const mongoBinary = process.env.LOCAL_MONGOD;
  if (mongoBinary) {
    if (await portIsOpen(mongoPort)) throw new Error(`The managed MongoDB port ${mongoPort} is already in use.`);
    const dataPath = path.resolve(__dirname, process.env.LOCAL_MONGO_DATA || '.verify/native-mongo/data');
    mkdirSync(dataPath, { recursive: true });
    start('MongoDB', mongoBinary, [
      '--bind_ip', '127.0.0.1', '--port', String(mongoPort), '--dbpath', dataPath,
      '--logpath', path.join(dataPath, 'mongod.log'), '--logappend',
    ], { cwd: __dirname });
    if (!await waitForPort(mongoPort, 'MongoDB') && !stopping) {
      throw new Error(`MongoDB did not start on port ${mongoPort}. Check its log under ${dataPath}.`);
    }
  } else if (!await portIsOpen(mongoPort)) {
    throw new Error(`Start local MongoDB on port ${mongoPort} or set LOCAL_MONGOD in backend/.env.local.`);
  }
  if (stopping) return;

  const serviceUrls = Object.fromEntries(services
    .filter(([, key]) => key !== 'gateway')
    .map(([, key, port]) => [`${key.toUpperCase()}_SERVICE_URL`, `http://127.0.0.1:${port}`]));
  const shared = {
    ...process.env, ...serviceUrls, GATEWAY_HOST: '127.0.0.1',
    JWT_SECRET: process.env.LOCAL_JWT_SECRET || randomBytes(32).toString('hex'),
    GOOGLE_APPLICATION_CREDENTIALS: process.env.LOCAL_FIREBASE_FILE || '',
  };

  for (const [name, key, port] of services) {
    const cwd = key === 'gateway' ? path.join(__dirname, 'api-gateway') : path.join(__dirname, 'services', `${key}-service`);
    const uri = `mongodb://127.0.0.1:${mongoPort}/pakistanone_dev_${key}`;
    const env = { ...shared, PORT: String(port), MONGO_URI: uri, FINANCE_MONGO_URI: uri };
    if (key === 'ai') {
      start(name, python, ['-m', 'uvicorn', 'app:app', '--host', '127.0.0.1', '--port', String(port)], { cwd, env });
    } else {
      start(name, process.execPath, ['server.js'], { cwd, env });
    }
  }
  await Promise.all(services.map(([name, , port]) => waitForPort(port, name)));
  if (stopping) return;
  console.log('\nPakistanOne backend status');
  let online = 0;
  for (const [name, , port] of services) {
    const listening = !failed.has(name) && await portIsOpen(port);
    if (listening) online++;
    console.log(`  ${name.padEnd(12)} ${listening ? 'RUNNING' : 'NOT RUNNING'} (${port})`);
  }
  if (!online) throw new Error('No backend services started.');
  console.log(`Gateway: http://127.0.0.1:${gatewayPort}. Press Ctrl+C to stop the services started here.`);
}

process.on('SIGINT', () => stopAll());
process.on('SIGTERM', () => stopAll());
main().catch(error => {
  console.error(error.message);
  stopAll(1);
});
