# Website content preservation

Preserve existing website content on every render and deployment. When asked to update specific pages, render only those pages and stage only the intended changes.

Before committing or pushing, fetch the current `origin/gh-pages` and compare the proposed deployment against that fetched state. Check for file deletions, renames, and unexpected modifications. Within each updated page, check for lost sections, release history, figures, links, and anchors.

If a render removes anything unexpectedly, stop before committing or deploying. Report exactly what would disappear and where, and fix unintended losses in the candidate. Ask for explicit approval before any intentional removal. When a targeted render produces a smaller output tree, preserve the existing published content and deploy only the reviewed page and genuinely required assets or index entries.
