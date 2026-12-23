
import { login, getCurrentUser } from "../core/auth.js";

const form = document.getElementById("login-form");
const message = document.getElementById("login-message");
const submitButton = document.getElementById("login-submit");

try {
    const currentUser = await getCurrentUser();

    if (currentUser) {
        window.location.href = "./lobby.html";
    } else {
        message.textContent = "";
        submitButton.disabled = false;
    }
} catch (error) {
    console.error("No se pudo comprobar la sesión:", error);
    message.textContent = "No se pudo comprobar la sesión. Comprueba tu conexión y recarga la página.";
}

// Manejar formulario
form.addEventListener("submit", async (event) => {
    event.preventDefault();

    if (submitButton.disabled) {
        return;
    }

    const email = document.getElementById("email").value.trim();
    const password = document.getElementById("password").value;

    submitButton.disabled = true;
    message.textContent = "Iniciando sesión...";

    try {
        await login(email, password);

        message.textContent = "¡Bienvenido!";

        window.location.href = "./lobby.html";

    } catch (error) {
        console.error(error);

        message.textContent =
            "No se pudo iniciar sesión. Verifica tus credenciales y tu conexión.";
        submitButton.disabled = false;
    }
});
