const shell = document.querySelector("[data-shell]");
const toggle = document.querySelector("[data-sidebar-toggle]");
const narrow = matchMedia("(max-width: 900px)");
if (shell && toggle) {
    function syncMenu() {
        const expanded = narrow.matches ? shell.classList.contains("menu-open") : !shell.classList.contains("menu-compact");
        toggle.setAttribute("aria-expanded", String(expanded));
    }
    toggle.addEventListener("click", () => {
        shell.classList.toggle(narrow.matches ? "menu-open" : "menu-compact");
        syncMenu();
    });
    function closeMenu() {
        shell.classList.remove("menu-open");
        syncMenu();
    }
    document.querySelector("[data-sidebar-close]").addEventListener("click", closeMenu);
    document.addEventListener("keydown", event => {
        if (event.key === "Escape" && shell.classList.contains("menu-open")) {
            closeMenu();
            toggle.focus();
        }
    });
    narrow.addEventListener("change", closeMenu);
    syncMenu();
}


// Keep the submitter enabled so its name/value (for example saveDraft) is posted.
document.addEventListener("submit", event => {
    const form = event.target;
    if (event.defaultPrevented || form.method !== "post") return;
    const prompt = event.submitter?.dataset.confirm || form.dataset.confirm;
    if (form.dataset.sending || (prompt && !window.confirm(prompt))) {
        event.preventDefault();
        return;
    }
    form.dataset.sending = "true";
    form.setAttribute("aria-busy", "true");
    queueMicrotask(() => {
        if (event.defaultPrevented) clearSending(form);
    });
});

function clearSending(form) {
    delete form.dataset.sending;
    form.removeAttribute("aria-busy");
}

window.addEventListener("pageshow", () => {
    document.querySelectorAll("form[data-sending]").forEach(clearSending);
});
