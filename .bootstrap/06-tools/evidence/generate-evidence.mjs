#!/usr/bin/env node

// Deterministic gate evidence for SWEAI Builder.
//
// Engineering evidence must be derived from an execution, never asserted from
// memory. This tool runs the declared gates, records what actually happened,
// and stamps the result with the commit it describes.
//
// Design constraints, in priority order:
//
// 1. Zero dependencies. Node built-ins only. The consuming product mounts
//    SWEAI Builder as a Git submodule with no install step, so anything that
//    needs `npm install` cannot run from here.
// 2. Fail closed. A missing gate list, a gate naming a script that does not
//    exist, or a missing commit is an error, never a silent PASS.
// 3. Run every gate. A short-circuit on the first failure hides the rest, and
//    a partial picture is what produces inaccurate evidence.
// 4. Never publish raw gate output. A secret scanner prints the secret it
//    found; the rendered report is published verbatim to a pull request.
//
// Usage:
//   generate-evidence.mjs run    [--cwd DIR] [--output FILE] [--markdown FILE] [--gate NAME]...
//   generate-evidence.mjs verify [--cwd DIR] [--input FILE]
//
// `run` executes the gates and writes the evidence file. `verify` refuses an
// evidence file that does not describe the current head of a clean worktree,
// which is the guard to run before publishing anything.

