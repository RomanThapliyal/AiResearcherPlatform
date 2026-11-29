// Shared page behaviour: avatar fallback, status colours, progress bars, active nav link,
// table search and sorting, empty states, password toggle, fading banners, double-click guard.

// Make a person (picture + name) clickable: wraps the picture and the name text that follows it in a link.
function userIdFromSrc(src) {
    var m = /ProfilePictureServlet\?userId=(\d+)/.exec(src || "");
    return m ? m[1] : null;
}
function linkPerson(el, userId) {
    if (!el || !userId || el.closest("a, .chip, .suggestion")) { return; }
    var link = document.createElement("a");
    link.className = "person";
    link.href = "UserProfileServlet?userId=" + userId;
    el.parentNode.insertBefore(link, el);
    link.appendChild(el);
    while (link.nextSibling && link.nextSibling.nodeType === 3) {   // the name text right after the picture
        link.appendChild(link.nextSibling);
    }
}

// 1. If a profile picture is missing, show a circle with the person's initial.
document.addEventListener("error", function (e) {
    var img = e.target;
    if (!img || img.tagName !== "IMG") { return; }
    var big = img.classList.contains("avatar-lg");
    if (!big && !img.classList.contains("avatar-sm")) { return; }

    var text = img.getAttribute("data-name")
            || (img.parentNode ? img.parentNode.textContent : "")
            || "?";
    text = text.trim();
    var initial = text ? text.charAt(0).toUpperCase() : "?";
    var userId = userIdFromSrc(img.getAttribute("src"));

    var circle = document.createElement("span");
    circle.className = (big ? "avatar-lg" : "avatar-sm") + " avatar-fallback";
    circle.textContent = initial;
    if (userId) { circle.setAttribute("data-user-id", userId); }
    img.parentNode.replaceChild(circle, img);
    if (!big) { linkPerson(circle, userId); }
}, true);

