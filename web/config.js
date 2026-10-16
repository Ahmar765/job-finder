// Set this to the URL printed by Render after the backend deployment.
export const API_BASE_URL = location.hostname === "localhost" || location.hostname === "127.0.0.1"
  ? location.origin
  : "https://jobs-tool-api.onrender.com";

export const firebaseConfig = {
  apiKey: "REMOVED_GOOGLE_API_KEY",
  authDomain: "jobs-tool.firebaseapp.com",
  projectId: "jobs-tool",
  storageBucket: "jobs-tool.firebasestorage.app",
  messagingSenderId: "294964555520",
  appId: "1:294964555520:web:bfac8030f53f5863808de5",
  measurementId: "G-GJXLTP0X3G"
};
