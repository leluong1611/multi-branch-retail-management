(() => {
    const form = document.getElementById("sale-form");
    const cart = document.getElementById("document-lines");
    const search = document.getElementById("pos-search");
    const results = document.getElementById("pos-products");
    const resultStatus = document.getElementById("pos-search-status");
    const quote = document.getElementById("quote-sale");
    const confirmButton = document.getElementById("confirm-sale");
    const status = document.getElementById("quote-status");
    const total = document.getElementById("Total");
    const totalDisplay = document.getElementById("quote-total");
    const rowProducts = new WeakMap();
    let searchRequest;
    let searchTimer;
    let quoteTimer;
    let revision = 0;

    function fields(row) {
        return { product: row.querySelector("[data-product-field]"), quantity: row.querySelector("input[type=number]") };
    }

    function renderRow(row, item) {
        const label = row.querySelector("[data-line-detail]");
        if (item) rowProducts.set(row, item);
        else rowProducts.delete(row);
        label.textContent = item ? item.name + " · Tồn bán " + item.stock : "";
        row.querySelector("[data-unit-price]").textContent = item ? retailLookup.money(item.price) : "—";
        row.querySelector("[data-line-total]").textContent = item && fields(row).quantity.value
            ? retailLookup.money(item.price * Number(fields(row).quantity.value)) : "—";
    }

    function selectProduct(item) {
        const rows = [...cart.rows];
        const match = rows.find(row => fields(row).product.value.trim().toLowerCase() === item.code.toLowerCase());
        let row = match ?? rows.find(row => !fields(row).product.value.trim());
        if (!row) {
            if (cart.rows.length >= 50) {
                status.textContent = "Giỏ chỉ nhận tối đa 50 dòng hàng.";
                return;
            }
            document.getElementById("add-line").click();
            row = cart.rows[cart.rows.length - 1];
        }
        const { product, quantity } = fields(row);
        product.value = item.code;
        quantity.value = match ? Number(quantity.value || 0) + 1 : 1;
        renderRow(row, item);
        invalidateQuote();
    }

    async function showProducts() {
        searchRequest?.abort();
        const controller = new AbortController();
        searchRequest = controller;
        resultStatus.textContent = "Đang tải hàng hóa…";
        try {
            const products = await retailLookup.find("pos", search.value.trim(), controller.signal);
            if (controller.signal.aborted) return;
            results.replaceChildren(...products.map(item => {
                const card = document.createElement("button");
                card.type = "button";
                card.className = "retail-product";
                const name = document.createElement("span");
                const caption = document.createElement("strong");
                caption.textContent = item.name;
                const details = document.createElement("small");
                details.textContent = item.code + (item.detail ? " · " + item.detail : "") + " · Tồn " + item.stock;
                name.append(caption, details);
                const price = document.createElement("span");
                price.className = "retail-product-price";
                price.textContent = retailLookup.money(item.price);
                card.append(name, price);
                card.addEventListener("click", () => selectProduct(item));
                return card;
            }));
            resultStatus.textContent = products.length === 0 ? "Không tìm thấy hàng hóa." : "Chọn một mặt hàng để thêm vào giỏ.";
        } catch {
            if (!controller.signal.aborted) resultStatus.textContent = "Chưa tải được hàng. Có thể nhập mã hàng trực tiếp trong giỏ.";
        }
    }

    function invalidateQuote() {
        revision++;
        confirmButton.disabled = true;
        total.value = "0";
        totalDisplay.textContent = "—";
        status.textContent = "";
        clearTimeout(quoteTimer);
        if ([...cart.rows].every(row => fields(row).product.value.trim() && fields(row).quantity.checkValidity()))
            quoteTimer = setTimeout(requestQuote, 350);
    }

    async function requestQuote() {
        clearTimeout(quoteTimer);
        const quotedRevision = ++revision;
        confirmButton.disabled = true;
        status.textContent = "Đang kiểm tra giá…";
        try {
            const response = await fetch(quote.dataset.url, {
                method: "POST", body: new URLSearchParams(new FormData(form))
            });
            if (!response.ok) throw new Error();
            const result = await response.json();
            if (quotedRevision !== revision) return;
            total.value = result.total;
            totalDisplay.textContent = retailLookup.money(BigInt(result.total));
            const stockWarning = [...cart.rows].some(row => {
                const item = rowProducts.get(row);
                return item && Number(fields(row).quantity.value) > item.stock;
            });
            status.textContent = stockWarning ? "Có dòng vượt tồn hiển thị. Kiểm tra số lượng trước khi xác nhận."
                : "Tổng tiền đã được máy chủ kiểm tra.";
            confirmButton.disabled = stockWarning;
        } catch {
            if (quotedRevision === revision) status.textContent = "Kiểm tra mã hàng, số lượng và các dòng bị trùng.";
        }
    }

    search.addEventListener("input", () => {
        searchRequest?.abort();
        clearTimeout(searchTimer);
        searchTimer = setTimeout(showProducts, 220);
    });
    cart.addEventListener("retail:option", event => renderRow(event.target.closest("tr"), event.detail));
    cart.addEventListener("input", event => {
        const row = event.target.closest("tr");
        if (row) renderRow(row, event.target.matches("[data-product-field]") ? null : rowProducts.get(row));
        invalidateQuote();
    });
    form.addEventListener("retail:rows-changed", invalidateQuote);
    document.getElementById("Customer").addEventListener("retail:option", event => {
        document.getElementById("pos-customer").textContent = event.detail?.name ?? "Để trống nếu là khách lẻ.";
    });
    quote.addEventListener("click", requestQuote);
    showProducts();
    [...cart.rows].filter(row => fields(row).product.value).forEach(row => {
        fields(row).product.dispatchEvent(new Event("input", { bubbles: true }));
    });
})();
