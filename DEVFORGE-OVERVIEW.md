# DevForge Framework v1.0.0

## Tu equipo de desarrollo con IA — estructurado, especializado y con control de calidad

---

## Que es DevForge?

DevForge es un **framework multi-agente** que se instala como plugin en cualquier proyecto web. Transforma Claude Code de un asistente generico a un **equipo de ingenieria estructurado** con roles definidos, flujos de trabajo guiados y control de calidad automatico.

En lugar de pedirle a la IA "hazme un login" y esperar lo mejor, DevForge descompone el trabajo en fases con agentes especializados: uno que diseña, otro que implementa, otro que testea, y un quality gate que valida antes de entregar.

---

## Que problema resuelve?

| Sin DevForge | Con DevForge |
|---|---|
| La IA genera codigo generico sin contexto del proyecto | Los agentes leen el stack, patrones y decisiones previas antes de escribir una linea |
| No hay estructura: un prompt largo y esperar | Workflows definidos: discovery → design → implement → test → quality gate |
| Calidad inconsistente: a veces bien, a veces mal | FORGE quality gate evalua 5 dimensiones antes de cada merge |
| Decisiones tecnicas al azar | Protocolo RADAR obliga a evaluar alternativas con pros/contras |
| Se pierde contexto entre sesiones | Sistema de memoria persistente: ADRs, lecciones, patrones, deuda tecnica |
| Un solo "asistente" hace todo | 8 agentes especializados, cada uno experto en su dominio |

---

## Los 8 Agentes Especializados

Cada agente tiene conocimiento profundo de su area y reglas claras de lo que hace y lo que NO hace.

| Agente | Que hace | Nivel de detalle |
|--------|----------|-----------------|
| **@architect** | Diseña la solucion antes de codificar. Selecciona patrones, define contratos entre modulos, produce ADRs y Feature Specs | Conoce Clean Architecture, SOLID, patrones GoF, tiene guias por stack (Next.js, FastAPI, Go, .NET). Usa RADAR para cada decision significativa |
| **@frontend** | Implementa UI profesional: componentes, estilos, accesibilidad, animaciones, responsive | Aplica WCAG 2.2 AA en cada componente. Conoce Tailwind, CSS Modules, state management por contexto, performance (lazy loading, virtualization, Core Web Vitals) |
| **@backend** | APIs robustas, logica de negocio, base de datos, auth, integraciones | REST con validacion Zod/Pydantic, error handling estructurado, JWT + refresh tokens, logging, background jobs, N+1 prevention |
| **@fullstack** | Implementacion rapida end-to-end para features simples | Se activa cuando la feature toca <= 5 archivos. Implementa DB → API → UI en orden. Si la complejidad crece, escala a especialistas |
| **@qa** | Testing y control de calidad. Ejecuta el protocolo FORGE | Genera tests (unit, integration, e2e), analiza coverage, ejecuta quality gate con 30+ checks en 5 dimensiones |
| **@devops** | CI/CD, Docker, deploy, monitoreo | GitHub Actions pipelines, Docker multi-stage, environment management, deployment strategies, health checks |
| **@security** | Auditoria de seguridad y OWASP compliance | Revisa OWASP Top 10 completo, escanea dependencias vulnerables, detecta secrets en codigo, hace threat modeling (STRIDE) |
| **@conductor** | Orquesta cuando la tarea cruza multiples dominios | Determina que agentes se necesitan, en que orden, y pasa contratos estructurados entre ellos. Sintetiza el resultado final |

---

## 10 Comandos de Alto Nivel

Cada comando es un **workflow completo**, no solo una instruccion simple.

### /feature — Construir una feature completa

```
/feature user-profile
```

Lo que pasa internamente:

```
1. @architect pregunta sobre la feature (3 rondas interactivas)
   → Genera acceptance criteria en formato Gherkin
   → Diseña la arquitectura y produce un Feature Spec

2. @architect aplica RADAR si hay decisiones significativas
   → Ej: "avatar en S3 vs en DB?" → analiza 2-3 opciones, elige, documenta ADR

3. @fullstack (o @frontend + @backend) implementa segun el plan
   → Codigo real: migracion DB, endpoints, componentes UI, validacion

4. @qa genera tests desde los acceptance criteria
   → Unit tests, integration tests, coverage report

5. @qa ejecuta FORGE quality gate
   → Evalua: Functionality, Organization, Resilience, Growth-ready, Efficiency
   → Veredicto: FORGED (listo) | TEMPERED (warnings) | RAW (bloqueado)

6. Commit con conventional commits y co-authoring de agentes
```

