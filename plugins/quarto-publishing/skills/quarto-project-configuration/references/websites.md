# Quarto websites

## Choose the reading path

Match navigation to how readers use the content. A manual might lead from a task to its prerequisites and next step. A collection of posts might offer several ways to find one entry. Keep a single document for a continuous argument or a one-file delivery. Consider a [Quarto book](https://quarto.org/docs/books/book-crossrefs.html) when readers need numbered references across chapters.

Before splitting existing content, identify the entry points, links and headings that must survive the move. Preserve any continuous edition that remains a deliverable.

## Choose native navigation

In this `_quarto.yml`, the navbar and footer share a list of destinations. The YAML anchor `&pages` names the list and `*pages` reuses it within this file. If a profile changes navigation, check both lists in the result. A profile can add items to the navbar while the footer retains the original list.

```yaml
project:
  type: website
website:
  title: "Course outcomes"
  navbar:
    left: &pages
      - href: index.qmd
        text: Overview
      - href: reports/results.qmd
        text: Results
  page-footer:
    left: *pages
```

- Use a [navbar](https://quarto.org/docs/websites/website-navigation.html) for the main destinations, a sidebar with `contents` for a hierarchy, and a page TOC for headings within one page. Use `page-navigation: true` under `website` when the sidebar order should guide sequential reading. Leave menu collapse and active links to Quarto where possible.
- For a growing collection of pages, consider a [listing](https://quarto.org/docs/websites/website-listings.html) on the index page. Its `listing.contents` globs are relative to that page. A listing filters documents. A control that filters observations within a chart belongs to the HTML component.
- Try [site search](https://quarto.org/docs/websites/website-search.html) for rendered page text. Test representative queries. Records populated by JavaScript, aliases or an index that must work without HTTP may need a separate lookup. If only a disk build replaces the built-in search, keep `website.search: false` in that profile so the served site retains its search.
- If the navbar or footer disappears, check the effective HTML theme before building a replacement. A Bootstrap-based theme can be customized locally. Use `quarto-format-configuration` for that choice.

## Preserve links and shared content

- In ordinary Markdown, [link to the source](https://quarto.org/docs/websites/#linking) and give the destination a stable ID. From `index.qmd`, use `[Course totals](reports/results.qmd#totals)` for `## Course totals {#totals}`. Quarto can then resolve an overridden `output-file`. In shared navigation use structured `href` items as above so the same entry works at multiple depths.
- Check formerly local `#fragment` links and numbered references such as `@fig-trend` when moving material between pages. For a figure in another Website document, use a descriptive page link with its actual anchor. Do not rely on book-style cross-chapter numbering.
- For any link with a query string, including a Markdown link like `reports/results.qmd?term=spring#totals`, verify the emitted output name, query and fragment separately. If a source path survives rendering, use `quarto-render-troubleshooting` to isolate the failing case. Build JavaScript links from an already resolved link or the actual output location.
- Share Markdown with an [include](https://quarto.org/docs/authoring/includes.html) such as `{{< include /_totals.qmd >}}` on its own line. The underscore keeps the fragment out of the default render set. Relative Markdown links and images resolve from each **including document**. A project-root path like `/images/logo.svg` can serve multiple depths. Keep links that vary between editions in the surrounding documents.
- In executable cells, a leading slash can point to the filesystem root. Resolve data paths from the engine's [working directory](https://quarto.org/docs/projects/code-execution.html#working-dir) and check `project.execute-dir` before changing shared code.

## Bound the build

Trace each extra build step to what it adds. Use [project scripts](https://quarto.org/docs/projects/scripts.html) for a specific gap, such as preparing input before rendering or assembling companion files after rendering. Prefer shared YAML, includes and discovered assets for ordinary navigation, script loading and styling.

Check hooks before invoking a build, even with document execution disabled. A partial render may produce only one page. A post-render hook can read `QUARTO_PROJECT_OUTPUT_FILES` one line at a time. Resolve project-relative paths from the project root. They already include the output directory. Reserve work that needs the whole site for a full build (`QUARTO_PROJECT_RENDER_ALL`). Keep repeated runs safe and avoid rewriting unrelated output.

Check [resources](quarto-project-configuration.md#resources) for runtime files that Quarto cannot discover, such as data named only in JavaScript. Copying a file leaves its browser URL and loading requirements to the component. Include linked reports, downloads and their dependencies inside the delivered tree. A link to a sibling folder that exists only in the checkout will break after extraction.

After shared changes, use an authorized full project render before claiming site-wide coverage. A preview or a single-page render may leave other pages stale. Use `quarto-render-troubleshooting` to check the actual delivery, including a nested page and the return route.
