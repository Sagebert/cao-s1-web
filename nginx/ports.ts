const defaultPorts = {
  WEB_PORT: 8080,
  AUTH_PORT: 3001,
  EVENTS_PORT: 3002,
  ORDERS_PORT: 3003,
  TICKETS_PORT: 3005,
  CHECKIN_PORT: 3007,
};

export function loadPorts(): Record<string, string> {
  try {
    process.loadEnvFile(new URL("../.env", import.meta.url));
  } catch (error) {
    if ((error as NodeJS.ErrnoException).code !== "ENOENT") throw error;
  }

  const ports: Record<string, string> = {};
  for (const [name, fallback] of Object.entries(defaultPorts)) {
    const port = Number(process.env[name] ?? fallback);
    if (!Number.isInteger(port) || port < 1 || port > 65535) {
      throw new Error(`Puerto inválido para ${name}.`);
    }
    ports[name] = String(port);
  }
  return ports;
}