**Regla de 3 agentes**: Toda feature pasa obligatoriamente por architect + implementador + qa.

### /fix — Bug fix sistematico

```
/fix login-redirect-loop
```

```
1. @qa reproduce el bug y analiza root cause (no solo el sintoma)
2. @fullstack implementa fix minimo (sin refactoring, sin features nuevas)
3. @qa escribe regression test que falla SIN el fix y pasa CON el fix
4. @qa verifica zero regressions en test suite completo
```

### /refactor — Refactoring guiado

```
/refactor src/services/userService.ts
```

```
1. @architect analiza code smells (funciones largas, duplicacion, acoplamiento)
2. @architect planifica pasos incrementales (cada uno verificable con tests)
3. @fullstack ejecuta paso a paso, corriendo tests entre cada cambio
4. @qa verifica: comportamiento preservado + estructura mejorada
```

### /review — Code review multi-perspectiva

```
/review feature/payment-integration
```

```
3 agentes revisan en paralelo:
  @architect → patrones, estructura, decisiones
  @security  → vulnerabilidades, OWASP, secrets
  @qa        → tests, coverage, edge cases

Resultado: reporte unificado con findings por severidad
(Critical = bloquea merge, Warning = tech debt, Suggestion = nice to have)
```

### Otros comandos

| Comando | Que hace |
|---------|----------|
| `/init` | Detecta el stack del proyecto, inicializa la memoria, crea ADR-001 |
| `/test <scope>` | Genera y ejecuta tests (all, changed, archivo, funcion, coverage) |
| `/deploy <env>` | Deploy con pre-flight quality gate y verificacion post-deploy |
| `/audit <type>` | Auditorias: security, performance, accessibility, architecture, full |
| `/status` | Dashboard de salud: tests, coverage, tech debt, dependencias |
| `/doc <scope>` | Genera documentacion: API, componentes, arquitectura, setup, changelog |

---

## FORGE — Quality Gate para Codigo

Antes de que cualquier codigo se considere "listo", pasa por FORGE:

```
F — Functionality    Funciona? Acceptance criteria cumplidos? Tests pasan?
O — Organization     Estructura limpia? Naming correcto? Sin duplicacion?
R — Resilience       Maneja errores? Valida inputs? Sin secrets? Sin inyeccion?
G — Growth-ready     Tiene tests? Es extensible? Interfaces definidas?
E — Efficiency       Sin N+1? Paginacion? Lazy loading? Sin memory leaks?
```

**3 veredictos posibles**:

| Veredicto | Significado | Accion |
|-----------|-------------|--------|
| **FORGED** | Todo pasa | Listo para merge/deploy |
| **TEMPERED** | Solo warnings, sin fails | Proceder con observaciones documentadas |
| **RAW** | Al menos 1 fail | BLOQUEADO. Corregir antes de avanzar |

FORGE se adapta al tipo de cambio (no evalua eficiencia en un bug fix, ni funcionalidad en un refactor).

---

## RADAR — Decisiones Estructuradas

Cuando hay que elegir entre opciones tecnicas (libreria A vs B, patron X vs Y, SQL vs NoSQL), RADAR obliga a pensar antes de actuar:

```
R — Read       Leer contexto: decisiones previas, patrones, lecciones aprendidas
A — Analyze    Generar 2-3 alternativas con pros/contras/riesgo/esfuerzo
D — Decide     Elegir con justificacion explicita y trade-offs reconocidos
A — Act        Implementar incrementalmente con verificacion
R — Report     Documentar como ADR para referencia futura
```

Las decisiones quedan registradas como **Architecture Decision Records (ADRs)** en la memoria del proyecto. Cualquier persona puede entender POR QUE se tomaron las decisiones meses despues.

---

## Sistema de Memoria Persistente

DevForge recuerda. Todo lo significativo queda documentado:

