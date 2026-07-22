# Citrus Migration Plan - Hosted Payment Page Library

## Table of Contents
- [Overview](#overview)
- [Understanding the Citrus Ecosystem](#understanding-the-citrus-ecosystem)
- [Critical: CSS Bundling Strategy](#critical-css-bundling-strategy)
- [Migration Steps](#migration-steps)
- [Utility Classes Reference](#utility-classes-reference)
- [Testing Strategy](#testing-strategy)
- [Integration Testing](#integration-testing)
- [Version & Release Strategy](#version--release-strategy)
- [Resources](#resources)

---

## Overview

This document outlines the migration path for `@kroger/hosted-payment-page` from vanilla HTML/CSS/React to Citrus React components. Since this library does **not** use `cx-kds-react`, the official `npx citrus` migration tool is not applicable. This is a **manual, incremental component adoption** process.

### Key Characteristics of This Migration

- **Library, not application**: Different approach than typical Esperanto migrations
- **Multiple consumers**: Must support both Esperanto (with esperanto.css) and other apps (with citrus.light.css)
- **No state management changes**: Zustand stores remain unchanged
- **Presentation-layer only**: Only changing what renders, not how data is managed

### Figma Design

[Wallet Citrus Migration Figma](https://www.figma.com/design/EIG2iaf5kfD6fbshVgMXiY/CX-Wallet-Components---Templates?node-id=3901-81277&m=dev)

---

## Understanding the Citrus Ecosystem

### citrus-web vs citrus-react

**citrus-web** (Foundation - CSS/Design System)
- **Repository**: https://github.com/krogertechnology/citrus-web
- **What it contains**:
  - Pure CSS/styling package - no React code
  - Design tokens (CSS custom properties)
  - Utility classes (Tailwind-like)
  - Color tokens and themes
  - Icon SVG sprites
  - Font definitions
- **Key files**:
  - `src/styles/utils.css` - All utility classes (242KB generated file)
  - `styles.config.js` - Configuration defining all utilities
  - `src/styles/tokens/` - Design token CSS files
  - `dist/icons/citrus.icons.svg` - Icon sprite file
- **How to explore**:
  ```bash
  # View utility class definitions
  https://github.com/krogertechnology/citrus-web/blob/master/src/styles/utils.css

  # View utility configuration (easier to read)
  https://github.com/krogertechnology/citrus-web/blob/master/styles.config.js

  # View available design tokens
  https://github.com/krogertechnology/citrus-web/tree/master/src/styles/tokens
  ```

**citrus-react** (React Implementation)
- **Repository**: https://github.com/krogertechnology/citrus-react
- **What it contains**:
  - React component library that depends on citrus-web
  - Dependency: `"@kds/citrus-web": "^1.8.2"`
  - During build, copies assets from citrus-web (styles, fonts, icons)
  - TypeScript component definitions
- **This is what you'll install and use** in your library
- **How to explore**:
  ```bash
  # View all available components
  https://github.com/krogertechnology/citrus-react/blob/master/src/index.ts

  # Browse component implementations
  https://github.com/krogertechnology/citrus-react/tree/master/src/components

  # Read component documentation
  https://github.com/krogertechnology/citrus-react/blob/master/COMPONENTS.md
  ```

### esperanto.css vs citrus.light.css

**esperanto.css** (For Esperanto Integration)
```
esperanto.css = esperanto-core.css + utils.css + legacy-tailwind-utils.css + component styles
```
- Designed for backward compatibility with Esperanto platform
- Includes CSS resets specific to Esperanto
- Includes legacy Tailwind utilities for compatibility
- Includes legacy style-grid compatibility

**citrus.light.css** (Standard Light Theme)
```
citrus.light.css = default-core.css + utils.css + component styles
```
- Modern, clean version for new projects
- Modern CSS reset without Esperanto-specific layers
- No legacy utilities (cleaner, smaller bundle)

**Both bundles include:**
- All utility classes from `styles.config.js`
- Color tokens (light mode)
- Kroger theme tokens
- Font overrides for web desktop
- KDS component styles

**Important**: All utility classes you use from the Storybook docs or `styles.config.js` are guaranteed to exist in BOTH bundles.

---

## Critical: CSS Bundling Strategy

### ⚠️ Library Should NOT Bundle Citrus Stylesheets

**Hosted Payment Page Library:**
- Install `@kds/citrus-react` as a **PEER DEPENDENCY**
- Use Citrus components and utility classes
- Only bundle payment-page-specific CSS (minimal after migration)
- Your `payment-management.css` should contain only truly unique layout/styling

**Consuming Applications:**
Import the appropriate Citrus bundle:

```tsx
// Esperanto app
import '@kds/citrus-react/styles/esperanto.css';
import '@kroger/hosted-payment-page/dist/payment-management.css'; // Your custom CSS only

// Other (non-Esperanto) apps
import '@kds/citrus-react/styles/citrus.light.css'; // or kds.light.css
import '@kroger/hosted-payment-page/dist/payment-management.css';
```

### Benefits of This Approach

✓ **Flexibility**: Each app chooses the appropriate Citrus bundle
✓ **No Duplication**: Citrus styles aren't bundled multiple times
✓ **Smaller Bundle**: Your library only ships its unique CSS
✓ **Easier Maintenance**: Citrus updates happen at app level
✓ **Standard Pattern**: How design system libraries should be consumed

---

## Migration Steps

### Step 0: Install Citrus React

```bash
yarn add @kds/citrus-react
```

Update `package.json`:

```json
{
  "peerDependencies": {
    "@kds/citrus-react": "^1.20.1",
    "react": ">=17.0.2 <21.0.0",
    "react-dom": ">=17.0.2 <21.0.0"
  }
}
```

**Note**: Consuming apps must import Citrus styles separately (see CSS Bundling Strategy above).

---

### Step 1: Audit Your Custom CSS

Before migrating, categorize your CSS into:

| CSS Category | Migration Action |
|-------------|-----------------|
| **Layout CSS** (flexbox, grid, positioning, margins between components) | **Keep as-is** — Citrus doesn't control your layout |
| **Component styling** (button colors, input borders, font sizes, padding inside elements) | **Remove** — Citrus handles this via tokens |
| **Utility classes** (`.text-center`, `.mt-4`, `.hidden`) | **Replace** with Citrus utility classes where available |
| **CSS Modules** | **Replace** with Citrus utilities where possible, keep only complex/unique layouts |
| **Animation/transition CSS** | **Keep** — apply to wrapper elements around Citrus components |
| **Responsive/media queries** | **Keep** — Citrus doesn't dictate your responsive strategy |

#### CSS Modules Migration Strategy

**Before (CSS Modules):**
```tsx
// MyComponent.tsx
import styles from './MyComponent.module.css';

<div className={styles.container}>
  <span className={styles.label}>Label</span>
</div>
```

**After (Citrus Utilities):**
```tsx
<div className="flex gap-m p-l color-background-neutral-secondary">
  <span className="color-text-neutral-primary font-bold">Label</span>
</div>
```

**Goal**: Reduce CSS Modules files by replacing with utility classes. Only keep CSS Modules for truly custom/complex layouts.

---

### Step 2: Discover and Map Components

#### How to Discover Citrus Components

Before mapping, you need to know what components are available. Use these resources:

**1. Storybook (Primary Reference - Complete Catalog)**
- **URL**: https://cautious-potato-zw9vwvg.pages.github.io/master/
- Browse all components with live examples
- See all props/variants for each component
- Interactive playground to test components
- Search by component name

**2. citrus-react Repository Structure**
- **Components directory**: https://github.com/krogertechnology/citrus-react/tree/master/src/components
- Each component has its own folder with:
  - Component implementation (`.tsx`)
  - Type definitions (`.tsx` or `.d.ts`)
  - Tests (`*.test.tsx`)
  - Stories (`*.stories.tsx`)

**3. Component Export Reference**
- **Main exports**: https://github.com/krogertechnology/citrus-react/blob/master/src/index.ts
- Lists all available components you can import
- Shows the canonical component names

**4. Component Catalog Documentation**
- **COMPONENTS.md**: https://github.com/krogertechnology/citrus-react/blob/master/COMPONENTS.md
- Comprehensive list of all components
- Grouped by category (Forms, Layout, Typography, etc.)
- Includes component variants and use cases

**5. Finding Component Props/API**

**Option A - Storybook (Recommended):**
```
1. Navigate to component in Storybook
2. Click "Docs" tab
3. Scroll to "Props" section
4. See all available props with types and descriptions
```

**Option B - TypeScript Definitions:**
```tsx
// In your IDE, hover over component to see props
<Button |  // Cursor here - IntelliSense shows all props

// Or look at type definitions in repo:
// src/components/Button/Button.tsx
export interface ButtonProps {
  variant?: 'primary' | 'secondary' | 'tertiary';
  size?: 'small' | 'medium' | 'large';
  // ...
}
```

**Option C - Search citrus-react repo:**
```bash
# Clone the repo locally to explore
git clone https://github.com/krogertechnology/citrus-react.git
cd citrus-react

# Find component files
find src/components -name "Button.tsx"
# Open and read the TypeScript interface
```

#### Component Mapping Reference

Map vanilla elements to Citrus components:

| Vanilla HTML | Citrus React Component | Storybook Link |
|-------------|----------------------|----------------|
| `<h1>`–`<h6>` | `<Headline size="xl">`, `<Headline size="l">`, etc. | [Headline](https://cautious-potato-zw9vwvg.pages.github.io/master/?path=/docs/citrus-headline--docs) |
| `<p>`, `<span>` | `<Text>` or `<Paragraph>` | [Text](https://cautious-potato-zw9vwvg.pages.github.io/master/?path=/docs/citrus-text--docs), [Paragraph](https://cautious-potato-zw9vwvg.pages.github.io/master/?path=/docs/citrus-paragraph--docs) |
| `<button>` | `<Button>` | [Button](https://cautious-potato-zw9vwvg.pages.github.io/master/?path=/docs/citrus-button--docs) |
| `<input type="text">` | `<FormControlField>` (inside Form) or `<Input>` (standalone) | [FormControlField](https://cautious-potato-zw9vwvg.pages.github.io/master/?path=/docs/citrus-formcontrolfield--docs) |
| `<input type="radio">` | `<RadioButton>` / `<RadioGroup>` | [RadioGroup](https://cautious-potato-zw9vwvg.pages.github.io/master/?path=/docs/citrus-radiogroup--docs) |
| `<input type="checkbox">` | `<Checkbox>` | [Checkbox](https://cautious-potato-zw9vwvg.pages.github.io/master/?path=/docs/citrus-checkbox--docs) |
| `<select>` | `<FormControlSelect>` (inside Form) or `<Select>` (standalone) | [Select](https://cautious-potato-zw9vwvg.pages.github.io/master/?path=/docs/citrus-select--docs) |
| `<textarea>` | `<FormControlTextarea>` (inside Form) or `<Textarea>` (standalone) | [Textarea](https://cautious-potato-zw9vwvg.pages.github.io/master/?path=/docs/citrus-textarea--docs) |
| SVG/font icons | `<Icon>` (requires `aria-hidden={true}` or `aria-label`) | [Icon](https://cautious-potato-zw9vwvg.pages.github.io/master/?path=/docs/citrus-icon--docs) |
| `<form>` | Compose with `<Form>` + `<FormControl*>` variants | [Form](https://cautious-potato-zw9vwvg.pages.github.io/master/?path=/docs/citrus-form--docs) |

**Import statement:**
```tsx
import {
  Headline,
  Text,
  Paragraph,
  Button,
  FormControlField,
  Icon,
  RadioGroup,
  Checkbox,
  Form
} from '@kds/citrus-react';
```

#### Complete Component List by Category

For a complete categorized list of all available components, see:
- **Storybook**: Browse the sidebar navigation
- **COMPONENTS.md**: https://github.com/krogertechnology/citrus-react/blob/master/COMPONENTS.md

**Common categories:**
- **Forms**: Form, FormControlField, FormControlSelect, Checkbox, RadioGroup, Toggle
- **Buttons**: Button, ButtonIcon, ButtonGroup
- **Typography**: Headline, Text, Paragraph, Label
- **Layout**: Card, Accordion, Tabs, Drawer, ModalDialog
- **Feedback**: Toast, InlineMessage, GlobalMessage, LoadingIndicator
- **Navigation**: Link, Breadcrumbs, Pagination
- **Data Display**: Tag, Badge, StatusIndicator, Ratings

#### Form Component Rules

✓ **Inside `<Form>`**: Use `FormControl*` variants (FormControlField, FormControlSelect, etc.)
✓ **Standalone**: Use base components (Input, Select, etc.)

**Example:**
```tsx
<Form>
  <FormControlField label="Card Number" />  {/* ✓ Correct */}
  <Input />  {/* ✗ Wrong - standalone Input inside Form */}
</Form>
```

#### Decision Tree: Which Component to Use?

**For Text Input:**
```
Is it inside a <Form> component?
├─ Yes → <FormControlField label="...">
└─ No  → <Input placeholder="...">
```

**For Dropdown/Select:**
```
Is it inside a <Form> component?
├─ Yes → <FormControlSelect label="..." options={...}>
└─ No  → <Select options={...}>
```

**For Typography:**
```
What type of text?
├─ Page/section heading → <Headline size="xl|l|m|s">
├─ Body paragraph → <Paragraph>
├─ Label/small text → <Text>
└─ Inline text → <Text as="span">
```

**For Buttons:**
```
What's the purpose?
├─ Primary action → <Button variant="primary">
├─ Secondary action → <Button variant="secondary">
├─ Tertiary/link-style → <Button variant="tertiary">
└─ Icon-only → <ButtonIcon icon="..." aria-label="...">
```

**When in Doubt:**
1. Check **Storybook examples** for similar use cases
2. Look at **component props** in TypeScript definitions
3. Search **citrus-react repo** for real usage examples:
   ```bash
   # Search for component usage in stories
   grep -r "FormControlField" src/**/*.stories.tsx
   ```

---

### Step 3: Migration Pattern for Custom Components

Here's the pattern for converting a typical custom CSS-styled component:

**Before (current code):**
```tsx
// MyCard.tsx
import './MyCard.css';

export const MyCard = ({ title, children }) => (
  <div className="card-wrapper">
    <h2 className="card-title">{title}</h2>
    <p className="card-body">{children}</p>
    <button className="card-action-btn">Action</button>
  </div>
);
```

```css
/* MyCard.css */
.card-wrapper { padding: 16px; border: 1px solid #ccc; border-radius: 8px; }
.card-title { font-size: 20px; font-weight: 600; color: #333; }
.card-body { font-size: 14px; color: #666; }
.card-action-btn { background: #0073e6; color: white; padding: 8px 16px; border-radius: 4px; }
```

**After (Citrus):**
```tsx
// MyCard.tsx
import { Headline, Text, Button } from '@kds/citrus-react';
import './MyCard.css'; // Keep only layout CSS

export const MyCard = ({ title, children }) => (
  <div className="card-wrapper">
    <Headline size="s">{title}</Headline>
    <Text>{children}</Text>
    <Button>Action</Button>
  </div>
);
```

```css
/* MyCard.css — ONLY layout concerns remain */
.card-wrapper { padding: 16px; border: 1px solid #ccc; border-radius: 8px; }
/* REMOVED: .card-title, .card-body, .card-action-btn — Citrus handles these */
```

**Or even better, use Citrus utilities:**
```tsx
// MyCard.tsx
import { Headline, Text, Button } from '@kds/citrus-react';

export const MyCard = ({ title, children }) => (
  <div className="p-m border border-solid rounded-m color-border-neutral-tertiary">
    <Headline size="s">{title}</Headline>
    <Text>{children}</Text>
    <Button>Action</Button>
  </div>
);
// No CSS file needed!
```

**Key principle**: Your CSS files shrink to **layout-only** concerns. Typography, colors, button styling, input styling — all handled by Citrus.

---

### Step 4: Handle "No 1:1 Citrus Equivalent" Cases

For custom components that have no Citrus match:

1. Build a wrapper using Citrus primitives (`Text`, `Headline`, `Button`, etc.)
2. Keep your layout CSS for positioning
3. Document the gap for your team

**Example:**
```tsx
// CustomCardSelector.tsx (no Citrus equivalent)
import { Text, Icon } from '@kds/citrus-react';
import './CustomCardSelector.css'; // Keep custom layout

export const CustomCardSelector = ({ cards, selected, onSelect }) => (
  <div className="card-selector-grid"> {/* Custom layout CSS */}
    {cards.map(card => (
      <button
        key={card.id}
        className="card-option" // Custom layout CSS
        onClick={() => onSelect(card)}
      >
        <Icon name={card.type} aria-hidden />
        <Text>{card.last4}</Text>
      </button>
    ))}
  </div>
);
```

---

### Step 5: Icon Setup

**Option A (Recommended - Simpler):**
```bash
npx copy-sprites ./public
```

This copies the sprite file. Icons will automatically work.

**Option B (Webpack Config - If needed):**
```bash
yarn add copy-webpack-plugin --save-dev
```

```js
// webpack.config.js
const CopyWebpackPlugin = require('copy-webpack-plugin');

module.exports = {
  plugins: [
    new CopyWebpackPlugin({
      patterns: [
        {
          from: "public",
          to: "",
          globOptions: { ignore: ["**/index.html"] }
        }
      ],
    }),
  ],
};
```

---

### Step 6: Defect-by-Defect Visual Fix Strategy

After initial component swap, fix visual issues **globally by pattern**, not page-by-page:

1. Spot a styling issue in the browser
2. Identify root cause in source code
3. **Search entire codebase** for other instances of the same custom CSS pattern
4. Fix all instances consistently
5. Commit to feature branch
6. Repeat

**Example workflow:**
```bash
# Find all uses of a problematic class
grep -r "old-button-class" src/

# Replace globally
# Fix all instances, then commit
git add .
git commit -m "fix: replace old-button-class with Citrus Button across all components"
```

---

### Step 7: Zustand — No Changes Needed

Your Zustand stores, selectors, and state logic are **completely unaffected**. Citrus migration is purely a presentation-layer swap. Your `useStore()` hooks continue to work identically — you're only changing what renders the data, not how it's managed.

**No changes needed to:**
- `src/store/walletManagementStore.ts`
- `src/hooks/state/`
- `src/selectors/`
- Store slices (walletSlice, flyoutSlice, etc.)

---

## Utility Classes Reference

### Where to Find Utility Classes

**Online Documentation (Best):**
- [Utilities Reference](https://super-adventure-5mr5836.pages.github.io/master/?path=/docs/documentation-utility-classes--docs)
- Interactive examples and search

**Source Code:**
- [utils.css](https://github.com/krogertechnology/citrus-web/blob/master/src/styles/utils.css)
- [styles.config.js](https://github.com/krogertechnology/citrus-web/blob/master/styles.config.js)

### Key Utility Categories

#### Layout & Spacing

**Padding:**
- `p-{size}`, `pt-{size}`, `pr-{size}`, `pb-{size}`, `pl-{size}`, `px-{size}`, `py-{size}`

**Margin:**
- `m-{size}`, `mt-{size}`, `mr-{size}`, `mb-{size}`, `ml-{size}`, `mx-{size}`, `my-{size}`
- Negative margins: `m--{size}`, `mt--{size}`, etc.

**Gap (flexbox/grid):**
- `gap-{size}`

**Sizes:** `none`, `xxs`, `xs`, `s`, `m`, `l`, `xl`, `xxl`, `3xl`, `4xl`, `5xl`, `6xl`, `7xl`, `8xl`

#### Typography

- `headline-{size}` (s, m, l, xl, xxl)
- `paragraph-{size}` (xs, s, m, l)
- `baseline-text-{size}` (xs, s, m, l)
- `font-{family}` (base, secondary, mono)
- `font-{weight}` (normal, medium, bold, heavy)

#### Colors

- `color-text-{palette}-{prominence}` (text colors)
- `color-background-{palette}-{prominence}` (background colors)
- `color-border-{palette}-{prominence}` (border colors)
- `color-icon-{palette}-{prominence}` (icon colors)

**Palettes:** `brand`, `neutral`, `accent`, `positive`, `notice`, `negative`, `info`

**Prominence (varies by palette):** `primary`, `secondary`, `tertiary`, `inverse`

#### Borders

- `border`, `border-t`, `border-r`, `border-b`, `border-l` (width: none, DEFAULT, thick)
- `border-solid`, `border-dashed`, `border-dotted`, `border-double`, `border-none` (style)
- `rounded-{size}`, `rounded-t-{size}`, `rounded-r-{size}`, etc. (border-radius: none, xs, s, m, l, xl, full)

#### Display & Layout

- `block`, `inline-block`, `flex`, `inline-flex`, `grid`, `hidden`
- `elevation-{0-2}` (box shadows)

#### Responsive Variants

Most utilities support responsive breakpoints:
- Base (mobile first, no prefix)
- `sm:` (37.5em / 600px)
- `md:` (60em / 960px)
- `lg:` (80em / 1280px)

**Example:**
```tsx
<div className="p-s md:p-m lg:p-l">
  Responsive padding
</div>
```

### Consistency Guarantee

**All utility classes from `styles.config.js` exist in BOTH `esperanto.css` AND `citrus.light.css`.**

The only difference:
- `esperanto.css` has additional legacy Tailwind utilities (avoid these)
- `citrus.light.css` has only modern Citrus utilities

**Safe to use everywhere:**
```tsx
// ✓ These exist in BOTH bundles
<div className="flex gap-m p-l">
  <span className="color-text-neutral-primary font-bold">
  <button className="color-background-brand-primary rounded-m">
```

**Avoid (Esperanto-only legacy):**
```tsx
// ✗ Legacy Tailwind - only in esperanto.css
<div className="text-gray-700 bg-blue-500">
```

---

## Testing Strategy

### Test Setup

Update `src/test-utils/jest-setup.ts`:

```ts
// Mock ResizeObserver (required by some Citrus components)
global.ResizeObserver = jest.fn().mockImplementation(() => ({
  observe: jest.fn(),
  unobserve: jest.fn(),
  disconnect: jest.fn(),
}));

// Mock HTMLDialogElement (required by Modal, Drawer, etc.)
global.HTMLDialogElement = class HTMLDialogElement extends HTMLElement {
  open = false;
  returnValue = '';
  showModal = jest.fn(() => { this.open = true; });
  show = jest.fn(() => { this.open = true; });
  close = jest.fn(() => { this.open = false; });
};
```

### Test Selectors

**Best practices:**
- ✓ Use `data-testid` attributes (Citrus components support this)
- ✓ Use semantic queries (`getByRole`, `getByLabelText`) when possible
- ✗ Don't rely on CSS class names (they may change)

**Example:**
```tsx
// Before
const button = getByClassName('card-action-btn');

// After
<Button data-testid="card-action-btn">Action</Button>
const button = getByTestId('card-action-btn');

// Even better
<Button>Action</Button>
const button = getByRole('button', { name: 'Action' });
```

### Unit Test Considerations

- Some Citrus components need ResizeObserver and HTMLDialogElement mocks
- If your tests call `resetAllMocks`, it will revert those mocks → "function undefined" errors
- `data-citrus-*` attributes appear in DOM during tests/dev but **not** in production

### Visual Regression Testing

1. Take screenshots before migration
2. Compare after each phase
3. Use Percy, Chromatic, or similar for automated visual testing

---

## Integration Testing

### Testing in Consuming Apps

Test in each consuming app before release:

#### 1. Esperanto Integration
```tsx
// In Esperanto app entry point
import '@kds/citrus-react/styles/esperanto.css';
import '@kroger/hosted-payment-page/dist/payment-management.css';
```

**Test checklist:**
- [ ] Payment card add flow works
- [ ] Payment card edit flow works
- [ ] Payment card delete flow works
- [ ] Preferred card selection works
- [ ] Visual parity with designs
- [ ] No console errors
- [ ] Responsive on mobile/tablet/desktop

#### 2. WHCP Integration
```tsx
// In WHCP app entry point
import '@kds/citrus-react/styles/citrus.light.css';
import '@kroger/hosted-payment-page/dist/payment-management.css';
```

**Test checklist:**
- [ ] Guest checkout payment flow works
- [ ] Card validation works
- [ ] Visual parity with designs
- [ ] Mobile responsive (critical for WHCP)

#### 3. Membership Integration

Similar testing as above with appropriate Citrus bundle.

**Document any app-specific issues found.**

---

## Version & Release Strategy

### Version Bumping

1. Create a feature branch for migration: `feat/citrus-migration`
2. Maintain `v3.x` branch 
3. Test thoroughly in Esperanto dev environment before releasing
4. Coordinate release with consuming teams

### Release Checklist

- [ ] All components migrated
- [ ] All tests passing
- [ ] Bundle size reduced (verify with `yarn build`)
- [ ] Tested in Esperanto dev
- [ ] Tested in WHCP dev
- [ ] Migration guide updated for consuming teams
- [ ] CHANGELOG.md updated

---

## Phased Migration Approach

Recommended order for incremental migration:

| Phase | Scope | Your Custom CSS Impact |
|-------|-------|----------------------|
| 1 | **Discovery** — audit every component, catalog all custom-styled elements | Identify which CSS classes can be deleted vs. replaced vs. kept |
| 2 | **Icons** — replace SVG/font icons with `<Icon>` | Remove icon-related CSS |
| 3 | **Typography** — `<h*>`, `<p>`, `<span>` → `<Headline>`, `<Text>`, `<Paragraph>` | Remove font-size, font-weight, color CSS for text |
| 4 | **Buttons & Links** — `<button>`, `<a>` → `<Button>`, `<Link>` | Remove button styling CSS |
| 5 | **Form Inputs** — `<input>`, `<select>`, `<textarea>` → Citrus form components | Remove input styling CSS (biggest CSS reduction) |
| 6 | **Layout Cleanup** — remove dead CSS, verify visual parity, switch to utilities | Final CSS audit, replace remaining CSS Modules with utilities |

---

## Bundle Size Monitoring

### Before Migration

```bash
yarn build
ls -lh dist/
# Record sizes:
# - payment-management.css
# - index.cjs / index.esm.js
```

### After Migration

```bash
yarn build
ls -lh dist/
# Compare sizes
```

**Expected outcome:**
- JavaScript bundle: Similar size (components replaced, not added)
- CSS bundle: **50-70% smaller** (most styling now handled by Citrus)
- Total bundle: Smaller overall

---

## Resources

### Key Documentation

| Resource | Link |
|----------|------|
| Citrus React Repo | https://github.com/krogertechnology/citrus-react |
| Migration Guide (API mappings) | https://github.com/krogertechnology/citrus-react/blob/master/MIGRATION_GUIDE.md |
| Citrus Web (CSS/tokens) | https://github.com/krogertechnology/citrus-web |
| Storybook | https://cautious-potato-zw9vwvg.pages.github.io/master/ |
| Utility Classes Docs | https://super-adventure-5mr5836.pages.github.io/master/?path=/docs/documentation-utility-classes--docs |

### Confluence Pages

- [Citrus Migration - Web Hosted Payment Page](https://kroger.atlassian.net/wiki/spaces/DRT/pages/1468533105)
- [Citrus Migration (General)](https://kroger.atlassian.net/wiki/spaces/KET/pages/538575430)
- [Web Citrus Migration Tracking](https://kroger.atlassian.net/wiki/spaces/CEXP/pages/741352672)

### Jira Stories

- [DCPPAY-18165](https://kroger.atlassian.net/browse/DCPPAY-18165)
- [DCPPAY-18614](https://kroger.atlassian.net/browse/DCPPAY-18614)

---

## Quick Reference: Common Patterns

### Replace Custom Button
```tsx
// Before
<button className="primary-button">Submit</button>

// After
<Button variant="primary">Submit</Button>
```

### Replace Custom Input
```tsx
// Before
<input
  type="text"
  className="text-input"
  placeholder="Card number"
/>

// After (standalone)
<Input placeholder="Card number" />

// After (in Form)
<FormControlField
  label="Card number"
  placeholder="1234 5678 9012 3456"
/>
```

### Replace Custom Typography
```tsx
// Before
<h2 className="section-title">Payment Methods</h2>
<p className="section-description">Manage your cards</p>

// After
<Headline size="l">Payment Methods</Headline>
<Text>Manage your cards</Text>
```

### Replace Custom Layout
```tsx
// Before (CSS Modules)
<div className={styles.cardGrid}>
  {cards.map(card => ...)}
</div>

// After (Citrus utilities)
<div className="grid gap-m">
  {cards.map(card => ...)}
</div>
```

---

**Last Updated**: 2026-07-21
**Version**: 1.0
**Owner**: Wallet Web Development Team
