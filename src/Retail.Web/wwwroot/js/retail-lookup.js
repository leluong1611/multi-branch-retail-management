const retailLookup = (() => {
    async function find(kind, term, signal, warehouse) {
        const url = new URL("/api/ui/options/" + encodeURIComponent(kind), location.origin);
        url.searchParams.set("search", term);
        if (warehouse) url.searchParams.set("warehouse", warehouse);
        const response = await fetch(url, { signal });
        if (!response.ok) throw new Error("Không tải được dữ liệu.");
        return response.json();
    }
    function money(value) {
        return new Intl.NumberFormat("vi-VN", { style: "currency", currency: "VND", maximumFractionDigits: 0 }).format(value);
    }
    function dispatchOption(input, item) {
        input.dispatchEvent(new CustomEvent("retail:option", { bubbles: true, detail: item }));
    }
    function fillOptions(list, items) {
        list.replaceChildren(...items.map(item => {
            const option = document.createElement("option");
            option.value = item.code;
            const detail = item.detail ? " · " + item.detail : "";
            const stock = item.stock == null ? "" : " · Tồn " + item.stock;
            option.label = item.name + detail + stock;
            return option;
        }));
    }
    const requests = new WeakMap();
    const cache = new WeakMap();
    function lookup(input) {
        const list = document.getElementById(input.getAttribute("list"));
        if (!list) return;
        const term = input.value.trim();
        const cached = cache.get(input)?.find(item => item.code === term);
        if (cached) dispatchOption(input, cached);
        const previous = requests.get(input);
        clearTimeout(previous?.timer);
        previous?.controller.abort();
        const controller = new AbortController();
        const warehouse = input.dataset.stockWarehouse ? document.getElementById(input.dataset.stockWarehouse)?.value.trim() : "";
        const timer = setTimeout(async () => {
            try {
                const items = await find(input.dataset.lookup, term, controller.signal, warehouse);
                if (input.value.trim() !== term || controller.signal.aborted || !input.isConnected) return;
                cache.set(input, items);
                fillOptions(list, items);
                dispatchOption(input, items.find(item => item.code.toLowerCase() === term.toLowerCase()) ?? null);
            } catch {
                if (!controller.signal.aborted) dispatchOption(input, null);
            }
        }, 180);
        requests.set(input, { controller, timer });
    }
    document.addEventListener("input", event => {
        if (event.target.matches("input[data-lookup]")) lookup(event.target);
    });
    document.addEventListener("focusin", event => {
        if (event.target.matches("input[data-lookup]")) lookup(event.target);
    });
    return { find, money, fillOptions, dispatchOption };
})();
