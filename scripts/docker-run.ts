import { spawnSync } from "node:child_process";
import { loadPorts } from "../nginx/ports.ts";

const envArgs = Object.entries(loadPorts()).flatMap(([name, port]) => [
  "--env",
  `${name}=${port}`,
]);
const result = spawnSync(
  "docker",
  ["run", "-d", "--name", "eya-web", "--network", "host", ...envArgs, "eya-web:local"],
  { stdio: "inherit" },
);
if (result.error) throw result.error;
process.exitCode = result.status ?? 1;
