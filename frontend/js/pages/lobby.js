import { isAdmin, logout, onAuthChange, requireAuth } from "../core/auth.js";

const content = document.getElementById("lobby-content");
const message = document.getElementById("lobby-message");
const logoutButton = document.getElementById("logout-button");

onAuthChange((event) => {
    if (event === "SIGNED_OUT") {
        window.location.href = "./login.html";
    }
});

try {
    const user = await requireAuth();

    if (user) {
        document.getElementById("user-email").textContent = user.email || "Usuario";
        message.textContent = "";
        content.hidden = false;
        logoutButton.hidden = false;
        document.getElementById("admin-link").hidden = !(await isAdmin());
    }
} catch (error) {
    console.error("No se pudo comprobar la sesión:", error);
    message.textContent = "No se pudo comprobar la sesión. Comprueba tu conexión y recarga la página.";
}

logoutButton.addEventListener("click", async () => {
    logoutButton.disabled = true;
    message.textContent = "Cerrando sesión...";

    try {
        await logout();
        window.location.href = "./login.html";
    } catch (error) {
        console.error("No se pudo cerrar la sesión:", error);
        message.textContent = "No se pudo cerrar la sesión. Inténtalo de nuevo.";
        logoutButton.disabled = false;
    }
});