```
devforge/memory/
├── decisions/        ADRs: por que elegimos PostgreSQL, por que usamos Server Actions
├── lessons/          Lecciones: "bcrypt cost 12 es minimo", "nunca fetch en useEffect"
├── patterns/         Patrones adoptados: Repository, Compound Components, etc.
├── tech-debt/        Deuda tecnica: que queda pendiente, severidad, esfuerzo estimado
└── capabilities/     Stack detectado: Next.js 14, TypeScript, Prisma, Vitest
```

Esto significa que:
- El proximo developer que use DevForge en este proyecto tiene el contexto completo
- Los agentes no repiten errores (consultan lecciones antes de actuar)
- Las decisiones no se contradicen (honran ADRs existentes)

---

## Base de Conocimiento Integrada

Los agentes tienen acceso a 7 guias de referencia actualizadas:

| Guia | Contenido |
|------|-----------|
| **Stack Catalog** | Estructura, convenciones y comandos para Next.js, Nuxt, SvelteKit, FastAPI, Go, .NET |
| **Patterns Catalog** | 20+ design patterns con cuando usar cada uno y ejemplos |
| **Testing Playbook** | Piramide de testing, que testear a cada nivel, naming, mocking strategy |
| **Security Checklist** | OWASP Top 10 completo con checks especificos por categoria |
| **Performance Guide** | Core Web Vitals, bundle optimization, DB queries, caching |
| **A11y Standards** | WCAG 2.2 AA checklist completo con ARIA patterns |
| **Git Conventions** | Conventional commits, branching strategy, PR templates |

---

## Stacks Soportados

DevForge auto-detecta el stack del proyecto y adapta su comportamiento:

- **Frontend**: React/Next.js, Vue/Nuxt, Svelte/SvelteKit, Astro, Angular
- **Backend**: Express, Fastify, NestJS, FastAPI, Django, Flask, Go/Gin, .NET
- **Database**: PostgreSQL, MySQL, SQLite, MongoDB + ORMs (Prisma, Drizzle, SQLAlchemy, GORM)
- **Testing**: Jest, Vitest, Playwright, Cypress, pytest, Go test

---

## Guardrails (Reglas que no se negocian)

El framework impone reglas que previenen errores comunes:

**Codigo**:
- Prohibido `any` en TypeScript (usar `unknown` + type guards)
- Funciones max 50 lineas (extraer si excede)
- Sin `console.log` en produccion (usar logger)

**Seguridad**:
- Secrets solo via env vars (nunca en codigo)
- Toda entrada de usuario validada con schema (Zod, Pydantic)
- Prohibido `eval()` y ejecucion dinamica con input de usuario

**Arquitectura**:
- Dependencias siempre hacia adentro (UI → App → Domain → Infra)
- Un modulo, una razon de cambio (SRP)
- APIs publicas siempre versionadas

**Proceso**:
- No merge sin tests passing
- No force push a main/develop
- Commits siguen conventional commits

---

## Instalacion

```bash
# Desde la raiz de tu proyecto:
cd mi-proyecto-web

# Copiar el framework
cp -r /path/to/devforge/.claude/ .claude/
cp /path/to/devforge/CLAUDE.md CLAUDE.md
mkdir -p devforge
cp -r /path/to/devforge/{knowledge,skills,rules,templates,memory} devforge/

# Inicializar
claude
> /init
```

Se instala en 2 minutos. No requiere dependencias adicionales.

---

## Resumen Ejecutivo

| Aspecto | Detalle |
|---------|---------|
| **Que es** | Framework multi-agente para desarrollo web profesional |
| **Para que** | Estructurar el trabajo con IA: diseño → implementacion → testing → quality gate |
| **Agentes** | 8 especialistas: architect, frontend, backend, fullstack, qa, devops, security, conductor |
| **Comandos** | 10 workflows: /feature, /fix, /refactor, /review, /test, /deploy, /audit, /status, /doc, /init |
| **Calidad** | FORGE (quality gate 5 dimensiones) + RADAR (decisiones estructuradas) |
| **Memoria** | ADRs, lecciones, patrones, tech debt — persiste entre sesiones |
| **Stacks** | Next.js, Nuxt, SvelteKit, FastAPI, Express, Go, .NET y mas |
| **Instalacion** | 2 minutos, sin dependencias, en cualquier proyecto existente |
| **Tamaño** | ~65 archivos, ~7,400 lineas de conocimiento especializado |
