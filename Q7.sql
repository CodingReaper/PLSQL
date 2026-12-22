
import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";

import { registerApplicationTools } from "./tools/applicationTools.js";

const server = new McpServer({
    name: "oracle-pbcs-mcp",
    version: "1.0.0"
});

// Register PBCS tools
registerApplicationTools(server);

async function main() {

    const transport = new StdioServerTransport();

    await server.connect(transport);

    // Use stderr for logging.
    // stdout is reserved for MCP protocol messages.
    console.error("Oracle PBCS MCP Server is running.");
}

main().catch((error) => {
    console.error("MCP Server startup failed:", error);
    process.exit(1);
});
