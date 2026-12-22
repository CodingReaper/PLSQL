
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
