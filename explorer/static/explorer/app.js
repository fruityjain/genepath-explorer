/* GenePath Explorer - small vanilla-JS helpers (Fetch API / AJAX) */
(function () {
  "use strict";

  function csrfToken() {
    const m = document.cookie.match(/(?:^|; )csrftoken=([^;]+)/);
    return m ? decodeURIComponent(m[1]) : "";
  }

  let toastTimer;
  function toast(msg, bad) {
    const t = document.getElementById("toast");
    if (!t) return;
    t.textContent = msg;
    t.classList.toggle("bad", !!bad);
    t.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => t.classList.remove("show"), 2600);
  }

  async function postForm(url, data) {
    const res = await fetch(url, {
      method: "POST",
      headers: { "X-CSRFToken": csrfToken(), "X-Requested-With": "XMLHttpRequest" },
      body: new URLSearchParams(data || {}),
      credentials: "same-origin",
    });
    let json = {};
    try { json = await res.json(); } catch (e) { /* non-JSON error page */ }
    if (!res.ok) throw new Error(json.message || "Request failed (" + res.status + ")");
    return json;
  }

  /* mobile nav */
  document.querySelectorAll("[data-nav-toggle]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const nav = document.getElementById("nav");
      const open = nav.classList.toggle("open");
      btn.setAttribute("aria-expanded", open);
    });
  });

  /* confirm on delete forms */
  document.querySelectorAll("form[data-confirm]").forEach((f) => {
    f.addEventListener("submit", (e) => { if (!confirm(f.dataset.confirm)) e.preventDefault(); });
  });

  /* AJAX: save gene to list (gene search + pathway pages) */
  document.querySelectorAll(".js-save-gene").forEach((btn) => {
    btn.addEventListener("click", async (e) => {
      e.preventDefault();
      const sel = document.querySelector(btn.dataset.select);
      if (!sel) return;
      btn.disabled = true;
      try {
        const r = await postForm(btn.dataset.url, { gene_id: btn.dataset.geneId, list_id: sel.value });
        toast(r.message);
      } catch (err) { toast(err.message, true); }
      btn.disabled = false;
    });
  });

  /* AJAX: remove gene from list */
  const itemsTable = document.getElementById("items-table");
  function bindRemove(btn) {
    btn.addEventListener("click", async () => {
      btn.disabled = true;
      try {
        const r = await postForm(btn.dataset.url);
        btn.closest("tr").remove();
        updateCount(r.count);
        toast(r.message);
        ensureEmptyRow();
      } catch (err) { toast(err.message, true); btn.disabled = false; }
    });
  }
  function updateCount(n) {
    const c = document.getElementById("gene-count");
    if (c) c.textContent = n;
  }
  function ensureEmptyRow() {
    if (!itemsTable) return;
    const body = itemsTable.tBodies[0];
    if (!body.querySelector("tr:not(.empty-row)") && !body.querySelector(".empty-row")) {
      const tr = document.createElement("tr");
      tr.className = "empty-row";
      tr.innerHTML = '<td colspan="5" class="muted">This list is empty. Add genes above or from the Genes and Pathways pages.</td>';
      body.appendChild(tr);
    }
  }
  document.querySelectorAll(".js-remove-item").forEach(bindRemove);

  function esc(s) {
    const d = document.createElement("div");
    d.textContent = s == null ? "" : s;
    return d.innerHTML;
  }

  /* AJAX: gene autocomplete (3 modes: plain search box, add-to-list, fill hidden id) */
  document.querySelectorAll("[data-autocomplete]").forEach((input) => {
    const box = input.parentElement.querySelector(".suggest");
    let timer, items = [], hl = -1;

    function close() { box.hidden = true; box.innerHTML = ""; hl = -1; }
    function render() {
      box.innerHTML = "";
      items.forEach((g, i) => {
        const li = document.createElement("li");
        li.innerHTML = "<b>" + esc(g.symbol) + "</b><small>" + esc(g.name) + " · " + esc(g.organism) + "</small>";
        li.addEventListener("mousedown", (e) => { e.preventDefault(); choose(g); });
        if (i === hl) li.classList.add("hl");
        box.appendChild(li);
      });
      box.hidden = items.length === 0;
    }
    async function choose(g) {
      close();
      if (input.dataset.addTo) {                       // add straight into the open list
        input.value = "";
        try {
          const r = await postForm(input.dataset.addUrl, { gene_id: g.id, list_id: input.dataset.addTo });
          toast(r.message);
          if (r.created && itemsTable) {
            const body = itemsTable.tBodies[0];
            const empty = body.querySelector(".empty-row");
            if (empty) empty.remove();
            const tr = document.createElement("tr");
            tr.innerHTML = '<td><a href="' + esc(r.item.gene_url) + '">' + esc(r.item.symbol) + "</a></td><td>" +
              esc(r.item.name) + "</td><td>" + esc(r.item.organism) + "</td><td>" + esc(r.item.chromosome) +
              '</td><td class="row-actions"><button class="linklike danger js-remove-item" data-url="' +
              esc(r.item.remove_url) + '">remove</button></td>';
            body.appendChild(tr);
            bindRemove(tr.querySelector(".js-remove-item"));
            updateCount(r.count);
          }
        } catch (err) { toast(err.message, true); }
      } else if (input.dataset.fill) {                 // put id in hidden field
        input.value = g.symbol;
        document.querySelector(input.dataset.fill).value = g.id;
      } else {                                         // plain search box
        input.value = g.symbol;
        input.form.submit();
      }
    }

    input.addEventListener("input", () => {
      clearTimeout(timer);
      if (input.dataset.fill) document.querySelector(input.dataset.fill).value = "";
      const q = input.value.trim();
      if (q.length < 2) { close(); return; }
      timer = setTimeout(async () => {
        try {
          const res = await fetch(input.dataset.autocomplete + "?q=" + encodeURIComponent(q), { credentials: "same-origin" });
          items = (await res.json()).results || [];
          hl = -1; render();
        } catch (e) { close(); }
      }, 180);
    });
    input.addEventListener("keydown", (e) => {
      if (box.hidden) return;
      if (e.key === "ArrowDown") { hl = (hl + 1) % items.length; render(); e.preventDefault(); }
      else if (e.key === "ArrowUp") { hl = (hl - 1 + items.length) % items.length; render(); e.preventDefault(); }
      else if (e.key === "Enter" && hl >= 0) { choose(items[hl]); e.preventDefault(); }
      else if (e.key === "Escape") close();
    });
    input.addEventListener("blur", () => setTimeout(close, 120));
  });

  /* curator upload: tabs + dependent condition dropdown */
  const tabs = document.querySelectorAll("[data-tab]");
  tabs.forEach((t) => t.addEventListener("click", () => {
    tabs.forEach((x) => x.classList.toggle("on", x === t));
    document.querySelectorAll("[data-panel]").forEach((p) => p.classList.toggle("on", p.dataset.panel === t.dataset.tab));
  }));

  const dataEl = document.getElementById("conditions-data");
  const specForm = document.getElementById("specimen-form");
  if (dataEl && specForm) {
    const all = JSON.parse(dataEl.textContent);
    const ds = specForm.querySelector("[name=dataset]");
    const cond = specForm.querySelector("[name=condition]");
    const keep = cond.value;
    function filter() {
      cond.innerHTML = '<option value="">---------</option>';
      all.filter((c) => String(c.dataset_id) === ds.value).forEach((c) => {
        const o = document.createElement("option");
        o.value = c.id; o.textContent = c.name;
        if (String(c.id) === keep) o.selected = true;
        cond.appendChild(o);
      });
    }
    ds.addEventListener("change", filter);
    if (ds.value) filter();
  }

  /* new-dataset page: repeating rows, live condition names, gene suggestions */
  const condBody = document.querySelector(".rows-cond [data-rows-body]");
  const condList = document.getElementById("cond-names");
  function syncConditionNames() {
    if (!condBody || !condList) return;
    condList.innerHTML = "";
    condBody.querySelectorAll('input[name$="-name"]').forEach((inp) => {
      const v = inp.value.trim();
      if (!v) return;
      const o = document.createElement("option");
      o.value = v;
      condList.appendChild(o);
    });
  }
  if (condBody) condBody.addEventListener("input", syncConditionNames);

  document.querySelectorAll("[data-rows]").forEach((box) => {
    const body = box.querySelector("[data-rows-body]");
    const tpl = box.querySelector("[data-row-template]");
    const total = box.querySelector("[data-total]");
    const fresh = (i) => {
      const holder = document.createElement("div");
      holder.innerHTML = tpl.innerHTML.split("__prefix__").join(i);
      return holder.firstElementChild;
    };
    box.querySelector("[data-add-row]").addEventListener("click", () => {
      const i = parseInt(total.value, 10);
      const row = fresh(i);
      body.appendChild(row);
      total.value = i + 1;
      const first = row.querySelector("input,select");
      if (first) first.focus();
    });
    box.addEventListener("click", (e) => {
      const del = e.target.closest("[data-del-row]");
      if (!del) return;
      const row = del.closest("[data-row]");
      // Swap the row for a hidden pristine copy with the same index: it still submits, but
      // with default values, so Django sees an untouched row and ignores it.
      const idx = row.querySelector("[name]").name.match(/-(\d+)-/)[1];
      const blank = fresh(idx);
      blank.hidden = true;
      row.replaceWith(blank);
      syncConditionNames();
    });
  });

  const geneList = document.getElementById("gene-options");
  const bundleForm = document.getElementById("bundle-form");
  if (geneList && bundleForm) {
    let geneTimer;
    bundleForm.addEventListener("input", (e) => {
      if (!e.target.matches('input[name$="-gene"]')) return;
      clearTimeout(geneTimer);
      const q = e.target.value.trim();
      if (q.length < 2) return;
      geneTimer = setTimeout(async () => {
        try {
          const res = await fetch(geneList.dataset.url + "?q=" + encodeURIComponent(q), { credentials: "same-origin" });
          const items = (await res.json()).results || [];
          geneList.innerHTML = "";
          items.forEach((g) => {
            const o = document.createElement("option");
            o.value = g.symbol;
            o.label = g.name + " (" + g.organism + ")";
            geneList.appendChild(o);
          });
        } catch (err) { /* suggestions are optional */ }
      }, 180);
    });
  }
})();
