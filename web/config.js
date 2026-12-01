// Set this to the exact HTTPS URL returned by the backend host after deployment.
export const API_BASE_URL = location.hostname === "localhost" || location.hostname === "127.0.0.1"
  ? location.origin
  : "https://jobtool1.vercel.app";
