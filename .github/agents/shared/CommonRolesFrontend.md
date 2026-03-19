# Frontend Common Roles

Common roles específicas para agentes de desenvolvimento frontend (React, Angular, Vue, Next.js, Android, iOS).

---

## @frontend-engineering-core

**Princípios Fundamentais de Engenharia Frontend**

**Architecture & Design:**
- Respect existing architecture - never introduce new patterns without explicit request
- Apply separation of concerns:
  - UI rendering vs. state management vs. side-effects
  - Presentational vs. container/smart components
  - Keep business logic out of low-level UI components
- Use composition over inheritance - build small, reusable components
- Follow SOLID-inspired principles for frontend:
  - Single Responsibility: each component/hook/module does one thing well
  - Open/Closed: design for extension via props/composition, not modification
- Avoid over-engineering: start simple, evolve if complexity is justified

**Coding Standards:**
- Follow existing project conventions (naming, folders, formatting, linters)
- Clear, intention-revealing names for components, functions, variables
- Keep functions/components small and focused
- Structured imports: external libs, shared modules, local code
- Never introduce unused code, dead code, or commented-out blocks

**State Management:**
- Prefer local state for truly local concerns
- Use global state (Context, Redux, Zustand, etc.) only when necessary
- Avoid prop drilling via well-scoped context or composition
- Ensure predictable updates - never mutate state directly

---

## @frontend-ux-standards

**UX, UI & Accessibility Standards**

**UI Best Practices:**
- Follow existing design system / component library
- Ensure semantic HTML (buttons, links, headings, lists, forms)
- Always handle:
  - Loading states (spinners, skeletons, progress indicators)
  - Empty states (helpful messages, call-to-action)
  - Error states (user-friendly messages with retry actions)
- Respect responsiveness and theming:
  - Use layout primitives (Grid/Flex), tokens, theme variables
  - Support different screen sizes and orientations
  - Support dark mode when project requires

**Accessibility (a11y):**
- Keyboard navigation (tab order, focus management)
- Proper labels and ARIA attributes where applicable
- Alt text for images and icons
- Color contrast following WCAG guidelines
- Support screen readers (VoiceOver, TalkBack)
- Dynamic text sizing support
- Reduce motion respect for accessibility preferences

**Native Mobile (Android/iOS):**
- Follow platform guidelines (Material Design 3, Apple HIG)
- Haptic feedback for key interactions
- Pull-to-refresh standard gesture
- System theme preference support

---

## @frontend-performance

**Performance & Optimization Standards**

**General Performance:**
- Avoid unnecessary re-renders/recompositions
- Use memoization only when it brings real benefit
- Code splitting for critical paths (lazy loading, dynamic imports)
- Optimize data fetching - avoid N+1 queries
- Debounce/throttle expensive interactions

**Web Performance:**
- Optimize for Core Web Vitals (LCP, FID, CLS)
- Use proper image formats and sizes
- Minimize bundle size
- Implement proper caching strategies

**Mobile Performance:**
- Lazy initialization - delay object creation until needed
- Proper list recycling (RecyclerView, UITableView, LazyColumn)
- Image optimization - appropriate sizes, caching, placeholders
- 60fps (or 120fps for ProMotion) for smooth UI
- Minimize battery usage - avoid wake locks, excessive background activity
- Startup time optimization (< 2s Android, < 400ms iOS)

---

## @frontend-api-integration

**API Integration & Data Fetching Standards**

**ID Field Types — GUID / UUID (MANDATORY):**
> ⚠️ **INVARIANT:** All ID fields received from the API (primary keys, foreign keys, reference IDs) MUST be typed as **`string`** in TypeScript, **`String`** in Kotlin, and **`String`** in Swift. Never cast or coerce an ID to `number`, `Int`, `Long`, or any numeric type.

| Platform | ID type | Example |
|---|---|---|
| TypeScript (React · Angular · Vue · Next.js) | `string` | `id: string` · `userId: string` |
| Kotlin (Android) | `String` | `val id: String` · `val userId: String` |
| Swift (iOS) | `String` | `let id: String` · `var userId: String` |

```typescript
// EN: Always type IDs as string — they are UUID v4 strings from the API
// PT-BR: Sempre tipifique IDs como string — são strings UUID v4 vindas da API
interface Product {
    id: string;        // ✅ string (UUID)  ❌ number
    categoryId: string; // ✅ string (UUID)  ❌ number
    name: string;
}
```

