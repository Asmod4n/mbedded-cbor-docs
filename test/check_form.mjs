import { readFileSync } from "node:fs";
import { createRequire } from "node:module";

const require = createRequire(import.meta.url);
const Ajv2020 = require("ajv/dist/2020").default;
const schema = JSON.parse(readFileSync(process.argv[2], "utf8"));
const docs = JSON.parse(readFileSync(process.argv[3], "utf8"));
const ajv = new Ajv2020({ allErrors: true });
const whole = ajv.compile(schema);
const block = ajv.getSchema("#/$defs/block");
let wrong = 0;
for (const b of docs.blocks ?? []) {
  if (block(b)) continue;
  wrong++;
  const reasons = [...new Set(block.errors.filter(e => e.keyword !== "if").map(e => `${e.instancePath.slice(1)} ${e.message}`))];
  console.error(`${b.file}:${b.line}: ${b.kind} ${b.scope}::${b.name}:${b.form}: ${reasons.join("; ")}`);
}
if (!whole(docs) && wrong === 0) {
  wrong++;
  console.error(`docs.json: ${whole.errors.map(e => `${e.instancePath} ${e.message}`).join("; ")}`);
}
console.log(`doc comments: ${docs.blocks?.length ?? 0} checked, ${wrong} not in the form of ${process.argv[2].split("/").pop()}`);
process.exit(wrong ? 1 : 0);
