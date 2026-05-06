# Rule: No eval() or Dynamic Code Execution

## Statement
`eval()`, `new Function()`, `setTimeout/setInterval` with string arguments, and `innerHTML`/`v-html` with user input are prohibited.

## Rationale
Dynamic code execution with user input enables arbitrary code execution attacks.

## Enforcement
- ESLint: `no-eval: "error"`, `no-new-func: "error"`, `no-implied-eval: "error"`
- FORGE assessment: R layer FAILS if detected
- Security audit: flagged as CRITICAL

## Alternatives
- Use JSON.parse() instead of eval() for data parsing
- Use template literals instead of string concatenation for dynamic content
- Use textContent instead of innerHTML for user-provided text
- Use DOMPurify if HTML rendering is absolutely necessary
