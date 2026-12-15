# @gaarsi/ui-tokens

Shared design tokens for the Company and Super Admin dashboards: CSS variables (`tokens.css`) and a Tailwind CSS v4 theme (`theme.css`). Values come from the approved brand (Notion doc 02).

```css
@import 'tailwindcss';
@import '@gaarsi/ui-tokens/theme.css';
```

Rules:

- Raw colour hex values live **only** in this package. `pnpm check:hex` fails if a dashboard contains one.
- Text on orange is navy (`text-accent-foreground`), never white. Orange-toned text uses `text-accent-text`.
- The dark theme is provisional until the brand package's full token files are committed (task 111).

After adding this package to an app, restart its dev server. If Turbopack still reports `Can't resolve '@gaarsi/ui-tokens/...'`, stop the server, delete that app's `.next` folder and start it again.
