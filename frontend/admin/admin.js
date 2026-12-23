import { supabase } from "../js/config/supabase.js";
import { getCurrentUser, isAdmin, onAuthChange } from "../js/core/auth.js";

const groups = [
    ["CATÁLOGO", [
        ["card_games", "Juegos", "Juegos disponibles en el simulador."],
        ["game_modes", "Modos de juego", "Modos asociados a cada juego."],
        ["game_mode_versions", "Versiones de modos", "Reglas y versiones de cada modo."],
        ["card_definitions", "Cartas", "Definiciones y propiedades de las cartas."],
        ["mode_card_sets", "Colecciones de cartas", "Cartas y cantidades de cada versión."],
        ["card_effects", "Efectos de cartas", "Efectos asociados a las cartas."],
        ["card_effect_chains", "Cadenas de efectos", "Secuencias de efectos de las cartas."]
    ]],
    ["PARTIDAS", [
        ["game_sessions", "Partidas", "Sesiones y estado de las partidas."],
        ["game_players", "Jugadores en partidas", "Participantes de cada sesión."],
        ["card_instances", "Cartas en partidas", "Instancias de cartas y su ubicación."],
        ["game_public_state", "Estado público", "Estado público de cada partida."],
        ["player_game_state", "Estado de jugadores", "Estado privado de los participantes."],
        ["game_actions", "Acciones", "Acciones registradas en las partidas."],
        ["game_effects", "Efectos en partidas", "Ejecución de efectos durante las partidas."]
    ]],
    ["CUENTAS", [
        ["profiles", "Perfiles", "Perfiles de los usuarios registrados."],
        ["app_admins", "Administradores", "Usuarios con acceso administrativo."]
    ]]
];

const choices = {
    "game_sessions.status": ["waiting", "active", "finished", "cancelled"],
    "game_players.status": ["active", "disconnected", "left", "eliminated"],
    "card_instances.zone": ["deck", "hand", "table", "discard", "exile"],
    "card_effects.trigger_type": ["on_play", "on_draw", "on_discard", "passive", "on_turn_start", "on_turn_end"],
    "card_effect_chains.execution_mode": ["sequential", "parallel"],
    "game_effects.status": ["pending", "resolving", "resolved", "cancelled"]
};

const element = (id) => document.getElementById(id);
const tables = new Map(groups.flatMap(([, items]) => items.map(([name, title, description]) => [name, { title, description }])));
const pageSize = 25;
let schema = {};
let currentTable;
let currentPage = 0;
let editingRow = null;
let requestNumber = 0;

function showMessage(text, success = false) {
    const message = element("message");
    message.textContent = text;
    message.classList.toggle("success", success);
    message.hidden = !text;
}

function displayValue(value) {
    if (value === null || value === undefined) return "—";
    if (typeof value === "object") return JSON.stringify(value);
    if (typeof value === "boolean") return value ? "Sí" : "No";
    return String(value);
}

function renderNavigation() {
    const navigation = element("table-navigation");
    navigation.replaceChildren();
    for (const [heading, items] of groups) {
        const label = document.createElement("p");
        label.className = "nav-group";
        label.textContent = heading;
        navigation.append(label);
        for (const [name, title] of items) {
            if (!schema[name]) continue;
            const button = document.createElement("button");
            button.type = "button";
            button.className = `nav-link${name === currentTable ? " active" : ""}`;
            button.textContent = title;
            if (name === currentTable) button.setAttribute("aria-current", "page");
            button.addEventListener("click", () => { window.location.hash = name; });
            navigation.append(button);
        }
    }
}

