# Default web styling profile: Tailwind CSS

Use Tailwind CSS as the default styling system for a new web UI when the approved stack and browser targets are compatible. Do not apply this profile to non-web projects, projects with an established styling system, or products whose browser requirements conflict with the adopted Tailwind version.

## Version policy

- Use the current stable Tailwind CSS major supported by the selected framework.
- For a new Vite application, use Tailwind CSS v4 with the first-party `@tailwindcss/vite` plugin.
- Pin through the project lockfile. Do not assume an unversioned global installation.
- Do not use Tailwind v3 initialization instructions in a v4 project.
- Do not add PostCSS, Autoprefixer, or a JavaScript `tailwind.config` file unless an approved requirement needs them.
- Never use the Play CDN in a production application.

## Vite integration

Install the build packages with the project's package manager:

```text
npm install tailwindcss @tailwindcss/vite
```

Register the plugin alongside the framework plugin:

```ts
import tailwindcss from '@tailwindcss/vite';
import { defineConfig } from 'vite';

export default defineConfig({
  plugins: [tailwindcss()],
});
```

Import Tailwind from the application stylesheet:

```css
@import 'tailwindcss';
```

The actual Vite configuration may contain additional plugins. Preserve their required order and behaviour.

## Design-system rules

- Define durable product tokens with CSS theme variables instead of repeating arbitrary values.
- Prefer semantic token names that describe product intent.
- Use mobile-first responsive variants.
- Preserve visible focus, sufficient contrast, keyboard operation, reduced-motion preferences, zoom, and text reflow.
- Keep semantic HTML and accessibility behaviour independent of visual utilities.
- Extract a component or variant abstraction only after a real repeated pattern exists.
- Do not adopt a component library, class-merging package, or variant framework automatically. Add one only for an approved need.
- Treat arbitrary values as exceptions. Repeated arbitrary values indicate a missing token or component rule.

## Class-detection rules

Tailwind scans source text. Every utility must exist as a complete, statically detectable string.

Do not construct utilities dynamically:

```tsx
const className = `bg-${colour}-600`;
```

Map variants to complete class strings:

```tsx
const colourClasses = {
  primary: 'bg-blue-600 text-white hover:bg-blue-500',
  danger: 'bg-red-600 text-white hover:bg-red-500',
} as const;
```

- Use `@source` or `source()` only when automatic detection cannot see an approved source, such as an external component package or a monorepo workspace.
- Do not safelist broad class ranges to hide incorrect source boundaries.
- Exclude generated, legacy, or irrelevant sources when scan cost becomes material.

## Architecture boundary

- Keep global CSS limited to Tailwind import, tokens, base element policy, and genuinely global behaviour.
- Keep feature-specific visual decisions with the owning component or feature.
- Do not use utility classes to bypass module ownership or duplicate product components.
- Do not mix Tailwind with a second general-purpose styling system without an explicit migration or interoperability decision.

## Required verification

When Tailwind is adopted, require evidence that:

1. the development server renders Tailwind utilities;
2. the production build contains the expected generated styles;
3. a browser test observes at least one stable Tailwind-derived computed style, proving that plugin registration, CSS import, and source detection are effective;
4. representative mobile and desktop layouts pass browser tests;
5. keyboard focus and relevant reduced-motion behaviour remain visible;
6. the production artifact does not load Tailwind from a CDN;
7. the generated CSS remains within the approved asset budget.

Use a safe control probe by temporarily breaking the Tailwind CSS import or source visibility and proving that the browser assertion fails. Remove the probe and require a clean pass before completion.

## Completion evidence

Record:

- installed Tailwind and integration versions;
- framework integration path;
- application stylesheet path;
- token location;
- browser-test evidence;
- production CSS size;
- any explicit source directives or compatibility exceptions.