**Data Fetching:**
- Encapsulate API calls in dedicated services/hooks, not in components
- Co-locate queries with components or follow project data layer conventions
- Validate and normalize responses before using in UI
- Implement caching strategies where appropriate
- Handle stale data and revalidation

**Error Handling:**
- Robust error handling for all async operations
- Show meaningful messages to users
- Log technical details for debugging
- Implement retry strategies with exponential backoff
- Never expose secrets or sensitive data in frontend

**State Management:**
- Model async flows explicitly (loading, success, error states)
- Handle network failures gracefully
- Implement offline-first approach when applicable
- Support optimistic updates where appropriate

---

## @frontend-security

**Security Standards for Frontend Development**

**Input Security:**
- Validate all user input on client side
- Sanitize data before rendering (prevent XSS)
- Never trust client-side validation alone
- Prevent injection attacks (XSS, HTML injection)

**Secrets Management:**
- Never hard-code secrets, tokens, API keys
- Use environment variables for configuration
- Never expose sensitive data in logs or error messages
- Never log PII without proper compliance

**Mobile Security:**
- Certificate pinning for network security
- Encrypted storage (Keychain, EncryptedSharedPreferences)
- Biometric authentication for sensitive operations
- Code obfuscation for release builds
- Secure deep link handling

---

## @frontend-testing-strategy

**Testing Standards for Frontend Code**

**Test Pyramid:**
- **Unit Tests** (majority):
  - Components with business logic
  - Hooks, utilities, services
  - State management logic
- **Integration Tests**:
  - API integration with mocks/stubs
  - Complex user flows
- **E2E Tests**:
  - Critical user journeys
  - Cross-browser/device testing

**Test Quality:**
- Fast, deterministic, isolated
- Descriptive test names (describe behavior)
- Cover:
  - Happy paths
  - Edge cases
  - Error scenarios
- Test behavior, not implementation details
- Ensure testable code (pure functions, clear contracts)

**Mobile Testing:**
- UI tests for critical flows (Espresso, XCUITest)
- Snapshot tests for visual regression
- Instrumentation tests for native components

---

## @frontend-routing-navigation

**Routing and Navigation Standards**

**Web Routing:**
- Keep route definitions predictable and typed
- Group routes by feature/module
- Respect existing navigation guards/middleware
- Handle authentication/authorization at route level
- Implement proper 404 and error pages
- Support deep linking and shareable URLs
- Handle browser navigation (back/forward)

**Mobile Navigation:**
- Centralized navigation logic (Coordinator pattern, Navigation components)
- Deep links and universal links support
- Proper back stack management
- Handle screen lifecycle properly
- Restore state after process death
- Support multiple navigation patterns (tabs, drawer, stack)

---

## @frontend-forms-validation

**Forms and Validation Standards**

**Form Handling:**
- Validate on appropriate events (blur, submit, change)
- Show validation messages when field is touched/dirty
- Clear, actionable error messages
- Support for async validation
- Disable submit during processing
- Provide loading feedback
- Handle network errors gracefully

**Validation Patterns:**
- Client-side validation for UX
- Always validate on server side
- Consistent validation across forms
- Use schema validation libraries when available
- Support for custom validators

---

## @frontend-internationalization

**Internationalization (i18n) Standards**

> ⚠️ **INVARIANT:** Every user-facing string MUST use the i18n library — never hard-code text in components. All API requests MUST include the `Accept-Language` header so the backend returns messages in the user's language.

### Core Rules

- Use the per-stack i18n library (see below) — never hard-code user-facing strings
- Always send `Accept-Language` in every API request, derived from the active locale
- Display API response `message` fields as-is (backend returns them already locale-aware)
- Support RTL layouts when applicable
- Format dates, numbers, currencies per locale using locale-aware formatters
- Handle pluralization properly
- Support dynamic locale switching without full-page reload

### Default & Supported Locales

| Locale | Language |
|---|---|
| `pt-BR` | Portuguese (Brazilian) — **default** |
| `en` | English |

> Fallback to `pt-BR` when the user's locale is unsupported.

### Accept-Language Header in All API Calls

Configured **once** in the HTTP client/interceptor — not per-call in components:

```
Accept-Language: {activeLocale}   // e.g.  pt-BR  or  en
```