async function loadRows() {
    const table = currentTable;
    const page = currentPage;
    const request = ++requestNumber;
    const container = element("table-container");
    container.replaceChildren();
    container.textContent = "Cargando registros...";
    element("previous-button").disabled = true;
    element("next-button").disabled = true;
    element("page-status").textContent = "";
    const primaryKey = schema[table].find((column) => column.primary_key);
    let query = supabase.from(table).select("*", { count: "exact" });
    if (primaryKey) query = query.order(primaryKey.name);
    const { data, error, count } = await query.range(page * pageSize, (page + 1) * pageSize - 1);
    if (request !== requestNumber) return;
    container.replaceChildren();
    if (error) {
        container.textContent = "No se pudieron cargar los registros.";
        showMessage(error.message);
        return;
    }
    if (!data.length && page > 0) {
        currentPage--;
        return loadRows();
    }
    element("page-status").textContent = `${count ?? data.length} registros · Página ${page + 1}`;
    element("previous-button").disabled = page === 0;
    element("next-button").disabled = count === null ? data.length < pageSize : (page + 1) * pageSize >= count;
    if (!data.length) {
        const empty = document.createElement("p");
        empty.className = "empty";
        empty.textContent = "No hay registros en esta tabla.";
        container.append(empty);
        return;
    }
    const visibleColumns = schema[table].slice(0, 5);
    const grid = document.createElement("table");
    const head = grid.createTHead().insertRow();
    for (const column of visibleColumns) {
        const cell = document.createElement("th");
        cell.scope = "col";
        cell.textContent = column.name.replaceAll("_", " ");
        head.append(cell);
    }
    const actionHeading = document.createElement("th");
    actionHeading.scope = "col";
    actionHeading.textContent = "Acciones";
    head.append(actionHeading);
    const body = grid.createTBody();
    for (const row of data) {
        const line = body.insertRow();
        for (const column of visibleColumns) {
            const cell = line.insertCell();
            cell.textContent = displayValue(row[column.name]);
            cell.title = cell.textContent;
        }
        const actions = line.insertCell();
        actions.className = "actions";
        const edit = document.createElement("button");
        edit.type = "button";
        edit.textContent = "Editar";
        edit.addEventListener("click", () => openEditor(row));
        const remove = document.createElement("button");
        remove.type = "button";
        remove.className = "delete";
        remove.textContent = "Eliminar";
        remove.addEventListener("click", () => deleteRow(row));
        actions.append(edit, remove);
    }
    container.append(grid);
}

function selectTable() {
    const requested = decodeURIComponent(window.location.hash.slice(1));
    currentTable = tables.has(requested) && schema[requested] ? requested : "card_games";
    if (!schema[currentTable]) currentTable = Object.keys(schema).find((name) => tables.has(name));
    if (!currentTable) throw new Error("No hay tablas disponibles para administrar.");
    currentPage = 0;
    element("table-title").textContent = tables.get(currentTable).title;
    element("table-description").textContent = tables.get(currentTable).description;
    element("table-code").textContent = currentTable;
    showMessage("");
    renderNavigation();
    loadRows();
}

function openEditor(row = null) {
    editingRow = row;
    element("editor-title").textContent = row ? "Editar registro" : "Nuevo registro";
    element("editor-table").textContent = tables.get(currentTable).title.toUpperCase();
    element("form-message").hidden = true;
    const fields = element("fields");
    fields.replaceChildren();
    for (const column of schema[currentTable]) {
        const wrapper = document.createElement("div");
        const label = document.createElement("label");
        label.htmlFor = `field-${column.name}`;
        label.textContent = column.name.replaceAll("_", " ");
        const values = choices[`${currentTable}.${column.name}`];
        let input;
        if (column.type === "boolean" || values) {
            input = document.createElement("select");
            const options = column.type === "boolean" ? [["true", "Sí"], ["false", "No"]] : values.map((value) => [value, value]);
            for (const [value, text] of options) input.add(new Option(text, value));
        } else if (column.type === "jsonb" || column.type === "json" || column.name === "description") {
            input = document.createElement("textarea");
            wrapper.className = "field wide";
        } else {
            input = document.createElement("input");
            input.type = ["integer", "smallint", "bigint", "numeric", "real", "double precision"].includes(column.type) ? "number" : "text";
            if (["numeric", "real", "double precision"].includes(column.type)) input.step = "any";
        }
        wrapper.classList.add("field");
        input.id = `field-${column.name}`;
        input.name = column.name;
        if (row && row[column.name] !== null) input.value = typeof row[column.name] === "object" ? JSON.stringify(row[column.name], null, 2) : String(row[column.name]);
        const locked = Boolean(row && column.primary_key);
        let mode;
        if (!locked && (column.nullable || (!row && column.has_default))) {
            mode = document.createElement("select");
            mode.id = `mode-${column.name}`;
            mode.setAttribute("aria-label", `Tipo de valor de ${column.name}`);
            mode.className = "field-mode";
            mode.add(new Option("Valor", "value"));
            if (column.nullable) mode.add(new Option("NULL", "null"));
            if (!row && column.has_default) mode.add(new Option("Predeterminado", "default"));
            mode.value = row ? (row[column.name] === null ? "null" : "value") : (column.has_default ? "default" : "null");
            const updateInput = () => {
                input.disabled = mode.value !== "value";
                input.required = mode.value === "value" && column.type !== "text";
            };
            mode.addEventListener("change", updateInput);
            updateInput();
        } else {
            input.disabled = locked;
            input.required = !locked && column.type !== "text";
        }
        const hint = document.createElement("small");
        hint.textContent = [column.type, column.primary_key ? "clave primaria" : "", column.nullable ? "opcional" : "obligatorio", column.has_default ? "valor predeterminado disponible" : ""].filter(Boolean).join(" · ");
        wrapper.append(label);
        if (mode) wrapper.append(mode);
        wrapper.append(input, hint);
        fields.append(wrapper);
    }
    element("editor").showModal();
}

