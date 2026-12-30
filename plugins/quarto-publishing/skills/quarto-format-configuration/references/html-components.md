# HTML components and JavaScript

## Choose by behavior

For any HTML page, check the existing components, the audience's access to data and the delivery medium before adding a runtime.

| Reader task | Starting point |
| --- | --- |
| Switch between authored views or reveal supporting text | Use a [tabset](https://quarto.org/docs/output-formats/html-basics.html#tabsets) with one heading per view inside `::: {.panel-tabset}`, or a collapsible callout. Add the same `group="term"` to multiple tabsets to synchronize matching tab names. Keep essential qualifications visible. |
| Explore one chart or table | Reuse an existing widget if its controls, data and dependencies work in the target environment. |
| Recompute linked views from inputs in the browser | Consider [Observable JS](https://quarto.org/docs/interactive/ojs/) for reactive cells. Keep ordinary JavaScript for an existing library, custom SVG, precise URL handling or a tested local delivery path. Either approach can support filters. |
| Run analysis that needs a live backend | Consider a [server-backed workflow](https://quarto.org/docs/interactive/) such as Shiny when hosting is available. If readers only need known results, consider preparing the permitted summaries at build time. |

A client-side calculation may still need HTTP to load its code or data. Check what must remain available in print, PDF or Word. Provide the relevant static comparison or table there if an interactive control carries essential evidence.

## Load a component

Keep semantic content in the QMD. For Markdown reused across pages use the `include` shortcode. For [verbatim HTML includes](https://quarto.org/docs/output-formats/html-basics.html#includes) use `include-in-header` for head content, `include-before-body` for opening markup or `include-after-body` for scripts that need the preceding content. Put the option under `format.html` at the narrowest shared scope.

For example, merge this setting into the existing HTML format.

```yaml
format:
  html:
    include-after-body: _controls.html
```

In a standalone report with `js/` next to the QMD, put `<script src="js/totals.js"></script>` in `_controls.html`. The include inserts **HTML**, so passing a bare JavaScript file here can print the code. Load required libraries or data before the initializer.

For a Website with the script at the project root under `js/`, use the project-root path in the shared HTML include.

```html
<script src="/js/totals.js"></script>
```

Inspect the emitted `src` on both the home page and a nested page. A root page and a page one directory down might use `./js/totals.js` and `../js/totals.js` respectively. A relative path copied verbatim can point at the wrong directory. Quarto cannot generally rewrite paths constructed inside JavaScript. Resolve those from an appropriate page or asset URL and check that the files actually ship.

### Repeated controls

For a panel like this one in a QMD raw HTML block, a shared script can bind to each instance independently. Pages without a panel need no special case.

````markdown
```{=html}
<div class="course-filter">
  <label>Term
    <select>
      <option value="spring" data-count="15">Spring</option>
      <option value="autumn" data-count="27">Autumn</option>
    </select>
  </label>
  <output>15</output> enrolments
</div>
```
````

In `js/totals.js`, register handlers once and derive the visible count from the selected option.

```js
for (const panel of document.querySelectorAll(".course-filter")) {
  const term = panel.querySelector("select");
  const count = panel.querySelector("output");
  const update = () => {
    count.value = term.selectedOptions[0].dataset.count;
  };
  term.addEventListener("change", update);
  window.addEventListener("pageshow", update);
  update();
}
```

This example has local state. On `pageshow` it reflects the value currently in the selector. For linked views, derive the chart, table, count, text and destination links from one validated selection. Give an empty result an explicit display. If a widget creates content later, use its readiness or change event and avoid attaching another handler on every redraw.

### Links and restoration

To pass a selection to a **detail page**, start from Quarto's rendered link so the output path, other parameters and fragment survive. If some panels have a link with class `details`, add these lines inside `update`. Only put non-sensitive values in URLs.

```js
const link = panel.querySelector("a.details[href]");
if (link) {
  const url = new URL(link.href);
  url.searchParams.set("term", term.value);
  link.href = url.href;
}
```

To bookmark the **current view**, reflect its selection in its own URL. For a share or return link, encode the selection in the link back to that view. Updating the detail link alone leaves the current address unchanged.

On direct entry, read the query, validate the value against available options and initialize all linked views together. Reconcile them on [history traversal](https://developer.mozilla.org/en-US/docs/Web/API/Window/popstate_event) or [page restoration](https://developer.mozilla.org/en-US/docs/Web/API/Window/pageshow_event) as appropriate. A browser can restore a selector without updating a chart. Do not add a history entry while restoring one.

## Match the delivery

- **Served site.** Test the intended base path, including a subdirectory if applicable. Keep ordinary dependencies shared. Check the browser requests for scripts, fonts, data and search indexes.
- **Folder or ZIP opened via `file:`.** A browser can block local `fetch()` or external [JS modules](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide/Modules). If a native feature fails, try a representative page with `embed-resources: true` before replacing it. Embedding can repeat shared libraries in every page. Measure the package and keep disk-only settings in a separate profile when the served build differs. For blocked data requests, consider embedding permitted data in the page or loading a local classic script with the data before the controls. Test search and widgets separately.
- **One portable HTML file.** Set [`embed-resources: true`](https://quarto.org/docs/output-formats/html-basics.html#self-contained) under `format.html`. Check the file alone. Embedding does not combine pages, capture arbitrary [runtime requests](https://pandoc.org/MANUAL.html#option--embed-resources) or include separate downloads. Check remote fonts, math and libraries as used. If other formats ship separately, check automatic links to them and set `format-links: false` for HTML when those links would be broken.

Treat data shipped to a browser as visible to its recipients, including filtered-out records. Keeping a resource external with `data-external="1"` requires shipping or serving it separately. Verify the resulting artifact with `quarto-render-troubleshooting`.
