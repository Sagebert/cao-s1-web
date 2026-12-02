import { createHash } from "node:crypto";
import { cp, readFile, writeFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import { build } from "esbuild";

const file = (relative: string) =>
  fileURLToPath(new URL(relative, import.meta.url));
await build({
  entryPoints: [file("../src/main.tsx")],
  outfile: file("../dist/assets/main.js"),
  tsconfig: file("../tsconfig.json"),
  bundle: true,
  minify: true,
  external: ["/concierto.webp"],
  loader: { ".woff2": "file", ".woff": "file" },
  define: { "process.env.NODE_ENV": '"production"' },
});
// Una URL nueva evita reutilizar el JavaScript o CSS de una entrega anterior.
const [javascript, stylesheet, template] = await Promise.all([
  readFile(file("../dist/assets/main.js")),
  readFile(file("../dist/assets/main.css")),
  readFile(file("../index.html"), "utf8"),
]);
const version = createHash("sha256")
  .update(javascript)
  .update(stylesheet)
  .digest("hex")
  .slice(0, 16);
await writeFile(
  file("../dist/index.html"),
  template
    .replace('/assets/main.js"', `/assets/main.js?v=${version}"`)
    .replace('/assets/main.css"', `/assets/main.css?v=${version}"`),
);

await cp(file("../public/"), file("../dist/"), { recursive: true });