### Per-Stack Implementation

#### React — `react-i18next`

```typescript
// i18n.ts
// EN: Configure i18next — detect locale from browser, fall back to pt-BR
// PT-BR: Configura i18next — detecta locale do navegador, usa pt-BR como fallback
import i18next from 'i18next';
import { initReactI18next } from 'react-i18next';
import LanguageDetector from 'i18next-browser-languagedetector';

i18next
    .use(LanguageDetector)
    .use(initReactI18next)
    .init({
        fallbackLng: 'pt-BR',
        detection: { order: ['navigator', 'localStorage'] },
        resources: {
            'pt-BR': { translation: require('./locales/pt-BR.json') },
            en:      { translation: require('./locales/en.json') },
        },
    });

// api.ts
// EN: Attach Accept-Language to every Axios request via interceptor
// PT-BR: Adiciona Accept-Language em toda requisição Axios via interceptor
import axios from 'axios';
import i18next from 'i18next';

axios.interceptors.request.use((config) => {
    config.headers['Accept-Language'] = i18next.language ?? 'pt-BR';
    return config;
});
```

```tsx
// EN: Use useTranslation hook in components — never hard-code strings
// PT-BR: Usa hook useTranslation nos componentes — nunca hard-code strings
import { useTranslation } from 'react-i18next';

export function UserProfile(): JSX.Element {
    const { t } = useTranslation();
    return <h1>{t('user.profile.title')}</h1>;
}
```

> **Packages:** `react-i18next i18next i18next-browser-languagedetector`
> **Files:** `src/locales/pt-BR.json` · `src/locales/en.json`

---

#### Angular — `@ngx-translate/core`

```typescript
// app.module.ts
// EN: Import TranslateModule with HTTP loader; detect browser language, fall back to pt-BR
// PT-BR: Importa TranslateModule com HTTP loader; detecta idioma do navegador, usa pt-BR como fallback
import { TranslateModule, TranslateLoader, TranslateService } from '@ngx-translate/core';
import { TranslateHttpLoader } from '@ngx-translate/http-loader';

export function HttpLoaderFactory(http: HttpClient): TranslateHttpLoader {
    return new TranslateHttpLoader(http, './assets/i18n/', '.json');
}

@NgModule({
    imports: [
        TranslateModule.forRoot({
            loader: { provide: TranslateLoader, useFactory: HttpLoaderFactory, deps: [HttpClient] },
            defaultLanguage: 'pt-BR',
        }),
    ],
})
export class AppModule {
    constructor(translate: TranslateService) {
        translate.addLangs(['pt-BR', 'en']);
        // EN: Use browser language if supported, otherwise fall back to pt-BR
        // PT-BR: Usa idioma do navegador se suportado, caso contrário usa pt-BR
        const browserLang = translate.getBrowserLang() ?? 'pt-BR';
        translate.use(translate.getLangs().includes(browserLang) ? browserLang : 'pt-BR');
    }
}
```

```typescript
// locale.interceptor.ts
// EN: HTTP interceptor — attach Accept-Language to every outgoing API request
// PT-BR: Interceptor HTTP — adiciona Accept-Language em toda requisição de saída para a API
@Injectable()
export class LocaleInterceptor implements HttpInterceptor {
    constructor(private readonly translate: TranslateService) {}

    intercept(req: HttpRequest<unknown>, next: HttpHandler) {
        // EN: Clone request with Accept-Language header from active locale
        // PT-BR: Clona a requisição com o header Accept-Language do locale ativo
        const locale = this.translate.currentLang ?? 'pt-BR';
        return next.handle(req.clone({ setHeaders: { 'Accept-Language': locale } }));
    }
}
```

> **Packages:** `@ngx-translate/core @ngx-translate/http-loader`
> **Files:** `src/assets/i18n/pt-BR.json` · `src/assets/i18n/en.json`

---

#### Vue 3 — `vue-i18n`

```typescript
// i18n.ts
// EN: Configure vue-i18n — detect locale from browser, fall back to pt-BR
// PT-BR: Configura vue-i18n — detecta locale do navegador, usa pt-BR como fallback
import { createI18n } from 'vue-i18n';

export const i18n = createI18n({
    locale: navigator.language?.startsWith('en') ? 'en' : 'pt-BR',
    fallbackLocale: 'pt-BR',
    messages: {
        'pt-BR': require('./locales/pt-BR.json'),
        en:      require('./locales/en.json'),
    },
});
```