import { spawnSync } from 'node:child_process';
import { existsSync, readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import process from 'node:process';

const SCHEMA = 'sweai-builder/evidence@1';
const MARKER = '<!-- sweai-builder-evidence -->';
const DEFAULT_EVIDENCE_FILE = 'evidence.json';
const FAILURE_OUTPUT_LINES = 40;
const MAX_BUFFER_BYTES = 16 * 1024 * 1024;
const NPM = process.platform === 'win32' ? 'npm.cmd' : 'npm';

const USAGE = `Usage:
  generate-evidence.mjs run    [--cwd DIR] [--output FILE] [--markdown FILE] [--gate NAME]...
  generate-evidence.mjs verify [--cwd DIR] [--input FILE]

run     Execute the declared gates and write evidence describing the current commit.
verify  Reject evidence that does not describe the current head of a clean worktree.

Gates are declared in package.json as a list of npm script names:

  { "sweai": { "gates": ["typecheck", "lint", "test:coverage", "build"] } }

--gate overrides that list. Every named gate must exist in package.json scripts.`;

function fail(message) {
  process.stderr.write(`${message}\n`);
  process.exit(1);
}

function parseArguments(argv) {
  const options = { command: argv[0], cwd: '.', gates: [] };
  const flags = {
    '--cwd': 'cwd',
    '--output': 'output',
    '--markdown': 'markdown',
    '--input': 'input',
  };

  for (let index = 1; index < argv.length; index += 1) {
    const flag = argv[index];
    const value = argv[index + 1];

    if (flag === '--gate') {
      if (!value) fail('--gate requires a script name.');
      options.gates.push(value);
      index += 1;
    } else if (flags[flag]) {
      if (!value) fail(`${flag} requires a value.`);
      options[flags[flag]] = value;
      index += 1;
    } else {
      fail(`Unknown argument: ${flag}\n\n${USAGE}`);
    }
  }

  return options;
}

function git(cwd, args) {
  const result = spawnSync('git', args, { cwd, encoding: 'utf8', shell: false });
  if (result.error || result.status !== 0) return null;
  return result.stdout.trim();
}

// Evidence that cannot name the commit it describes is worthless, so an
// unreadable repository is an error rather than a field left blank.
function readRepositoryState(cwd) {
  const commit = git(cwd, ['rev-parse', 'HEAD']);
  if (!commit) {
    fail(`Not a Git repository with a commit: ${resolve(cwd)}`);
  }

  const status = git(cwd, ['status', '--porcelain']);
  if (status === null) {
    fail('Unable to read worktree status.');
  }

  return {
    commit,
    branch: git(cwd, ['rev-parse', '--abbrev-ref', 'HEAD']) ?? 'HEAD',
    worktreeClean: status === '',
  };
}

function readGateDeclaration(cwd, overrides) {
  const manifestPath = resolve(cwd, 'package.json');
  if (!existsSync(manifestPath)) {
    fail(`No package.json found at ${manifestPath}.`);
  }

  let manifest;
  try {
    manifest = JSON.parse(readFileSync(manifestPath, 'utf8'));
  } catch (error) {
    fail(`package.json is not valid JSON: ${error.message}`);
  }

  const scripts = manifest.scripts ?? {};
  const declared = overrides.length > 0 ? overrides : (manifest.sweai?.gates ?? []);

  if (!Array.isArray(declared) || declared.length === 0) {
    fail(
      'No gates declared. Add "sweai": { "gates": [...] } to package.json or pass --gate.\n' +
        'Refusing to report a result for zero gates.',
    );
  }

  // A gate that names a missing script cannot inspect its intended scope.
  const missing = declared.filter((gate) => typeof scripts[gate] !== 'string');
  if (missing.length > 0) {
    fail(
      `These gates name npm scripts that do not exist: ${missing.join(', ')}.\n` +
        'Fix the declaration or the scripts; a gate that cannot run is not a passing gate.',
    );
  }

  return declared;
}

function tail(text, lines) {
  const all = String(text ?? '')
    .split('\n')
    .filter((line) => line.trim() !== '');
  const kept = all.slice(-lines);
  return {
    truncated: all.length > kept.length,
    lines: kept,
  };
}

function runGate(cwd, id) {
  const startedAt = Date.now();
  const result = spawnSync(NPM, ['run', id], {
    cwd,
    encoding: 'utf8',
    shell: false,
    maxBuffer: MAX_BUFFER_BYTES,
  });
  const durationMs = Date.now() - startedAt;

  // A gate that could not be executed is a failure, not an absent result.
  if (result.error) {
    return {
      id,
      command: `npm run ${id}`,
      result: 'FAIL',
      exitCode: null,
      durationMs,
      failure: { truncated: false, lines: [`Could not execute: ${result.error.message}`] },
    };
  }

  const passed = result.status === 0;
  return {
    id,
    command: `npm run ${id}`,
    result: passed ? 'PASS' : 'FAIL',
    exitCode: result.status,
    durationMs,
    // Output is retained only for failures, and only locally. Publishing it
    // would republish whatever a secret scanner just printed.
    ...(passed
      ? {}
      : { failure: tail(`${result.stdout ?? ''}\n${result.stderr ?? ''}`, FAILURE_OUTPUT_LINES) }),
  };
}

function renderMarkdown(evidence) {
  const seconds = (ms) => `${(ms / 1000).toFixed(1)} s`;
  const rows = evidence.gates
    .map((gate) => `| \`${gate.id}\` | ${gate.result} | ${seconds(gate.durationMs)} |`)
    .join('\n');

  const lines = [
    MARKER,
    '## Gate evidence',
    '',
    `- **Result:** \`${evidence.result}\``,
    `- **Commit:** \`${evidence.commit}\``,
    `- **Branch:** \`${evidence.branch}\``,
    `- **Generated:** ${evidence.generatedAt}`,
    `- **Worktree clean at generation:** ${evidence.worktreeClean ? 'yes' : 'no'}`,
    '',
    '| Gate | Result | Duration |',
    '| --- | --- | --- |',
    rows,
    '',
    `Generated from an actual execution of ${evidence.gates.length} declared gate(s) by \`06-tools/evidence/generate-evidence.mjs\`.`,
  ];

  if (evidence.result === 'FAIL') {
    lines.push(
      '',
      'Gate output is deliberately not published here: a secret scanner reports the secret it found. Read the local evidence file for the captured tail.',
    );
  }

  if (!evidence.worktreeClean) {
    lines.push(
      '',
      '**This evidence was generated from a dirty worktree and does not describe the commit alone.**',
    );
  }

  return `${lines.join('\n')}\n`;
}

function commandRun(options) {
  const cwd = resolve(options.cwd);
  const repository = readRepositoryState(cwd);
  const gates = readGateDeclaration(cwd, options.gates);

  process.stderr.write(`Running ${gates.length} gate(s) at ${repository.commit.slice(0, 7)}\n`);

  // Every gate runs. Stopping at the first failure is what produces evidence
  // that reports one problem and hides three.
  const results = gates.map((id) => {
    const gate = runGate(cwd, id);
    process.stderr.write(`  ${gate.result === 'PASS' ? 'PASS' : 'FAIL'}  ${id}\n`);
    return gate;
  });

  const evidence = {
    schema: SCHEMA,
    generatedAt: new Date().toISOString(),
    commit: repository.commit,
    branch: repository.branch,
    worktreeClean: repository.worktreeClean,
    result: results.every((gate) => gate.result === 'PASS') ? 'PASS' : 'FAIL',
    gates: results,
  };

  const outputPath = resolve(cwd, options.output ?? DEFAULT_EVIDENCE_FILE);
  mkdirSync(dirname(outputPath), { recursive: true });
  writeFileSync(outputPath, `${JSON.stringify(evidence, null, 2)}\n`);
  process.stderr.write(`Evidence written to ${outputPath}\n`);

  const markdown = renderMarkdown(evidence);
  if (options.markdown) {
    const markdownPath = resolve(cwd, options.markdown);
    mkdirSync(dirname(markdownPath), { recursive: true });
    writeFileSync(markdownPath, markdown);
    process.stderr.write(`Report written to ${markdownPath}\n`);
  } else {
    process.stdout.write(markdown);
  }

  process.exit(evidence.result === 'PASS' ? 0 : 1);
}

function commandVerify(options) {
  const cwd = resolve(options.cwd);
  const inputPath = resolve(cwd, options.input ?? DEFAULT_EVIDENCE_FILE);

  if (!existsSync(inputPath)) {
    fail(`No evidence file at ${inputPath}. Run \`generate-evidence.mjs run\` first.`);
  }

  let evidence;
  try {
    evidence = JSON.parse(readFileSync(inputPath, 'utf8'));
  } catch (error) {
    fail(`Evidence file is not valid JSON: ${error.message}`);
  }

  if (evidence.schema !== SCHEMA) {
    fail(`Unsupported evidence schema: ${evidence.schema ?? 'missing'}. Expected ${SCHEMA}.`);
  }

  const repository = readRepositoryState(cwd);

  // The whole point of the stamp: a report about an older commit must never be
  // presented as the current state.
  if (evidence.commit !== repository.commit) {
    fail(
      `Evidence describes ${evidence.commit.slice(0, 7)} but the current head is ${repository.commit.slice(0, 7)}.\n` +
        'Regenerate the evidence for this head.',
    );
  }

  if (!repository.worktreeClean) {
    fail('The worktree is dirty, so this evidence does not describe the commit alone.');
  }

  if (evidence.worktreeClean !== true) {
    fail('This evidence was generated from a dirty worktree and cannot be published.');
  }

  if (evidence.result !== 'PASS') {
    const failed = (evidence.gates ?? [])
      .filter((gate) => gate.result !== 'PASS')
      .map((gate) => gate.id);
    fail(
      `Evidence result is ${evidence.result}. Failing gates: ${failed.join(', ') || 'unknown'}.`,
    );
  }

  process.stdout.write(
    `Evidence verified for ${repository.commit} (${evidence.gates.length} gates PASS).\n`,
  );
}

const options = parseArguments(process.argv.slice(2));

if (options.command === 'run') {
  commandRun(options);
} else if (options.command === 'verify') {
  commandVerify(options);
} else {
  process.stderr.write(`${USAGE}\n`);
  process.exit(64);
}
