
import { supabase } from "../config/supabase.js";

// Iniciar sesión
export async function login(email, password) {
    const { data, error } = await supabase.auth.signInWithPassword({
        email,
        password
    });

    if (error) {
        throw error;
    }

    return data;
}

// Cerrar sesión
export async function logout() {
    const { error } = await supabase.auth.signOut();

    if (error) {
        throw error;
    }
}

// Obtener usuario actual
export async function getCurrentUser() {
    const { data, error } = await supabase.auth.getUser();

    if (error) {
        if (error.name === "AuthSessionMissingError") {
            return null;
        }

        throw error;
    }

    return data.user;
}

// Comprobar si existe una sesión
export async function requireAuth() {
    const user = await getCurrentUser();

    if (!user) {
        window.location.href = "./login.html";
        return null;
    }

    return user;
}

// Escuchar cambios de autenticación
export function onAuthChange(callback) {
    return supabase.auth.onAuthStateChange(callback);
}

// Comprobar si el usuario actual es administrador de la aplicación
export async function isAdmin() {
    const { data, error } = await supabase.rpc("is_app_admin");

    if (error) {
        console.error(error);
        return false;
    }

    return data === true;
}