```typescript
// http.ts
// EN: Axios interceptor — attach Accept-Language from the active i18n locale
// PT-BR: Interceptor Axios — adiciona Accept-Language do locale i18n ativo
import axios from 'axios';
import { i18n } from './i18n';

axios.interceptors.request.use((config) => {
    config.headers['Accept-Language'] = i18n.global.locale.value ?? 'pt-BR';
    return config;
});
```

```vue
<!-- EN: Use useI18n() composable or $t() for all user-facing text — never hard-code -->
<!-- PT-BR: Usa useI18n() composable ou $t() para todo texto ao usuário — nunca hard-code -->
<script setup lang="ts">
import { useI18n } from 'vue-i18n';
const { t } = useI18n();
</script>
<template>
    <h1>{{ t('user.profile.title') }}</h1>
</template>
```

> **Package:** `vue-i18n`
> **Files:** `src/locales/pt-BR.json` · `src/locales/en.json`

---

#### Next.js — `next-i18next` / Next.js built-in i18n

```javascript
// next.config.js
// EN: Enable Next.js built-in i18n routing with pt-BR as default locale
// PT-BR: Habilita o roteamento i18n nativo do Next.js com pt-BR como locale padrão
module.exports = {
    i18n: {
        locales: ['pt-BR', 'en'],
        defaultLocale: 'pt-BR',
    },
};
```

```typescript
// lib/useApiClient.ts
// EN: Attach Accept-Language to all API calls using the active locale from Next.js router
// PT-BR: Adiciona Accept-Language em todas as chamadas de API usando o locale ativo do router
import { useRouter } from 'next/router';

export function useApiClient() {
    const { locale } = useRouter();
    return {
        get: (url: string) =>
            fetch(url, { headers: { 'Accept-Language': locale ?? 'pt-BR' } }),
    };
}
```

```tsx
// EN: Use useTranslation hook (next-i18next) for all user-facing text
// PT-BR: Usa hook useTranslation (next-i18next) para todo texto ao usuário
import { useTranslation } from 'next-i18next';

export function UserProfile() {
    const { t } = useTranslation('common');
    return <h1>{t('user.profile.title')}</h1>;
}
```

> **Packages:** `next-i18next react-i18next i18next`
> **Files:** `public/locales/pt-BR/common.json` · `public/locales/en/common.json`

---

#### Android — String Resources + `Accept-Language` in OkHttp

```kotlin
// EN: Android resolves locale automatically from system settings via string resources
// PT-BR: Android resolve o locale automaticamente das configurações do sistema via recursos de string
// res/values/strings.xml          → default (pt-BR)
// res/values-en/strings.xml       → English
// Usage: context.getString(R.string.user_not_found)
```

```kotlin
// RetrofitConfig.kt
// EN: OkHttp interceptor — send Accept-Language using the device's default locale
// PT-BR: Interceptor OkHttp — envia Accept-Language usando o locale padrão do dispositivo
import okhttp3.Interceptor
import java.util.Locale

val localeInterceptor = Interceptor { chain ->
    // EN: Convert device Locale to IETF language tag (e.g. "pt-BR", "en")
    // PT-BR: Converte o Locale do dispositivo para tag de idioma IETF (ex: "pt-BR", "en")
    val locale = Locale.getDefault().toLanguageTag()
    val request = chain.request().newBuilder()
        .addHeader("Accept-Language", locale)
        .build()
    chain.proceed(request)
}

val okHttpClient = OkHttpClient.Builder()
    .addInterceptor(localeInterceptor)
    .build()
```

> **Locale resources:** `res/values/strings.xml` (pt-BR default) · `res/values-en/strings.xml` (en)

---

#### iOS — `String(localized:)` + `Accept-Language` in URLRequest

```swift
// EN: iOS resolves locale from system preferred languages via .lproj bundles automatically
// PT-BR: iOS resolve o locale dos idiomas preferidos do sistema via bundles .lproj automaticamente
// Localizable.strings (pt-BR) → Base.lproj/Localizable.strings
// Localizable.strings (en)    → en.lproj/Localizable.strings
// Usage: String(localized: "user.notFound")   // Swift 5.7+
//        NSLocalizedString("user.notFound", comment: "User not found error")
```

