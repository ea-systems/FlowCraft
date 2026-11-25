#!/usr/bin/env node

const fs = require('node:fs');
const path = require('node:path');

const packageRoot = path.resolve(__dirname, '..');

function fail(message) {
  console.error(`FlowCraft: ${message}`);
  process.exitCode = 1;
}

function parseArgs(argv) {
  const args = { command: argv[0] || 'help', target: 'both', projectPath: process.cwd(), force: false, whatIf: false };
  let startIndex = 1;
  if (argv[0] === '--version' || argv[0] === '-v') {
    args.command = 'version';
    startIndex = 1;
  } else if (argv[0] === '--help' || argv[0] === '-h') {
    args.command = 'help';
    startIndex = 1;
  }
  for (let index = startIndex; index < argv.length; index += 1) {
    const value = argv[index];
    if (value === '--target') args.target = (argv[++index] || '').toLowerCase();
    else if (value === '--project-path') args.projectPath = argv[++index] || '';
    else if (value === '--force') args.force = true;
    else if (value === '--what-if') args.whatIf = true;
    else if (value === '--version' || value === '-v') args.command = 'version';
    else if (value === '--help' || value === '-h') args.command = 'help';
    else throw new Error(`opção desconhecida: ${value}`);
  }
  return args;
}

function copyAdapter(sourceName, destination, options) {
  const source = path.join(packageRoot, sourceName);
  if (!fs.existsSync(source)) throw new Error(`adaptador ausente: ${sourceName}`);
  if (fs.existsSync(destination) && !options.force) {
    throw new Error(`o destino já existe: ${destination}. Use --force para atualizar.`);
  }
  if (options.whatIf) {
    console.log(`Simulação: ${source} -> ${destination}`);
    return;
  }
  fs.rmSync(destination, { recursive: true, force: true });
  fs.mkdirSync(path.dirname(destination), { recursive: true });
  fs.cpSync(source, destination, { recursive: true });
  console.log(`Instalado: ${sourceName} -> ${destination}`);
}

function install(options) {
  const projectRoot = path.resolve(options.projectPath);
  if (!fs.existsSync(projectRoot) || !fs.statSync(projectRoot).isDirectory()) {
    throw new Error(`projeto de destino não encontrado: ${projectRoot}`);
  }
  if (!['codex', 'claude', 'both'].includes(options.target)) {
    throw new Error('--target deve ser codex, claude ou both');
  }
  if (options.target === 'codex' || options.target === 'both') {
    copyAdapter('codex/skills/framework-projeto', path.join(projectRoot, '.agents', 'skills', 'framework-projeto'), options);
  }
  if (options.target === 'claude' || options.target === 'both') {
    copyAdapter('claude', path.join(projectRoot, '.claude', 'plugins', 'framework-projeto'), options);
  }
}

function printHelp() {
  console.log(`FlowCraft — framework de projeto assistido por IA

Uso:
  npx @ea-systems/flowcraft install [opções]

Opções:
  --target codex|claude|both  Adaptador a instalar (padrão: both)
  --project-path <pasta>     Projeto de destino (padrão: pasta atual)
  --force                    Atualiza uma instalação existente
  --what-if                  Simula sem alterar arquivos
  --version                  Mostra a versão
  --help                     Mostra esta ajuda`);
}

try {
  const options = parseArgs(process.argv.slice(2));
  if (options.command === 'version') console.log(require(path.join(packageRoot, 'package.json')).version);
  else if (options.command === 'install') install(options);
  else printHelp();
} catch (error) {
  fail(error.message);
}
