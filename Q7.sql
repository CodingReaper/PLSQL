
require("dotenv").config();

const BASE_URL = process.env.EPM_BASE_URL;
const USERNAME = process.env.EPM_USERNAME;
const PASSWORD = process.env.EPM_PASSWORD;

async function connectToEPM() {
    try {
        // Validate configuration
        if (!BASE_URL || !USERNAME || !PASSWORD) {
            throw new Error("Missing EPM configuration in .env");
        }

        // Construct Basic Authentication credentials
        const credentials = Buffer
            .from(`${USERNAME}:${PASSWORD}`)
            .toString("base64");

        // EPM API connectivity/version endpoint
        const url = `${BASE_URL.replace(/\/+$/, "")}/HyperionPlanning/rest/`;

        console.log("Connecting to Oracle EPM...");

        // Send REST API request
        const response = await fetch(url, {
            method: "GET",
            headers: {
                "Authorization": `Basic ${credentials}`,
                "Accept": "application/json"
            },
            signal: AbortSignal.timeout(30000)
        });

        const responseBody = await response.text();

        if (!response.ok) {
            console.error(`HTTP Status: ${response.status}`);
            console.error("EPM Response:", responseBody);
            return;
        }

        console.log("Successfully connected to Oracle EPM!");
        console.log("HTTP Status:", response.status);

        // Display the API response
        try {
            console.log(
                "Response:",
                JSON.stringify(JSON.parse(responseBody), null, 2)
            );
        } catch {
            console.log("Response:", responseBody);
        }

    } catch (error) {
        console.error("EPM Connection Failed:", error.message);
    }
}

connectToEPM();


async function getApplications() {
    const credentials = Buffer
        .from(`${USERNAME}:${PASSWORD}`)
        .toString("base64");

    const url = `${BASE_URL.replace(/\/+$/, "")}/HyperionPlanning/rest/v3/applications`;

    const response = await fetch(url, {
        method: "GET",
        headers: {
            Authorization: `Basic ${credentials}`,
            Accept: "application/json"
        }
    });

    const data = await response.json();

    if (!response.ok) {
        throw new Error(JSON.stringify(data));
    }

    console.log("EPM Applications:");
    console.log(JSON.stringify(data, null, 2));
}

getApplications().catch(console.error);
