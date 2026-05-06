# Accessibility Standards (WCAG 2.2 AA)

## Principles

### 1. Perceivable
- Text alternatives for non-text content (alt text)
- Captions for video/audio content
- Content adaptable to different presentations (responsive)
- Distinguishable content (contrast, don't use color alone)

### 2. Operable
- All functionality via keyboard
- Enough time to read/interact
- No content that causes seizures (no flashing > 3/sec)
- Navigable (skip links, page titles, focus order)

### 3. Understandable
- Readable (language declared, abbreviations explained)
- Predictable (consistent navigation, no unexpected context changes)
- Input assistance (labels, error messages, suggestions)

### 4. Robust
- Compatible with assistive technologies
- Valid HTML
- Name, role, value exposed to accessibility APIs

## Checklist for Components

### Interactive Elements
- [ ] Keyboard accessible (Tab, Enter, Space, Escape, Arrow keys)
- [ ] Visible focus indicator (never outline: none without replacement)
- [ ] Minimum touch target 44x44px
- [ ] Click/tap and keyboard produce same result

### Images
- [ ] Informative images: descriptive alt text
- [ ] Decorative images: alt="" (empty alt)
- [ ] Complex images: long description or figure caption
- [ ] SVG icons: aria-label or title element

### Forms
- [ ] Every input has associated label (for/id or wrapping label)
- [ ] Required fields: aria-required="true" + visual indicator
- [ ] Error messages: aria-describedby linking error to input
- [ ] Autocomplete on relevant fields (name, email, tel, address)
- [ ] Logical tab order

### Color and Contrast
- [ ] Text contrast: 4.5:1 (normal text), 3:1 (large text >= 18px or 14px bold)
- [ ] UI component contrast: 3:1 against background
- [ ] Information not conveyed by color alone (add icons, text, patterns)

### Dynamic Content
- [ ] Status messages: aria-live="polite" or role="status"
- [ ] Alerts: role="alert" or aria-live="assertive"
- [ ] Loading states: aria-busy="true" + screen reader text
- [ ] Content changes announced appropriately

### Modals and Dialogs
- [ ] role="dialog" + aria-modal="true"
- [ ] aria-labelledby pointing to dialog title
- [ ] Focus trapped within dialog
- [ ] Focus moves to dialog on open
- [ ] Focus returns to trigger on close
- [ ] Escape key closes dialog

### Navigation
- [ ] Skip to main content link
- [ ] Page title describes current page
- [ ] Headings hierarchy (h1 → h2 → h3, no skipping)
- [ ] Breadcrumbs have aria-label="Breadcrumb"
- [ ] Current page indicated in navigation (aria-current="page")

### Tables
- [ ] Data tables have caption or aria-label
- [ ] Header cells use th with scope
- [ ] Complex tables use headers/id associations

## Testing Tools

- **Screen reader**: VoiceOver (Mac), NVDA (Windows), TalkBack (Android)
- **Keyboard**: Tab through entire page, verify all interactions work
- **Contrast**: axe DevTools, Colour Contrast Analyser
- **Automated**: axe-core, Lighthouse accessibility audit, pa11y
- **Manual**: Check with zoom 200%, check with reduced motion