function rowFilter(query, row, table) {
    const keys = schema[table].filter((column) => column.primary_key);
    if (!keys.length) throw new Error("La tabla no tiene una clave primaria.");
    for (const key of keys) query = query.eq(key.name, row[key.name]);
    return query;
}

async function deleteRow(row) {
    const table = currentTable;
    if (!window.confirm("¿Eliminar este registro? Esta acción puede afectar a registros relacionados y no se puede deshacer.")) return;
    try {
        const { error } = await rowFilter(supabase.from(table).delete(), row, table).select().single();
        if (error) throw error;
        if (table === currentTable) {
            showMessage("Registro eliminado.", true);
            await loadRows();
        }
    } catch (error) {
        showMessage(`No se pudo eliminar: ${error.message}`);
    }
}

element("editor-form").addEventListener("submit", async (event) => {
    event.preventDefault();
    const table = currentTable;
    const payload = {};
    const formMessage = element("form-message");
    const saveButton = element("save-button");
    formMessage.hidden = true;
    try {
        for (const column of schema[table]) {
            if (editingRow && column.primary_key) continue;
            const input = document.getElementById(`field-${column.name}`);
            const mode = document.getElementById(`mode-${column.name}`)?.value || "value";
            if (mode === "default") continue;
            if (mode === "null") { payload[column.name] = null; continue; }
            const value = input.value;
            if (value === "") {
                if (column.type === "text") { payload[column.name] = ""; continue; }
                throw new Error(`El campo ${column.name} es obligatorio.`);
            }
            if (column.type === "jsonb" || column.type === "json") {
                try { payload[column.name] = JSON.parse(value); }
                catch { throw new Error(`El campo ${column.name} debe contener JSON válido.`); }
            } else if (column.type === "boolean") payload[column.name] = value === "true";
            else if (["smallint", "integer", "real", "double precision"].includes(column.type)) payload[column.name] = Number(value);
            else payload[column.name] = value;
        }
        saveButton.disabled = true;
        let query = editingRow ? rowFilter(supabase.from(table).update(payload), editingRow, table) : supabase.from(table).insert(payload);
        const { error } = await query.select().single();
        if (error) throw error;
        element("editor").close();
        showMessage("Registro guardado.", true);
        await loadRows();
    } catch (error) {
        formMessage.textContent = `No se pudo guardar: ${error.message}`;
        formMessage.hidden = false;
    } finally {
        saveButton.disabled = false;
    }
});

element("new-button").addEventListener("click", () => openEditor());
element("close-editor").addEventListener("click", () => element("editor").close());
element("cancel-button").addEventListener("click", () => element("editor").close());
element("refresh-button").addEventListener("click", () => { showMessage(""); loadRows(); });
element("previous-button").addEventListener("click", () => { if (currentPage > 0) { currentPage--; loadRows(); } });
element("next-button").addEventListener("click", () => { currentPage++; loadRows(); });
window.addEventListener("hashchange", selectTable);
onAuthChange((event) => { if (event === "SIGNED_OUT") window.location.href = "../login.html"; });

try {
    const user = await getCurrentUser();
    if (!user) window.location.href = "../login.html";
    else if (!await isAdmin()) window.location.href = "../lobby.html";
    else {
        const { data, error } = await supabase.rpc("admin_table_schema");
        if (error) throw error;
        schema = data || {};
        selectTable();
        element("auth-message").hidden = true;
        element("admin-content").hidden = false;
    }
} catch (error) {
    console.error("No se pudo iniciar el panel:", error);
    element("auth-message").textContent = `No se pudo iniciar el panel: ${error.message}`;
}