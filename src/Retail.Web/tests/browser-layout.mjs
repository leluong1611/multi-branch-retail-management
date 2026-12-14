import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { mkdtemp, readFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { setTimeout as delay } from "node:timers/promises";

const base = process.argv[2] ?? "http://127.0.0.1:5114";
assert.equal(new URL(base).hostname, "127.0.0.1", "Use the local demonstration website.");
const edge = process.env.RETAIL_EDGE ?? "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe";
const profile = await mkdtemp(join(tmpdir(), "retail-browser-"));
const browser = spawn(edge, [
    "--headless=new", "--disable-gpu", "--remote-debugging-port=0",
    "--no-first-run", "--no-default-browser-check", "--user-data-dir=" + profile, "about:blank"
], { stdio: "ignore", windowsHide: true });
let socket;

async function until(check) {
    for (let attempt = 0; attempt < 120; attempt++) {
        const value = await check();
        if (value) return value;
        await delay(100);
    }
    throw new Error("Browser readiness check timed out.");
}

try {
    const port = await until(async () => {
        try { return (await readFile(join(profile, "DevToolsActivePort"), "utf8")).split(/\r?\n/)[0]; }
        catch { return null; }
    });
    const tab = await fetch("http://127.0.0.1:" + port + "/json/new?about:blank", { method: "PUT" })
        .then(response => response.json());
    socket = new WebSocket(tab.webSocketDebuggerUrl);
    await new Promise((resolve, reject) => {
        socket.addEventListener("open", resolve, { once: true });
        socket.addEventListener("error", reject, { once: true });
    });
    let nextId = 0;
    const openCalls = new Map();
    const browserErrors = [];
    socket.addEventListener("message", event => {
        const message = JSON.parse(event.data);
        if (message.method === "Runtime.exceptionThrown") {
            browserErrors.push(message.params.exceptionDetails.text);
        }
        if (message.method === "Network.responseReceived" && ["Script", "Stylesheet"].includes(message.params.type)
            && message.params.response.status >= 400) {
            browserErrors.push(message.params.type + " HTTP " + message.params.response.status);
        }
        const call = openCalls.get(message.id);
        if (!call) return;
        openCalls.delete(message.id);
        if (message.error) call.reject(new Error(message.error.message));
        else call.resolve(message.result);
    });
    function call(method, params = {}) {
        const id = ++nextId;
        return new Promise((resolve, reject) => {
            openCalls.set(id, { resolve, reject });
            socket.send(JSON.stringify({ id, method, params }));
        });
    }
    async function evaluate(expression) {
        const result = await call("Runtime.evaluate", { expression, returnByValue: true, awaitPromise: true });
        return result.result.value;
    }
    async function navigate(path, selector) {
        await call("Page.navigate", { url: base + path });
        await until(async () => {
            try {
                return await evaluate("location.pathname === " + JSON.stringify(path) +
                    " && document.readyState === 'complete' && Boolean(document.querySelector(" +
                    JSON.stringify(selector) + "))");
            } catch { return false; }
        });
    }

    await call("Runtime.enable");
    await call("Network.enable");
    await call("Emulation.setDeviceMetricsOverride", { width: 390, height: 844, deviceScaleFactor: 1, mobile: true });
    await navigate("/Account/Login", "input[type=password]");
    assert.equal(await evaluate("innerWidth"), 390);
    assert.equal(await evaluate("document.documentElement.scrollWidth <= innerWidth"), true);
    const credentials = await readFile(new URL("../.retail-local/accounts.env", import.meta.url), "utf8");
    async function login(username, role) {
        const password = credentials.split(/\r?\n/).find(line => line.startsWith("RETAIL_ACCEPTANCE_" + role + "="))
            ?.split("=")[1];
        assert.ok(password, "Local acceptance credentials are required.");
        await evaluate("document.querySelector('[name=TenDangNhap]').value = " + JSON.stringify(username) + ";" +
            "document.querySelector('[name=MatKhau]').value = " + JSON.stringify(password) + ";" +
            "document.querySelector('form').requestSubmit();");
        await until(async () => {
            try { return await evaluate("location.pathname !== '/Account/Login' && Boolean(document.querySelector('aside nav'))"); }
            catch { return false; }
        });
    }
    await login("quanlychuoi", "VT02");
    await until(() => evaluate("document.readyState === 'complete' && document.querySelector('[data-sidebar-toggle]').getAttribute('aria-expanded') === 'false'"));
    await evaluate("document.querySelector('[data-sidebar-toggle]').click()");
    assert.equal(await evaluate("getComputedStyle(document.querySelector('#retail-sidebar')).visibility"), "visible");
    await evaluate("document.querySelector('[data-sidebar-close]').click()");
    await navigate("/Reports/Stock", ".table-responsive table");
    assert.equal(await evaluate("document.documentElement.scrollWidth <= innerWidth"), true);
    assert.equal(await evaluate("getComputedStyle(document.querySelector('.table-responsive')).overflowX"), "auto");
    await navigate("/Inventory/InTransit", ".table-responsive table");
    assert.equal(await evaluate("document.documentElement.scrollWidth <= innerWidth"), true);
    console.log("Edge mobile viewport 390×844: login, navigation, stock and transit layout PASS");
    await call("Emulation.setDeviceMetricsOverride", { width: 768, height: 1024, deviceScaleFactor: 1, mobile: true });
    await navigate("/Reports/Revenue", ".table-responsive table");
    assert.equal(await evaluate("document.documentElement.scrollWidth <= innerWidth"), true);
    console.log("Edge tablet viewport 768×1024: revenue layout PASS");
    await call("Emulation.setDeviceMetricsOverride", { width: 1366, height: 768, deviceScaleFactor: 1, mobile: false });
    await navigate("/Inventory/Loyalty", ".table-responsive table");
    assert.equal(await evaluate("document.documentElement.scrollWidth <= innerWidth"), true);
    console.log("Edge desktop viewport 1366×768: loyalty report layout PASS");

    await evaluate("document.querySelector('header form').requestSubmit()");
    await until(async () => {
        try { return await evaluate("location.pathname === '/Account/Login' && !!document.querySelector('input[type=password]')"); }
        catch { return false; }
    });
    await login("nv018", "VT05");
    await navigate("/Sales/Create", "#quote-sale");
    await evaluate("const searchBox = document.querySelector('#pos-search'); searchBox.value = 'HH001';" +
        "searchBox.dispatchEvent(new Event('input', { bubbles: true }));");
    await until(() => evaluate("document.querySelector('#pos-products .retail-product')?.textContent.includes('HH001')"));
    await evaluate("document.querySelector('#pos-products .retail-product').click()");
    await until(() => evaluate("!document.querySelector('#confirm-sale').disabled && Number(document.querySelector('#Total').value) > 0"));
    assert.equal(await evaluate("Number(document.querySelector('#Total').value)"), 5000);
    await evaluate("document.querySelector('#add-line').click()");
    assert.equal(await evaluate("document.querySelectorAll('#document-lines tr').length"), 2);
    assert.equal(await evaluate("document.querySelector('#confirm-sale').disabled"), true);
    console.log("Edge sales form: catalog suggestions, quote, add line and quote invalidation PASS");
    assert.deepEqual(browserErrors, []);
    console.log("Edge JavaScript exceptions and HTTP errors for CSS/JS: none");
} finally {
    socket?.close();
    browser.kill();
}