document.addEventListener("DOMContentLoaded", function () {

    // 1b. Every small picture with a person's name beside it links to that person's profile.
    document.querySelectorAll('img.avatar-sm[src*="ProfilePictureServlet?userId="]').forEach(function (img) {
        linkPerson(img, userIdFromSrc(img.getAttribute("src")));
    });
    document.querySelectorAll(".avatar-fallback[data-user-id]").forEach(function (c) {
        linkPerson(c, c.getAttribute("data-user-id"));
    });

    // 2. Colour the status badges by meaning.
    var BADGES = {
        AVAILABLE: "ok", ACTIVE: "ok", ACCEPTED: "ok", COMPLETE: "ok", COMPLETED: "ok",
        PENDING: "warn", TRAINING: "warn", IN_USE: "warn",
        CLOSED: "bad", REJECTED: "bad", MAINTENANCE: "bad", FAILED: "bad", ARCHIVED: "bad",
        ADMIN: "admin", RESEARCHER: "researcher"
    };
    document.querySelectorAll(".status-badge").forEach(function (badge) {
        var word = badge.textContent.split(":").pop().trim().toUpperCase().replace(/\s+/g, "_");
        if (BADGES[word]) { badge.classList.add("badge-" + BADGES[word]); }
    });

    // 3. Turn "40%" cells into progress bars (model training page).
    document.querySelectorAll("td").forEach(function (cell) {
        var text = cell.textContent.trim();
        if (!/^\d{1,3}%$/.test(text) || cell.children.length > 0) { return; }

        var pct = Math.min(100, parseInt(text, 10));
        var row = cell.parentNode;
        var badge = row ? row.querySelector(".status-badge") : null;
        var state = badge ? badge.textContent.trim().toUpperCase() : "";

        var wrap = document.createElement("div");
        wrap.className = "progress-cell";

        var bar = document.createElement("div");
        bar.className = "progress" + (state === "TRAINING" ? " live" : "") + (pct >= 100 ? " done" : "");
        bar.setAttribute("role", "progressbar");
        bar.setAttribute("aria-valuemin", "0");
        bar.setAttribute("aria-valuemax", "100");
        bar.setAttribute("aria-valuenow", String(pct));

        var fill = document.createElement("div");
        fill.className = "progress-fill";
        fill.style.width = pct + "%";
        bar.appendChild(fill);

        var label = document.createElement("span");
        label.className = "pct";
        label.textContent = pct + "%";

        wrap.appendChild(bar);
        wrap.appendChild(label);
        cell.textContent = "";
        cell.appendChild(wrap);
    });

    // 4. Highlight the current page in the top bar.
    var current = window.location.pathname.split("/").pop();
    document.querySelectorAll(".nav-links a").forEach(function (link) {
        if (link.getAttribute("href") === current) { link.classList.add("active"); }
    });

    // 5. Tables: empty state, search box (6+ rows) and click-to-sort headers.
    document.querySelectorAll("table").forEach(function (table) {
        var tbody = table.tBodies[0];
        if (!tbody) { return; }
        var rows = Array.prototype.slice.call(tbody.rows);
        var cols = table.tHead && table.tHead.rows[0] ? table.tHead.rows[0].cells.length : 1;

        if (rows.length === 0) {
            var empty = tbody.insertRow();
            var td = empty.insertCell();
            td.colSpan = cols;
            td.className = "empty";
            td.textContent = "Nothing here yet.";
            return;
        }

        // A single "No ... found" row has nothing to search or sort.
        if (rows.length === 1 && rows[0].cells.length === 1 && rows[0].cells[0].colSpan > 1) {
            rows[0].cells[0].classList.add("empty");
            return;
        }

        if (rows.length >= 6 && table.getAttribute("data-search") !== "off") {
            var search = document.createElement("input");
            search.type = "search";
            search.className = "table-search";
            search.placeholder = "Search this table";
            search.setAttribute("aria-label", "Search this table");
            search.addEventListener("input", function () {
                var q = search.value.trim().toLowerCase();
                rows.forEach(function (r) {
                    r.style.display = (!q || r.textContent.toLowerCase().indexOf(q) !== -1) ? "" : "none";
                });
            });
            table.parentNode.insertBefore(search, table);
        }

        if (!table.tHead) { return; }
        Array.prototype.forEach.call(table.tHead.rows[0].cells, function (th, index) {
            var name = th.textContent.trim().toLowerCase();
            if (!name || name === "action" || name === "actions") { return; }
            th.classList.add("sortable");
            th.setAttribute("tabindex", "0");
            th.setAttribute("role", "button");

            function sort() {
                var asc = th.getAttribute("aria-sort") !== "ascending";
                Array.prototype.forEach.call(table.tHead.rows[0].cells, function (c) { c.removeAttribute("aria-sort"); });
                th.setAttribute("aria-sort", asc ? "ascending" : "descending");

                var sorted = rows.slice().sort(function (a, b) {
                    var x = a.cells[index] ? a.cells[index].textContent.trim() : "";
                    var y = b.cells[index] ? b.cells[index].textContent.trim() : "";
                    var nx = parseFloat(x), ny = parseFloat(y);
                    var numeric = !isNaN(nx) && !isNaN(ny) && /^-?[\d.]+%?$/.test(x) && /^-?[\d.]+%?$/.test(y);
                    var result = numeric ? nx - ny : x.localeCompare(y, undefined, { numeric: true, sensitivity: "base" });
                    return asc ? result : -result;
                });
                sorted.forEach(function (r) { tbody.appendChild(r); });
            }
            th.addEventListener("click", sort);
            th.addEventListener("keydown", function (e) {
                if (e.key === "Enter" || e.key === " ") { e.preventDefault(); sort(); }
            });
        });
    });

    // 6. Password fields get a Show / Hide button.
    document.querySelectorAll('input[type="password"]').forEach(function (input) {
        var wrap = document.createElement("div");
        wrap.className = "password-wrap";
        input.parentNode.insertBefore(wrap, input);
        wrap.appendChild(input);

        var toggle = document.createElement("button");
        toggle.type = "button";
        toggle.className = "password-toggle";
        toggle.textContent = "Show";
        toggle.setAttribute("aria-label", "Show password");
        toggle.addEventListener("click", function () {
            var hidden = input.type === "password";
            input.type = hidden ? "text" : "password";
            toggle.textContent = hidden ? "Hide" : "Show";
            toggle.setAttribute("aria-label", hidden ? "Hide password" : "Show password");
        });
        wrap.appendChild(toggle);
    });

    // 7. Success banners fade away, and the address bar is cleaned so a refresh doesn't show them again.
    document.querySelectorAll(".msg.success").forEach(function (msg) {
        setTimeout(function () {
            msg.classList.add("fade-out");
            setTimeout(function () { msg.remove(); }, 600);
        }, 4000);
    });
    try {
        var url = new URL(window.location.href);
        var changed = false;
        ["created", "updated", "deleted", "saved", "logged", "requested"].forEach(function (key) {
            if (url.searchParams.has(key)) { url.searchParams.delete(key); changed = true; }
        });
        if (changed) { window.history.replaceState(null, "", url.pathname + url.search); }
    } catch (ignore) { /* older browsers: leave the address as it is */ }

    // 8. Stop double submits: the button is disabled once the form is sent.
    document.querySelectorAll("form").forEach(function (form) {
        form.addEventListener("submit", function () {
            var btn = form.querySelector('button[type="submit"], button:not([type])');
            if (!btn) { return; }
            setTimeout(function () { btn.disabled = true; }, 0);
        });
    });
    window.addEventListener("pageshow", function () {
        document.querySelectorAll("form button:disabled").forEach(function (b) { b.disabled = false; });
    });
});