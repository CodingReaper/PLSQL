
const BASE_URL = process.env.EPM_BASE_URL?.replace(/\/+$/, "");
const USERNAME = process.env.EPM_USERNAME;
const PASSWORD = process.env.EPM_PASSWORD;

if (!BASE_URL || !USERNAME || !PASSWORD) {
    throw new Error("Missing EPM environment configuration");
}

const authHeader =
    "Basic " +
    Buffer.from(`${USERNAME}:${PASSWORD}`).toString("base64");

export async function epmRequest(endpoint, options = {}) {

    const url = `${BASE_URL}${endpoint}`;

    const response = await fetch(url, {
        ...options,
        headers: {
            Authorization: authHeader,
            Accept: "application/json",
            ...options.headers
        },
        signal: AbortSignal.timeout(60000)
    });

    const responseText = await response.text();

    let data;

    try {
        data = responseText ? JSON.parse(responseText) : null;
    } catch {
        data = responseText;
    }

    if (!response.ok) {
        throw new Error(
            `EPM API Error ${response.status}: ${
                typeof data === "string"
                    ? data
                    : JSON.stringify(data)
            }`
        );
    }

    return data;
}



import { epmRequest } from "../epmClient.js";

export function registerApplicationTools(server) {

    // Tool 1: Get EPM API versions
    server.tool(
        "get_api_version",
        "Check Oracle EPM REST API connectivity and retrieve supported API versions.",
        {},
        async () => {
            try {
                const result = await epmRequest(
                    "/HyperionPlanning/rest/"
                );

                return {
                    content: [{
                        type: "text",
                        text: JSON.stringify(result, null, 2)
                    }]
                };

            } catch (error) {
                return {
                    isError: true,
                    content: [{
                        type: "text",
                        text: error.message
                    }]
                };
            }
        }
    );

    // Tool 2: List Planning applications
    server.tool(
        "list_applications",
        "Retrieve all applications available in Oracle EPM Planning.",
        {},
        async () => {
            try {
                const result = await epmRequest(
                    "/HyperionPlanning/rest/v3/applications"
                );

                return {
                    content: [{
                        type: "text",
                        text: JSON.stringify(result, null, 2)
                    }]
                };

            } catch (error) {
                return {
                    isError: true,
                    content: [{
                        type: "text",
                        text: error.message
                    }]
                };
            }
        }
    );
}
