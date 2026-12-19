(() => {
    const lines = document.querySelector("#document-lines");
    const add = document.querySelector("#add-line");
    if (!lines || !add || !lines.rows.length) return;
    const prototype = lines.rows[0].cloneNode(true);
    const form = lines.closest("form");

    function syncRows() {
        [...lines.rows].forEach((row, index) => {
            for (const input of row.querySelectorAll("input")) {
                input.name = input.name.replace(/\[\d+\]/, "[" + index + "]");
                input.id = input.id.replace(/_\d+__/, "_" + index + "__");
            }
            const remove = row.querySelector("[data-remove-line]");
            if (remove) remove.disabled = lines.rows.length <= 1;
        });
        add.disabled = lines.rows.length >= 50;
        form.dispatchEvent(new CustomEvent("retail:rows-changed"));
    }

    function renderWarehouseTotals() {
        const figure = document.querySelector("[data-inbound-total]");
        if (!figure) return;
        let sum = 0n;
        for (const row of lines.rows) {
            const quantity = row.querySelector("input[name$='.Quantity']").value;
            const cost = row.querySelector("input[name$='.UnitCost']").value;
            const valid = /^\d+$/.test(quantity) && /^\d+$/.test(cost);
            const value = valid ? BigInt(quantity) * BigInt(cost) : 0n;
            row.querySelector("[data-inbound-line-total]").textContent = valid ? retailLookup.money(value) : "—";
            sum += value;
        }
        figure.textContent = retailLookup.money(sum);
    }

    add.addEventListener("click", () => {
        if (lines.rows.length >= 50) return;
        const row = prototype.cloneNode(true);
        for (const input of row.querySelectorAll("input"))
            input.value = input.name.endsWith(".Quantity") ? "1" : "";
        row.querySelectorAll("[data-line-detail],[data-unit-price],[data-line-total],[data-inbound-line-total]")
            .forEach(cell => { cell.textContent = cell.matches("[data-line-detail]") ? "" : "—"; });
        lines.append(row);
        syncRows();
        row.querySelector("input")?.focus();
    });

    lines.addEventListener("click", event => {
        const button = event.target.closest("[data-remove-line]");
        if (!button || lines.rows.length <= 1) return;
        button.closest("tr").remove();
        syncRows();
        renderWarehouseTotals();
        add.focus();
    });
    lines.addEventListener("retail:option", event => {
        if (event.target.dataset.lookup === "pos") return;
        const label = event.target.closest("tr")?.querySelector("[data-line-detail]");
        if (!label) return;
        const item = event.detail;
        label.textContent = item ? item.name + (item.stock == null ? "" : " · Tồn " + item.stock) : "";
    });
    for (const warehouse of form.querySelectorAll("#Warehouse,#Source")) {
        warehouse.addEventListener("change", () => {
            lines.querySelectorAll("[data-lookup]").forEach(input => {
                if (input.value) input.dispatchEvent(new Event("input", { bubbles: true }));
            });
        });
    }
    lines.addEventListener("input", renderWarehouseTotals);
    syncRows();
    renderWarehouseTotals();
})();