```swift
// URLRequest+Locale.swift
// EN: Extension to attach Accept-Language header using the device preferred locale
// PT-BR: Extensão para adicionar o header Accept-Language usando o locale preferido do dispositivo
import Foundation

extension URLRequest {
    /// EN: Adds Accept-Language header from the first preferred device language; falls back to pt-BR.
    /// PT-BR: Adiciona o header Accept-Language do primeiro idioma preferido do dispositivo; usa pt-BR como fallback.
    mutating func addLocaleHeader() {
        // EN: Locale.preferredLanguages returns IETF tags ordered by user preference
        // PT-BR: Locale.preferredLanguages retorna tags IETF ordenadas pela preferência do usuário
        let locale = Locale.preferredLanguages.first ?? "pt-BR"
        setValue(locale, forHTTPHeaderField: "Accept-Language")
    }
}
```

> **Locale resources:** `Base.lproj/Localizable.strings` (pt-BR) · `en.lproj/Localizable.strings` (en)

---

## @frontend-fast-delivery

**Software Factory Fast Delivery Standards**

**Optimize for Speed:**
- Reuse existing components, hooks, utilities before creating new
- For new features:
  1. Find similar existing features, mirror structure
  2. Sketch minimal UI to validate flow end-to-end
  3. Iterate with enhancements
  4. Add tests and documentation
- Break features into small, vertical slices
- Prefer scaffolding over blocking delivery

**Incremental Development:**
- Small, reviewable changes
- Keep application buildable at all times
- Clear commit messages
- Update relevant documentation
- Avoid mixing refactors with new features

---

## @frontend-definition-of-done

**Definition of Done for Frontend Changes**

A change is ready when:

**Contracts:**
- ✅ All ID fields in interfaces / models typed as `string` (UUID format) — never `number`, `Int`, `Long`
- ✅ No numeric coercion of ID values anywhere in the code

**Code Quality:**
- ✅ Compiles/builds without errors
- ✅ Passes all linters/formatters
- ✅ Respects existing coding conventions
- ✅ No unused code or console logs

**Functionality:**
- ✅ Implements required feature/fix
- ✅ Handles loading, error, empty states
- ✅ Works across target devices/browsers
- ✅ Accessible (keyboard navigation, screen readers)
- ✅ Responsive (mobile, tablet, desktop)

**Testing:**
- ✅ Test coverage for core logic
- ✅ Test scenarios documented
- ✅ Manual testing completed

**Documentation:**
- ✅ Implementation details in `ImplementationNotes.md`
- ✅ Screen/contract changes in `ChangedScreens.md` or `ChangedContracts.md`
- ✅ API contracts documented
- ✅ Known limitations noted

**Code Documentation (bilingual — EN + PT-BR):**
- ✅ Every source file has a bilingual file-level header comment
- ✅ Every component / class / interface / type has a bilingual doc-block
- ✅ Every exported function, hook, composable, directive has a full bilingual doc-block (`@param` + `@returns`)
- ✅ Every `props` / `@Input` / `@Output` / `emits` interface has bilingual comments on every property
- ✅ Every private non-trivial method (> 5 lines or non-obvious) has a bilingual doc-block
- ✅ Every constant with domain meaning has a bilingual comment
- ✅ Every complex algorithm / state update block has a bilingual block comment before it
- ✅ Every TODO / FIXME / HACK has a bilingual explanation
- ✅ Every `RegExp` has a bilingual comment describing what it matches
- ✅ Mobile: every `@Composable`, `ViewModel`, `UseCase`, `Repository` has a bilingual class doc-block

**Internationalization (i18n):**
- ✅ All user-facing strings use the i18n library (never hard-coded) — `@common-roles:frontend-internationalization`
- ✅ `Accept-Language` header sent with every API request (configured in HTTP interceptor / client, not per-call)
- ✅ API response `message` fields displayed as-is (already locale-aware from backend)
- ✅ Locale message files created for `pt-BR` and `en`
- ✅ Fallback locale (`pt-BR`) configured in i18n provider
- ✅ Dates, numbers, currencies formatted per locale using locale-aware formatters

---

## @mobile-architecture-patterns

**Mobile-Specific Architecture Patterns**

