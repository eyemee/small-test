// Parses every browser script with an engine that lacks RegExp lookbehind
// (ES2017 grammar), mirroring Safari < 16.4. A failure here means the file
// would be silently dropped on those devices.
const espree = require('espree');
const fs = require('fs');
const path = require('path');

const dir = path.join(__dirname, '..', 'public', 'js');
let failed = 0;
for (const f of fs.readdirSync(dir).filter((f) => f.endsWith('.js'))) {
  try {
    espree.parse(fs.readFileSync(path.join(dir, f), 'utf8'), { ecmaVersion: 2017 });
    console.log(`  ✓ ${f}`);
  } catch (e) {
    failed++;
    console.log(`  ✗ ${f}: ${e.message} (line ${e.lineNumber})`);
  }
}
process.exit(failed ? 1 : 0);
