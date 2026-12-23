import { isAdmin, onAuthChange, requireAuth } from "../core/auth.js";

const content = document.getElementById("admin-content");
const message = document.getElementById("admin-message");

onAuthChange((event) => {
    if (event === "SIGNED_OUT") {
        content.hidden = true;
        window.location.href = "./login.html";
    }
});

try {
    const user = await requireAuth();

    if (user) {
        if (await isAdmin()) {
            message.textContent = "";
            content.hidden = false;
        } else {
            window.location.href = "./lobby.html";
        }
    }
} catch (error) {
    console.error("No se pudieron comprobar los permisos:", error);
    message.textContent = "No se pudieron comprobar los permisos. Comprueba tu conexión y recarga la página.";
}
