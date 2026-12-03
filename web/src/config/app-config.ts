import packageJson from "../../package.json";

const currentYear = new Date().getFullYear();

export const APP_CONFIG = {
  name: "No Quarter",
  version: packageJson.version,
  copyright: `Copyright (c) ${currentYear}, No Quarter.`,
  meta: {
    title: "No Quarter — Autonomous penetration testing console",
    description: "Console for an LLM-driven autonomous penetration testing system",
  },
};