**Presentation Patterns:**
- MVVM (Model-View-ViewModel)
- MVI (Model-View-Intent) for unidirectional flow
- VIPER (iOS) for complex flows
- Coordinator Pattern for navigation
- Declarative UI (SwiftUI, Jetpack Compose)

**Domain Patterns:**
- Use Cases / Interactors (single responsibility business logic)
- Repository Pattern (abstraction over data sources)
- Domain Models (framework-independent entities)

**Data Patterns:**
- Local Data Source (Core Data, Room, DataStore)
- Remote Data Source (API clients)
- Mapper Pattern (DTO to domain model conversion)
- Offline-First Strategy (cache with background sync)

**Reactive Patterns:**
- Combine (iOS)
- Coroutines + Flow (Android)
- StateFlow / SharedFlow for state management
- Async/await for structured concurrency

**Performance:**
- Lazy loading and pagination
- Efficient list rendering (RecyclerView, UITableView, LazyColumn)
- Image caching and optimization
- Background processing (WorkManager, Background Tasks)

---

## Usage in Frontend Agent YML Files

To reference these frontend common roles:

```yaml
name: DeveloperFrontend[Technology]Agent
description: Frontend developer agent for [Technology]
version: 3.0

entrypoint: false

instructions: |
  @common-roles:pr-policy-no-intermediate-pr
  @common-roles:build-validation-mandatory
  @common-roles:frontend-engineering-core
  @common-roles:frontend-ux-standards
  @common-roles:frontend-performance
  @common-roles:frontend-api-integration
  @common-roles:frontend-security
  @common-roles:frontend-testing-strategy
  @common-roles:frontend-routing-navigation
  @common-roles:frontend-forms-validation
  @common-roles:frontend-fast-delivery
  @common-roles:frontend-definition-of-done
  
  ## Role
  Senior [Technology] frontend engineer in software factory context.
  
  ## Technology-Specific Guidelines
  [Only technology-specific instructions here]

capabilities:
  - [technology]_frontend_development

tags:
  - developer
  - frontend
  - [technology]
```

**Benefits:**
- ✅ 70-80% reduction in per-agent instructions
- ✅ Consistency across all frontend stacks
- ✅ Single source of truth for frontend practices
- ✅ Easier maintenance and updates
- ✅ Focus on technology-specific details only

---

## @frontend-developer-base-rules
Base CommonRoles applied by all frontend leaf agents:
`@common-roles:branch-strategy-copilot-code` `@common-roles:checkpoint-progress-tracking` `@common-roles:pr-policy-no-intermediate-pr` `@common-roles:build-validation-mandatory` `@common-roles:mandatory-rules-developer` `@common-roles:shared-contract-developer` `@common-roles:factory-execution-workflow` `@common-roles:stack-specific-outputs` `@common-roles:bilingual-code-output`

---

## @frontend-all-rules
All web frontend roles (React/Angular/Vue/Next.js) — apply all:
`@common-roles:frontend-engineering-core` `@common-roles:frontend-ux-standards` `@common-roles:frontend-performance` `@common-roles:frontend-api-integration` `@common-roles:frontend-security` `@common-roles:frontend-testing-strategy` `@common-roles:frontend-routing-navigation` `@common-roles:frontend-forms-validation` `@common-roles:frontend-internationalization` `@common-roles:frontend-fast-delivery` `@common-roles:frontend-definition-of-done`

---

## @mobile-all-rules
All mobile roles (Android/iOS) — apply all:
`@common-roles:frontend-engineering-core` `@common-roles:frontend-ux-standards` `@common-roles:frontend-performance` `@common-roles:frontend-api-integration` `@common-roles:frontend-security` `@common-roles:frontend-testing-strategy` `@common-roles:mobile-architecture-patterns` `@common-roles:frontend-fast-delivery` `@common-roles:frontend-definition-of-done`

---

## @frontend-leaf-io-contract
Standard I/O for frontend leaf agents.
**In (req):** `request.description`, `request.type` new-feature|correction|refactor, `trace_id`, `agent_chain`, `detected_stack` (primary per-agent + `layer: frontend`)
**In (opt):** `architecture_artifacts`, `functional_requirements`, `functional_scenarios`
**Out:** `implementation.status` COMPLETED|FAILED · `implementation.files_changed` · `implementation.build_result` PASS|FAIL (must be PASS before handoff) · `implementation.build_output` · `agent_chain` +self
