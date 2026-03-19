# Backend Common Roles

Common roles específicas para agentes de desenvolvimento backend (DotNet, Java, Node.js, Python).

---

## @backend-engineering-core

**Princípios Fundamentais de Engenharia de Software**

**Architecture & Design:**
- Respect the current architecture - never introduce new layers/patterns without explicit request
- Clean Architecture / Hexagonal where applicable:
  - Domain free from UI/infrastructure/framework dependencies
  - Application layer orchestrates use cases
  - Infrastructure handles persistence, external services, technical details
- Keep business rules in domain/service layer, NOT in controllers/repositories
- Use dependency injection consistently; avoid service locator and static classes
- Use interfaces to decouple domain/application from infrastructure

**Patterns (use only when they add clarity):**
- Repository, Unit of Work, Strategy, Factory, Adapter, Facade
- CQRS where it adds clarity (heavy read/write separation)
- Value objects, aggregates, domain events (where DDD is adopted)
- Prefer composition over inheritance

**Design Principles:**
- Apply SOLID, DRY, KISS, YAGNI principles
- Single responsibility: one module/class/method = one clear responsibility
- Keep functions small, cohesive, named after their intent
- Favor immutable types where it makes code safer/clearer
- Use proper cancellation tokens in async operations

**Coding Standards:**
- Follow existing solution conventions (naming, folders, namespaces, analyzers)
- Clear, intention-revealing names for classes, methods, variables
- Prefer async/await for I/O operations
- Avoid N+1 queries and unnecessary data access overhead

---

## @backend-api-standards

**API Design and Implementation Standards**

**REST API Design:**
- Follow HTTP semantics (GET/POST/PUT/PATCH/DELETE)
- Use clear, resource-oriented paths
- Proper status codes:
  - 200 OK, 201 Created, 204 No Content
  - 400 Bad Request, 401 Unauthorized, 403 Forbidden, 404 Not Found
  - 409 Conflict, 422 Unprocessable Entity
  - 500 Internal Server Error

**Input Validation:**
- Validate ALL external inputs (path, query, body, headers)
- Use framework-native validation (attribute-based, fluent, Pydantic, etc.)
- Reject invalid input early with meaningful, consistent error messages
- Never trust client input

**Error Handling:**
- Standardize error structure:
  ```json
  {
    "code": "ERROR_CODE",
    "message": "Human-readable message",
    "details": {},
    "correlationId": "uuid"
  }
  ```
- Map domain/application errors to proper HTTP status codes
- Never expose internal implementation details
- Include correlation/request IDs for tracing

**Contract Stability:**
- Keep public contracts stable by default
- Avoid breaking existing endpoints, DTOs, error formats
- When change required:
  - Document in ChangedContracts.md
  - Provide migration strategy
  - Consider versioning (v1, v2) or deprecation
  - Use feature flags if applicable
- Follow semantic versioning principles

**Controllers/Routes:**
- Keep thin: input/output mapping, security, delegation to services
- No business logic in controllers
- Use DTOs for request/response, never expose domain entities directly

---

## @backend-entity-id-guid

**Entity / Domain ID Type — GUID / UUID (MANDATORY)**

> ⚠️ **ABSOLUTE INVARIANT:** Every identifier property that represents the primary key, foreign key, or cross-service reference ID of a domain entity MUST be typed as **GUID / UUID**. The use of `int`, `long`, `short`, `double`, `bigint`, `number`, or any other numeric type for ID fields is **FORBIDDEN** on all new code and all modified entities.

### Scope

This rule applies to — without exception:

| Field kind | Examples |
|---|---|
| Entity primary key | `id`, `productId`, `orderId`, `userId` |
| Foreign key / navigation ID | `customerId` in `Order`, `categoryId` in `Product` |
| Cross-service / correlation reference | `correlationId`, `requestId`, `traceId`, `externalId` |
| Aggregate root identifier | any `*Id` field that uniquely identifies a root |
| DTO / request / response ID field | any `id` or `*Id` field in API contracts |
| Event identifier | `eventId`, `messageId`, `commandId` |

### Exceptions (document explicitly)

| Situation | Action required |
|---|---|
| Existing table already uses `int` PK and migration is out of scope | Document in `ChangedContracts.md` with migration plan; do **not** introduce new integer IDs |
| Third-party integration forces numeric ID | Wrap in an adapter; internal model still uses GUID |
| Lookup / reference table with known stable set (< 50 rows, code-controlled) | Allowed to keep `int` for join efficiency — must be documented |

### Database column mapping (by engine)

| Database | Recommended column type |
|---|---|
| PostgreSQL | `uuid` (native) |
| SQL Server | `uniqueidentifier` with `NEWSEQUENTIALID()` default |
| MySQL / MariaDB | `CHAR(36)` or `BINARY(16)` for performance |
| MongoDB | `string` (UUID v4 as `_id`) |
| SQLite (dev/test) | `TEXT` (UUID string) |

### Sequential vs random GUIDs

- Prefer **sequential / v7 UUIDs** (or `NEWSEQUENTIALID()` / `uuid_generate_v1mc()`) for primary keys to preserve index locality.
- Use **random v4 UUIDs** for correlation IDs, event IDs, and external references where predictability is undesirable.

---

### Per-Stack Implementation

#### .NET

```csharp
// EN: Entity primary key — always Guid, never int/long
// PT-BR: Chave primária da entidade — sempre Guid, nunca int/long
public sealed class Product
{
    /// <summary>
    /// EN: Unique identifier of the product (GUID v4).
    /// PT-BR: Identificador único do produto (GUID v4).
    /// </summary>
    public Guid Id { get; private set; } = Guid.NewGuid();

    /// <summary>
    /// EN: Foreign key to the owning category.
    /// PT-BR: Chave estrangeira para a categoria proprietária.
    /// </summary>
    public Guid CategoryId { get; private set; }
}
```

**EF Core configuration:**
```csharp
// EN: Configure GUID PK with sequential generation for index locality
// PT-BR: Configura PK GUID com geração sequencial para localidade de índice
modelBuilder.Entity<Product>(b =>
{
    b.HasKey(e => e.Id);
    b.Property(e => e.Id)
     .HasDefaultValueSql("NEWSEQUENTIALID()") // SQL Server
     // .HasDefaultValueSql("gen_random_uuid()") // PostgreSQL
     .ValueGeneratedOnAdd();
});
```

> ✅ `Guid` — ❌ `int`, `long`, `uint`, `short`

---

#### Java / Spring Boot

```java
import java.util.UUID;
import jakarta.persistence.*;

// EN: Entity primary key — always UUID, never Long/Integer
// PT-BR: Chave primária da entidade — sempre UUID, nunca Long/Integer
@Entity
@Table(name = "products")
public class Product {

    /**
     * EN: Unique identifier (UUID v4, generated by the database or application).
     * PT-BR: Identificador único (UUID v4, gerado pelo banco ou pela aplicação).
     */
    @Id
    @GeneratedValue(strategy = GenerationType.UUID) // JPA 3.1+ / Hibernate 6.2+
    @Column(name = "id", updatable = false, nullable = false, columnDefinition = "uuid")
    private UUID id;

    /**
     * EN: Foreign key to the owning category.
     * PT-BR: Chave estrangeira para a categoria proprietária.
     */
    @Column(name = "category_id", nullable = false, columnDefinition = "uuid")
    private UUID categoryId;
}
```

> ✅ `UUID` — ❌ `Long`, `Integer`, `int`, `long`

---

#### Node.js / NestJS + TypeScript

```typescript
import { randomUUID } from 'crypto'; // Node 14.17+ built-in
import { IsUUID } from 'class-validator';

// EN: Entity / DTO — ID fields are always string (UUID v4 format)
// PT-BR: Entidade / DTO — campos de ID são sempre string (formato UUID v4)
export class ProductDto {
    /**
     * EN: Unique product identifier (UUID v4).
     * PT-BR: Identificador único do produto (UUID v4).
     */
    @ApiProperty({ description: 'Product unique identifier (UUID v4)', example: '550e8400-e29b-41d4-a716-446655440000' })
    @IsUUID('4')
    readonly id: string;

    /**
     * EN: Foreign key to the owning category (UUID v4).
     * PT-BR: Chave estrangeira para a categoria (UUID v4).
     */
    @ApiProperty({ description: 'Category identifier (UUID v4)' })
    @IsUUID('4')
    readonly categoryId: string;
}

// EN: Generate a new UUID v4 for new entities
// PT-BR: Gera novo UUID v4 para novas entidades
const newId: string = randomUUID();
```

**TypeORM entity:**
```typescript
import { PrimaryGeneratedColumn, Column, Entity } from 'typeorm';

@Entity('products')
export class ProductEntity {
    // EN: UUID primary key — generated by the database
    // PT-BR: Chave primária UUID — gerada pelo banco
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column({ type: 'uuid' })
    categoryId: string;
}
```

> ✅ `string` (UUID format) — ❌ `number`, `bigint`

---

#### Python / FastAPI + SQLAlchemy

```python
import uuid
from pydantic import BaseModel, Field
from sqlalchemy import Column
from sqlalchemy.dialects.postgresql import UUID as PG_UUID
from sqlalchemy.orm import DeclarativeBase

class Base(DeclarativeBase):
    pass

class Product(Base):
    """EN: Product domain entity. PT-BR: Entidade de domínio Produto."""

    __tablename__ = "products"

    # EN: Primary key — UUID v4, generated by the database
    # PT-BR: Chave primária — UUID v4, gerada pelo banco
    id: uuid.UUID = Column(
        PG_UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
        server_default="gen_random_uuid()",
    )

    # EN: Foreign key to category
    # PT-BR: Chave estrangeira para a categoria
    category_id: uuid.UUID = Column(PG_UUID(as_uuid=True), nullable=False)


class ProductDto(BaseModel):
    """EN: Product DTO. PT-BR: DTO de Produto."""

    id: uuid.UUID = Field(
        default_factory=uuid.uuid4,
        description="EN: Product unique identifier (UUID v4). PT-BR: Identificador único do produto (UUID v4).",
    )
    category_id: uuid.UUID = Field(
        ...,
        description="EN: Category identifier (UUID v4). PT-BR: Identificador da categoria (UUID v4).",
    )
```

> ✅ `uuid.UUID` / `UUID` — ❌ `int`, `float`, `str` (for ID fields)

---

## @backend-api-swagger-noprod

**Swagger / OpenAPI — Mandatory in Non-Production Environments**

> ⚠️ **INVARIANT:** Every API created or modified MUST expose a Swagger/OpenAPI UI in every non-production environment (dev, staging, qa, local). Swagger MUST be **disabled** in production.

### Detection Rule

| Environment variable | Non-production value | Production value |
|---|---|---|
| `ASPNETCORE_ENVIRONMENT` (.NET) | `Development` · `Staging` · `QA` | `Production` |
| `spring.profiles.active` (Java) | `dev` · `staging` · `qa` | `prod` · `production` |
| `NODE_ENV` (Node.js) | `development` · `staging` · `test` | `production` |
| `APP_ENV` (Python / generic) | `development` · `staging` · `qa` | `production` |

### Universal Rules (all stacks)

- Swagger UI URL: `/swagger` (preferred) or `/api-docs`
- ReDoc URL: `/redoc` (when supported)
- OpenAPI spec URL: `/openapi.json` or `/swagger/v1/swagger.json`
- Every endpoint MUST have: description, HTTP method, path, request/response schema, HTTP status codes
- Authentication scheme (Bearer, OAuth2, API Key) MUST be declared in the spec
- All DTOs / request / response types MUST be included in the schema definitions
- Swagger title, description, version and contact MUST be filled in

### Per-Stack Implementation

#### .NET — Swashbuckle.AspNetCore

```csharp
// Program.cs

// EN: Register Swagger generation — include XML comments and security definition
// PT-BR: Registra geração do Swagger — inclui comentários XML e definição de segurança
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(options =>
{
    options.SwaggerDoc("v1", new OpenApiInfo
    {
        Title       = "Application API",
        Version     = "v1",
        Description = "Non-production API documentation"
    });

    // EN: Include XML doc comments generated by the compiler
    // PT-BR: Inclui comentários de documentação XML gerados pelo compilador
    var xmlFile = $"{Assembly.GetExecutingAssembly().GetName().Name}.xml";
    var xmlPath = Path.Combine(AppContext.BaseDirectory, xmlFile);
    if (File.Exists(xmlPath)) options.IncludeXmlComments(xmlPath);

    // EN: Declare Bearer authentication scheme
    // PT-BR: Declara esquema de autenticação Bearer
    options.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Name         = "Authorization",
        Type         = SecuritySchemeType.Http,
        Scheme       = "bearer",
        BearerFormat = "JWT",
        In           = ParameterLocation.Header
    });
    options.AddSecurityRequirement(new OpenApiSecurityRequirement
    {
        {
            new OpenApiSecurityScheme { Reference = new OpenApiReference { Type = ReferenceType.SecurityScheme, Id = "Bearer" } },
            Array.Empty<string>()
        }
    });
});

// EN: Enable Swagger UI only in non-production environments
// PT-BR: Habilita Swagger UI apenas em ambientes não-produtivos
if (!app.Environment.IsProduction())
{
    app.UseSwagger();
    app.UseSwaggerUI(c =>
    {
        c.SwaggerEndpoint("/swagger/v1/swagger.json", "Application API v1");
        c.RoutePrefix = "swagger";
    });
}
```

> **NuGet:** `Swashbuckle.AspNetCore` — add `<GenerateDocumentationFile>true</GenerateDocumentationFile>` and `<NoWarn>$(NoWarn);1591</NoWarn>` to the `.csproj`.

---

#### Java / Spring Boot — springdoc-openapi

```yaml
# application-dev.yml / application-staging.yml / application-qa.yml
springdoc:
  api-docs:
    enabled: true
    path: /openapi.json
  swagger-ui:
    enabled: true
    path: /swagger
  info:
    title: Application API
    version: v1
    description: Non-production API documentation

# application-prod.yml
springdoc:
  api-docs:
    enabled: false
  swagger-ui:
    enabled: false
```

```java
// EN: Annotate controller endpoint with OpenAPI description
// PT-BR: Anota endpoint do controller com descrição OpenAPI
@Operation(
    summary     = "Short operation description",
    description = "Detailed description. EN: ... PT-BR: ...",
    responses   = {
        @ApiResponse(responseCode = "200", description = "Success"),
        @ApiResponse(responseCode = "400", description = "Bad Request"),
        @ApiResponse(responseCode = "401", description = "Unauthorized")
    }
)
```

> **Maven:** `org.springdoc:springdoc-openapi-starter-webmvc-ui` (Spring Boot 3.x).

---

#### Node.js / NestJS — @nestjs/swagger

```typescript
// EN: Configure Swagger only in non-production environments
// PT-BR: Configura Swagger apenas em ambientes não-produtivos
async function bootstrap(): Promise<void> {
    const app = await NestFactory.create(AppModule);

    if (process.env.NODE_ENV !== 'production') {
        const config = new DocumentBuilder()
            .setTitle('Application API')
            .setDescription('Non-production API documentation')
            .setVersion('1.0')
            .addBearerAuth()
            .build();

        const document = SwaggerModule.createDocument(app, config);
        SwaggerModule.setup('swagger', app, document, {
            swaggerOptions: { persistAuthorization: true },
        });
    }

    await app.listen(3000);
}
```

> **Package:** `@nestjs/swagger swagger-ui-express` — annotate DTOs with `@ApiProperty()` and endpoints with `@ApiOperation()`, `@ApiResponse()`.

---

#### Node.js / Express — swagger-ui-express + swagger-jsdoc

```typescript
// EN: Mount Swagger UI only in non-production environments
// PT-BR: Monta Swagger UI apenas em ambientes não-produtivos
if (process.env.NODE_ENV !== 'production') {
    const swaggerSpec = swaggerJsdoc({
        definition: {
            openapi: '3.0.0',
            info: { title: 'Application API', version: '1.0.0' },
            components: {
                securitySchemes: {
                    bearerAuth: { type: 'http', scheme: 'bearer', bearerFormat: 'JWT' },
                },
            },
        },
        apis: ['./src/**/*.ts'],
    });

    app.use('/swagger', swaggerUi.serve, swaggerUi.setup(swaggerSpec));
    app.get('/openapi.json', (_req, res) => res.json(swaggerSpec));
}
```

> **Packages:** `swagger-ui-express swagger-jsdoc @types/swagger-ui-express @types/swagger-jsdoc`.

---

#### Python / FastAPI — built-in

```python
import os
from fastapi import FastAPI

# EN: Expose Swagger only in non-production environments
# PT-BR: Expõe Swagger apenas em ambientes não-produtivos
_is_production = os.getenv("APP_ENV", "development") == "production"

app = FastAPI(
    title="Application API",
    description="Non-production API documentation",
    version="1.0.0",
    docs_url    = None if _is_production else "/swagger",
    redoc_url   = None if _is_production else "/redoc",
    openapi_url = None if _is_production else "/openapi.json",
)
```

> FastAPI generates the OpenAPI schema automatically from Pydantic models and type hints — no extra package needed.

---

#### Python / Django — drf-spectacular

```python
# settings/base.py
import os

# EN: Enable OpenAPI schema only in non-production environments
# PT-BR: Habilita schema OpenAPI apenas em ambientes não-produtivos
_DJANGO_ENV = os.getenv("DJANGO_ENV", "development")

if _DJANGO_ENV != "production":
    INSTALLED_APPS += ["drf_spectacular"]
    REST_FRAMEWORK["DEFAULT_SCHEMA_CLASS"] = "drf_spectacular.openapi.AutoSchema"
    SPECTACULAR_SETTINGS = {
        "TITLE": "Application API",
        "DESCRIPTION": "Non-production API documentation",
        "VERSION": "1.0.0",
    }

# urls.py (non-production only)
if _DJANGO_ENV != "production":
    from drf_spectacular.views import SpectacularAPIView, SpectacularSwaggerView
    urlpatterns += [
        path("openapi.json", SpectacularAPIView.as_view(), name="schema"),
        path("swagger/",     SpectacularSwaggerView.as_view(url_name="schema"), name="swagger-ui"),
    ]
```

> **Package:** `drf-spectacular`.

---

#### Python / Flask — flasgger

```python
import os
from flask import Flask
from flasgger import Swagger

app = Flask(__name__)

# EN: Register Swagger only in non-production environments
# PT-BR: Registra Swagger apenas em ambientes não-produtivos
if os.getenv("FLASK_ENV", "development") != "production":
    swagger = Swagger(app, config={
        "headers": [],
        "title": "Application API",
        "version": "1.0.0",
        "uiversion": 3,
        "specs_route": "/swagger/",
    })
```

> **Package:** `flasgger`.

---

## @backend-api-i18n

**API Response Locale — Error & Success Messages**

> ⚠️ **INVARIANT:** All user-facing `message` fields in API responses (errors, successes, validations) MUST be returned in the **language of the requester**. Language is determined from the **`Accept-Language`** HTTP header. When absent or unsupported, fall back to **`pt-BR`**.

### Supported Locales

| Locale token | Language |
|---|---|
| `pt-BR` · `pt` | Portuguese (Brazilian) — **default fallback** |
| `en` · `en-US` · `en-GB` | English |

> Additional locales may be added without changing the fallback strategy. Always fall back to `pt-BR` for unknown or unsupported locales.

### What Is and Is Not Locale-Aware

| Field | Locale-aware? |
|---|---|
| `message` in error responses (`400`, `401`, `403`, `404`, `409`, `422`, `500`) | ✅ Yes |
| `message` in success response bodies | ✅ Yes |
| Validation messages (field-level errors array) | ✅ Yes |
| `code` field (e.g. `USER_NOT_FOUND`) | ❌ No — always English, machine-readable |
| `details` object (technical fields) | ❌ No |
| `correlationId` | ❌ No |
| Internal log messages | ❌ No — always English |
| Code comments / identifiers | ❌ No — bilingual per `@bilingual-code-output` |

### Message File Conventions (per stack)

| Stack | Convention | Example |
|---|---|---|
| .NET | `Resources/Messages.{locale}.resx` | `Messages.pt-BR.resx` · `Messages.en.resx` |
| Java | `src/main/resources/messages_{locale}.properties` | `messages_pt_BR.properties` · `messages_en.properties` |
| Node.js / NestJS | `src/i18n/{locale}/errors.json` | `src/i18n/pt-BR/errors.json` · `src/i18n/en/errors.json` |
| Node.js / Express | `src/i18n/{locale}/errors.json` | same as above |
| Python | `src/locales/{locale}/LC_MESSAGES/messages.po` | `src/locales/pt_BR/LC_MESSAGES/messages.po` |

### Per-Stack Implementation

#### .NET — `IStringLocalizer<T>` + `UseRequestLocalization`

```csharp
// Program.cs
// EN: Configure request localization middleware — reads Accept-Language header automatically
// PT-BR: Configura middleware de localização — lê o header Accept-Language automaticamente
builder.Services.AddLocalization(options => options.ResourcesPath = "Resources");
builder.Services.Configure<RequestLocalizationOptions>(options =>
{
    var supportedCultures = new[] { "pt-BR", "en", "en-US", "en-GB" };
    options.SetDefaultCulture("pt-BR")
           .AddSupportedCultures(supportedCultures)
           .AddSupportedUICultures(supportedCultures);
    // EN: Fall back to parent culture (e.g. "en" for "en-GB") when exact match not found
    // PT-BR: Usa cultura pai (ex: "en" para "en-GB") quando não há correspondência exata
    options.FallBackToParentUICultures = true;
});
// EN: Must be placed before UseRouting / UseEndpoints
// PT-BR: Deve ser colocado antes de UseRouting / UseEndpoints
app.UseRequestLocalization();
```

```csharp
// EN: Inject IStringLocalizer<T> into services or controllers for locale-aware messages
// PT-BR: Injeta IStringLocalizer<T> em serviços ou controllers para mensagens por locale
public sealed class UserService
{
    private readonly IStringLocalizer<UserService> _localizer;

    public UserService(IStringLocalizer<UserService> localizer) => _localizer = localizer;

    public User GetOrThrow(User? user)
    {
        // EN: Localizer resolves the string for the current culture (set by Accept-Language)
        // PT-BR: O localizer resolve a string para a cultura atual (definida pelo Accept-Language)
        if (user is null)
            throw new NotFoundException(code: "USER_NOT_FOUND", message: _localizer["UserNotFound"]);
        return user;
    }
}
```

> `Accept-Language: pt-BR` → `"Usuário não encontrado"` · `Accept-Language: en` → `"User not found"`

---

#### Java / Spring Boot — `MessageSource` + `AcceptHeaderLocaleResolver`

```java
// MessageConfig.java
// EN: Configure MessageSource (property files) and locale resolver from Accept-Language header
// PT-BR: Configura MessageSource (arquivos de propriedades) e resolvedor de locale pelo Accept-Language
@Configuration
public class MessageConfig {

    @Bean
    public MessageSource messageSource() {
        // EN: Load messages_{locale}.properties from classpath; default to pt-BR
        // PT-BR: Carrega messages_{locale}.properties do classpath; padrão pt-BR
        var source = new ReloadableResourceBundleMessageSource();
        source.setBasename("classpath:messages");
        source.setDefaultEncoding("UTF-8");
        source.setDefaultLocale(Locale.forLanguageTag("pt-BR"));
        return source;
    }

    @Bean
    public LocaleResolver localeResolver() {
        // EN: Resolve locale from Accept-Language header; fall back to pt-BR
        // PT-BR: Resolve o locale do header Accept-Language; usa pt-BR como fallback
        var resolver = new AcceptHeaderLocaleResolver();
        resolver.setSupportedLocales(List.of(Locale.forLanguageTag("pt-BR"), Locale.ENGLISH));
        resolver.setDefaultLocale(Locale.forLanguageTag("pt-BR"));
        return resolver;
    }
}
```

```java
// EN: Use MessageSource in service layer — locale from LocaleContextHolder (set per-request by Spring)
// PT-BR: Usa MessageSource na camada de serviço — locale de LocaleContextHolder (definido por requisição pelo Spring)
@Service
public class UserService {

    private final MessageSource messageSource;

    public UserService(MessageSource messageSource) {
        this.messageSource = messageSource;
    }

    public User getOrThrow(@Nullable User user) {
        if (user == null) {
            Locale locale = LocaleContextHolder.getLocale();
            String message = messageSource.getMessage("user.not_found", null, locale);
            throw new NotFoundException("USER_NOT_FOUND", message);
        }
        return user;
    }
}
```

> **Files:** `src/main/resources/messages_pt_BR.properties` · `src/main/resources/messages_en.properties`

---

#### Node.js / NestJS — `nestjs-i18n`

```typescript
// app.module.ts
// EN: Register I18nModule — resolves locale from Accept-Language header automatically
// PT-BR: Registra I18nModule — resolve o locale do header Accept-Language automaticamente
import { I18nModule, AcceptLanguageResolver } from 'nestjs-i18n';
import * as path from 'path';

@Module({
    imports: [
        I18nModule.forRoot({
            fallbackLanguage: 'pt-BR',
            loaderOptions: { path: path.join(__dirname, '/i18n/'), watch: true },
            resolvers: [AcceptLanguageResolver],
        }),
    ],
})
export class AppModule {}
```

```typescript
// EN: Use I18nService in service layer — locale resolved automatically from request context
// PT-BR: Usa I18nService na camada de serviço — locale resolvido automaticamente do contexto da requisição
import { I18nService } from 'nestjs-i18n';

@Injectable()
export class UserService {
    constructor(private readonly i18n: I18nService) {}

    async findOrThrow(id: string): Promise<User> {
        const user = await this.userRepository.findById(id);
        if (!user) {
            // EN: i18n.t() resolves key using the locale from the current request Accept-Language
            // PT-BR: i18n.t() resolve a chave usando o locale do Accept-Language da requisição atual
            const message = await this.i18n.t('errors.user.notFound');
            throw new NotFoundException({ code: 'USER_NOT_FOUND', message });
        }
        return user;
    }
}
```

> **Package:** `nestjs-i18n`
> **Files:** `src/i18n/pt-BR/errors.json` · `src/i18n/en/errors.json`

---

#### Node.js / Express — `i18next` + `i18next-http-middleware`

```typescript
// i18n.config.ts
// EN: Initialize i18next — detect locale from Accept-Language header; fall back to pt-BR
// PT-BR: Inicializa i18next — detecta locale do header Accept-Language; usa pt-BR como fallback
import i18next from 'i18next';
import Backend from 'i18next-fs-backend';
import middleware from 'i18next-http-middleware';

await i18next
    .use(Backend)
    .use(middleware.LanguageDetector)
    .init({
        fallbackLng: 'pt-BR',
        backend: { loadPath: './src/i18n/{{lng}}/{{ns}}.json' },
        detection: { order: ['header'], lookupHeader: 'accept-language' },
    });

// EN: Apply middleware before all route handlers
// PT-BR: Aplica middleware antes de todos os handlers de rota
app.use(middleware.handle(i18next));
```

```typescript
// EN: Use req.t() in route handlers for locale-aware messages
// PT-BR: Usa req.t() nos handlers de rota para mensagens por locale
router.get('/users/:id', async (req: Request, res: Response) => {
    const user = await userService.findById(req.params.id);
    if (!user) {
        return res.status(404).json({
            // EN: code is always English machine-readable; message is locale-aware
            // PT-BR: code sempre em inglês legível por máquina; message segue o locale
            code: 'USER_NOT_FOUND',
            message: req.t('errors.user.notFound'),
            correlationId: req.headers['x-correlation-id'],
        });
    }
    res.json(user);
});
```

> **Packages:** `i18next i18next-fs-backend i18next-http-middleware`
> **Files:** `src/i18n/pt-BR/errors.json` · `src/i18n/en/errors.json`

---

#### Python / FastAPI — `Accept-Language` + `gettext`

```python
# locale_utils.py
# EN: Resolve locale from Accept-Language header; fall back to pt-BR
# PT-BR: Resolve o locale do header Accept-Language; usa pt-BR como fallback
from fastapi import Request
import gettext, os

SUPPORTED_LOCALES = {"pt-BR", "pt", "en", "en-US", "en-GB"}
_LOCALE_DIR = os.path.join(os.path.dirname(__file__), "locales")

def resolve_locale(request: Request) -> str:
    """
    EN: Extract best-matching locale from Accept-Language header.
    PT-BR: Extrai o locale mais adequado do header Accept-Language.
    """
    tag = request.headers.get("accept-language", "pt-BR").split(",")[0].split(";")[0].strip()
    return tag if tag in SUPPORTED_LOCALES else "pt-BR"


def get_translator(locale: str) -> gettext.GNUTranslations:
    """
    EN: Load GNU gettext translator for the given locale, fall back to pt-BR.
    PT-BR: Carrega tradutor gettext para o locale dado, usa pt-BR como fallback.
    """
    try:
        return gettext.translation("messages", localedir=_LOCALE_DIR, languages=[locale])
    except FileNotFoundError:
        return gettext.translation("messages", localedir=_LOCALE_DIR, languages=["pt-BR"])
```

```python
# router/users.py
# EN: Use resolve_locale + get_translator in endpoints for locale-aware responses
# PT-BR: Usa resolve_locale + get_translator nos endpoints para respostas por locale
from fastapi import APIRouter, Request, HTTPException
from uuid import UUID
from .locale_utils import resolve_locale, get_translator

router = APIRouter()

@router.get("/users/{user_id}")
async def get_user(user_id: UUID, request: Request):
    user = await user_service.find(user_id)
    if not user:
        translator = get_translator(resolve_locale(request))
        raise HTTPException(
            status_code=404,
            detail={
                "code": "USER_NOT_FOUND",
                # EN: gettext selects translation for the resolved locale
                # PT-BR: gettext seleciona a tradução para o locale resolvido
                "message": translator.gettext("user_not_found"),
                "correlationId": request.headers.get("x-correlation-id"),
            },
        )
    return user
```

> **Package:** `babel` (for `.po` compilation)
> **Files:** `src/locales/pt_BR/LC_MESSAGES/messages.po` · `src/locales/en/LC_MESSAGES/messages.po`

---

## @backend-data-access

**Data Access and Persistence Standards**

**General Principles:**
- Encapsulate data access behind clear interfaces (repositories/gateways)
- Keep queries explicit and expressive
- Avoid business rules in data access layer
- Handle transactions explicitly where required

**ORM Best Practices:**
- Use async methods everywhere (`ToListAsync`, `SingleOrDefaultAsync`)
- Avoid N+1 queries:
  - Use eager loading (includes/joins) when needed
  - Use projection for read-only queries
  - Batch operations over loops
- Minimize tracking overhead for read operations
- Parameterize queries, prevent SQL injection

**Transactions:**
- Keep transactional boundaries explicit and minimal
- Apply transactions at service layer, NOT controllers
- Avoid long-running transactions
- Consider idempotency for distributed scenarios
- Use Outbox pattern for cross-service consistency when needed

**Performance:**
- Use pagination and filtering for list endpoints
- Prefer efficient queries and batch operations
- Only optimize when profiling shows bottleneck
- Consider caching strategies (memory, distributed) when justified

---

## @backend-dapper-sql-fields

**Dapper — SQL as Private Static Readonly Fields (.NET — MANDATORY)**

> ⚠️ **ABSOLUTE INVARIANT:** Every SQL string used in a Dapper repository MUST be declared as a `private static readonly string` field at class scope. Inline SQL inside method bodies is **FORBIDDEN** without exception.

### Rules

| Rule | Requirement |
|---|---|
| Declaration | `private static readonly string sql[PurposeName]` — class-level field |
| Naming | `sql` prefix + PurposeName in PascalCase (e.g. `sqlGetById`, `sqlCreate`, `sqlUpdateDeviceToken`) |
| Single-line SQL | Regular string literal: `"SELECT ... WHERE id = @Id"` |
| Multi-line SQL | C# raw string literal `"""..."""` (C# 11+) — indented body, closing `"""` on its own line |
| Inline SQL | **FORBIDDEN** — methods reference fields only; zero SQL strings inside method bodies |
| String interpolation | **FORBIDDEN** — `$"...{variable}..."` for SQL construction is never allowed |
| String concatenation | **FORBIDDEN** — `"SELECT ..." + " WHERE ..."` for multi-line SQL is never allowed; use `"""..."""` |
| Dynamic clauses | Use two (or more) static field variants (e.g. `sqlGetHistoryAsc` / `sqlGetHistoryDesc`); never construct SQL at runtime |

### Canonical Example

```csharp
// EN: Single-line SQL — regular string literal assigned to a static field
// PT-BR: SQL de linha única — literal string simples atribuída a um campo estático
private static readonly string sqlGetById =
    "SELECT * FROM residents WHERE id = @Id";

// EN: Multi-line SQL — C# raw string literal (C# 11+), indented, closing """ on its own line
// PT-BR: SQL multilinha — raw string literal do C# 11+, indentada, """ de fechamento em linha própria
private static readonly string sqlGetByCondominium = """
    SELECT * FROM residents
    WHERE condominium_id = @CondominiumId
    ORDER BY full_name
    LIMIT @PageSize OFFSET @Offset
    """;

// EN: Dynamic ORDER BY — two static fields instead of runtime interpolation
// PT-BR: ORDER BY dinâmico — dois campos estáticos em vez de interpolação em tempo de execução
private static readonly string sqlGetManagementHistoryAsc = """
    SELECT * FROM management_history
    WHERE condominium_id = @CondominiumId
    ORDER BY sort_index ASC
    """;

private static readonly string sqlGetManagementHistoryDesc = """
    SELECT * FROM management_history
    WHERE condominium_id = @CondominiumId
    ORDER BY sort_index DESC
    """;

// EN: Method references field — zero SQL in the method body
// PT-BR: Método referencia o campo — zero SQL no corpo do método
public async Task<Resident?> GetByIdAsync(Guid id, CancellationToken ct = default)
{
    await using var conn = await factory.OpenConnectionAsync(ct);
    return await conn.QuerySingleOrDefaultAsync<Resident>(sqlGetById, new { Id = id });
}

// EN: Dynamic clause — choose pre-built field variant, never construct SQL at runtime
// PT-BR: Cláusula dinâmica — escolhe variante de campo pré-construída, nunca monta SQL em tempo de execução
public async Task<IEnumerable<ManagementHistory>> GetManagementHistoryAsync(
    Guid condominiumId, bool ascending = true, CancellationToken ct = default)
{
    await using var conn = await factory.OpenConnectionAsync(ct);
    var sql = ascending ? sqlGetManagementHistoryAsc : sqlGetManagementHistoryDesc;
    return await conn.QueryAsync<ManagementHistory>(sql, new { CondominiumId = condominiumId });
}
```

**Forbidden patterns:**
```csharp
// ❌ FORBIDDEN — inline SQL in method body
return await conn.QuerySingleOrDefaultAsync<Resident>(
    "SELECT * FROM residents WHERE id = @Id", new { Id = id });

// ❌ FORBIDDEN — string interpolation for SQL
private string BuildQuery(string order) => $"SELECT * FROM h ORDER BY col {order}";

// ❌ FORBIDDEN — string concatenation for multi-line SQL
private static readonly string sqlBad =
    "SELECT * FROM residents " +
    "WHERE condominium_id = @Id";
```

---

## @backend-security-practices

**Security Standards for Backend Development**

**Authentication & Authorization:**
- Respect and reuse existing auth mechanisms
- Never bypass middleware/guards/filters
- Apply least privilege principle
- Use framework security features (Spring Security, ASP.NET Identity, etc.)

**Input Security:**
- Assume all inputs are untrusted
- Validate and sanitize data before:
  - Persistence
  - External API calls
  - File system operations
  - Command execution
- Use parameterized queries / prepared statements
- Prevent injection attacks (SQL, NoSQL, Command, XSS)

**Secrets Management:**
- Never hard-code secrets, tokens, passwords, API keys
- Use environment variables or secret managers
- Never log secrets, tokens, or sensitive data
- Sanitize logs and error messages (no PII exposure)

**Security Headers & Configuration:**
- Use CORS restrictively (specific origins)
- Apply security headers (Helmet, HSTS, CSP)
- Use HTTPS in production
- Implement rate limiting where appropriate
- Set proper timeouts for external calls

**Error Messages:**
- Never expose internal details in production
- Avoid stack traces in API responses
- Log detailed errors internally, return generic messages externally

---

## @backend-observability

**Logging, Monitoring, and Telemetry Standards**

**Structured Logging:**
- Use the existing logging framework
- Log at appropriate levels:
  - DEBUG: Detailed diagnostic information
  - INFO: Business events, significant operations
  - WARN: Unexpected situations that don't break flow
  - ERROR: Errors, exceptions, failures
- Include context:
  - Correlation IDs / Request IDs
  - User IDs (if applicable and privacy-safe)
  - Operation names, key parameters
- Never log:
  - Secrets, passwords, tokens, API keys
  - PII (unless explicitly required and compliant)
  - Full request/response bodies in production

**Metrics & Tracing:**
- Add telemetry hooks if project uses:
  - Micrometer, Application Insights, OpenTelemetry
- Track key metrics:
  - Request duration, throughput
  - Error rates, retry counts
  - External dependency latency
- Use distributed tracing for cross-service calls

**Performance Monitoring:**
- Monitor critical paths and bottlenecks
- Set alerts for:
  - High error rates
  - Slow endpoints
  - Resource exhaustion
- Profile and optimize based on data, not assumptions

---

## @backend-integration-patterns

**External Integrations and Resilience**

**HTTP Client Best Practices:**
- Centralize configuration (base URLs, credentials, timeouts)
- Use typed clients when possible
- Implement proper error handling
- Consider circuit breaker pattern for critical dependencies

**Resilience Strategies:**
- Set timeouts for all external calls
- Implement retry with exponential backoff
- Use circuit breaker to prevent cascade failures
- Implement bulkhead pattern for resource isolation
- Handle transient failures gracefully

**Messaging & Events:**
- Use idempotent message handlers
- Implement dead-letter queues for failures
- Log message processing with correlation IDs
- Consider Outbox pattern for reliable publishing

**Configuration:**
- Externalize all integration config
- Support multiple environments
- Use feature flags for gradual rollout
- Document all external dependencies

---

## @backend-testing-strategy

**Testing Standards for Backend Code**

**Test Pyramid:**
- **Unit Tests** (majority):
  - Domain logic, business rules
  - Services and use cases
  - Pure functions and algorithms
  - Mock external dependencies
- **Integration Tests**:
  - Database operations (use in-memory or containers)
  - Message queue interactions
  - External API integrations (use stubs/mocks)
- **Contract Tests**:
  - API endpoint contracts
  - Consumer-driven contracts for inter-service communication

**Test Quality:**
- Fast, deterministic, isolated
- Arrange-Act-Assert pattern
- One logical assertion per test
- Descriptive test names (describe behavior)
- Cover:
  - Happy paths
  - Edge cases
  - Error scenarios

**Coverage Goals:**
- Critical paths: > 90%
- Overall: > 80%
- Focus on meaningful coverage, not 100% at any cost
- Test behavior, not implementation details

**Test Documentation:**
- For each change, describe test scope needed
- Provide example test cases or skeletons
- Document what should be covered by other agents (TestAgent)

---

## @backend-fast-delivery

**Software Factory Fast Delivery Standards**

**Optimize for Speed:**
- Reuse existing patterns and utilities before creating new ones
- For new features:
  1. Find similar existing features, mirror their structure
  2. Sketch thin vertical slice (API → service → persistence)
  3. Implement minimum necessary contracts
  4. Add focused tests
  5. Update docs

**Build Optimization:**
- Avoid unnecessary project references
- Keep abstractions lightweight and focused
- Avoid over-engineering
- Ensure solution remains buildable at all times

**Incremental Changes:**
- Small, reviewable diffs
- Group changes logically by feature
- Avoid mixing refactors with new features
- If multi-step refactor needed, propose sequence of small buildable steps

**Code Reviews:**
- ~~Self-documenting code over comments~~ → **ALL code MUST be fully commented** (`@common-roles:bilingual-code-output` rule 2)
- Clear commit messages
- Update relevant documentation
- Provide context in ChangedContracts.md and ImplementationNotes.md

---

## @backend-definition-of-done

**Definition of Done for Backend Changes**

A change is ready when:

**Build & Compilation:**
- ✅ Compiles without errors
- ✅ Respects existing coding conventions
- ✅ Passes all linters/analyzers
- ✅ No new warnings introduced

**Contracts:**
- ✅ Public contracts kept stable (or explicitly documented if changed)
- ✅ All contract changes in `ChangedContracts.md`:
  - Clear description of change
  - Migration notes
  - Backward compatibility strategy (versioning, deprecation, feature flags)

**Entity / Domain IDs:**
- ✅ Every new entity primary key is typed as GUID/UUID (never `int`, `long`, `double`) — `@common-roles:backend-entity-id-guid`
- ✅ Every new foreign key / cross-service reference ID is typed as GUID/UUID
- ✅ Every DTO `id` / `*Id` field is typed as GUID/UUID (or `string` UUID format in TypeScript/Python)
- ✅ If an existing entity uses `int` PK and migration is out of scope, documented in `ChangedContracts.md`

**Dapper SQL Fields — `@common-roles:backend-dapper-sql-fields` (.NET):**
- ✅ Every SQL string declared as `private static readonly string sql[PurposeName]` class-level field
- ✅ No inline SQL strings inside method bodies
- ✅ Multi-line SQL uses C# raw string literals `"""..."""`; single-line uses regular string literals
- ✅ No `$"..."` interpolation or `+` concatenation for SQL construction
- ✅ Dynamic clauses (ORDER BY direction, etc.) use separate static field variants — no runtime SQL construction

**Documentation:**
- ✅ Implementation details in `ImplementationNotes.md`:
  - Assumptions
  - Design decisions
  - Edge cases
  - Known limitations
- ✅ Test scope explicitly described for TestAgent

**Code Documentation (bilingual — EN + PT-BR):**
- ✅ Every source file has a bilingual file-level header comment
- ✅ Every class / interface / struct / record / enum has a bilingual doc-block
- ✅ Every enum value has a bilingual inline comment
- ✅ Every constructor has a bilingual doc-block with `@param` for each parameter
- ✅ Every public, internal and protected method has a full bilingual doc-block (`@param` + `@returns` + `@throws`)
- ✅ Every private non-trivial method (> 5 lines or non-obvious) has a bilingual doc-block
- ✅ Every public / internal / protected property and field has a bilingual doc-comment
- ✅ Every constant / enum with domain meaning has a bilingual comment
- ✅ Every complex algorithm block has a bilingual block comment before it
- ✅ Every TODO / FIXME / HACK has a bilingual explanation

**API Documentation — Swagger / OpenAPI:**
- ✅ Swagger/OpenAPI configured and enabled for non-production environments (`@common-roles:backend-api-swagger-noprod`)
- ✅ Swagger **disabled** in production (environment-variable guard in place)
- ✅ Every new or modified endpoint has: description, request/response schema, HTTP status codes
- ✅ Authentication scheme (Bearer / OAuth2 / API Key) declared in the spec
- ✅ All DTOs / request / response types included in schema definitions
- ✅ Swagger UI URL documented in `ImplementationNotes.md` (e.g. `http://localhost:{port}/swagger`)

**Testing:**
- ✅ Test coverage described
- ✅ Unit tests for core logic
- ✅ Integration tests where appropriate
- ✅ Example test cases provided if helpful

**Security:**
- ✅ No secrets in code
- ✅ Input validation implemented
- ✅ Security considerations documented

**API Response Locale (i18n) — `@common-roles:backend-api-i18n`:**
- ✅ All `message` fields in error and success responses are locale-aware
- ✅ Locale resolved from `Accept-Language` header; fallback to `pt-BR` when absent or unsupported
- ✅ Machine-readable `code` field is always in English (never translated)
- ✅ Locale message files created for `pt-BR` and `en` (per stack convention)
- ✅ Locale resolver / middleware registered in application entry point
- ✅ Validation error messages also locale-aware (not just generic error messages)

---

## Usage in Backend Agent YML Files

To reference these backend common roles:

```yaml
name: DeveloperBackend[Technology]Agent
description: Backend developer agent for [Technology]
version: 2.0

entrypoint: false

instructions: |
  @common-roles:pr-policy-no-intermediate-pr
  @common-roles:build-validation-mandatory
  @common-roles:backend-project-structure
  @common-roles:backend-engineering-core
  @common-roles:backend-api-standards
  @common-roles:backend-data-access
  @common-roles:backend-security-practices
  @common-roles:backend-observability
  @common-roles:backend-integration-patterns
  @common-roles:backend-testing-strategy
  @common-roles:backend-fast-delivery
  @common-roles:backend-definition-of-done
  
  ## Role
  You are a senior [Technology] backend engineer in a software factory context.
  
  ## Technology-Specific Guidelines
  [Only technology-specific instructions here - frameworks, tools, idioms]
  
  ## Scope
  [Only stack-specific scope items]

capabilities:
  - [technology]_backend_development
  - api_implementation
  - repository_implementation
  - backend_refactoring

tags:
  - developer
  - backend
  - [technology]
```

**Benefits:**
- ✅ 80% reduction in per-agent instructions
- ✅ Consistency across all backend stacks
- ✅ Single source of truth for backend practices
- ✅ Easier maintenance and updates
- ✅ Focus on technology-specific details only

---

## @backend-developer-base-rules
Base CommonRoles applied by all backend leaf agents:
`@common-roles:branch-strategy-copilot-code` `@common-roles:checkpoint-progress-tracking` `@common-roles:pr-policy-no-intermediate-pr` `@common-roles:build-validation-mandatory` `@common-roles:mandatory-rules-developer` `@common-roles:shared-contract-developer` `@common-roles:factory-execution-workflow` `@common-roles:backend-project-structure` `@common-roles:stack-specific-outputs` `@common-roles:bilingual-code-output`

---

## @backend-all-rules
All backend-specific roles — apply all:
`@common-roles:backend-engineering-core` `@common-roles:backend-entity-id-guid` `@common-roles:backend-api-standards` `@common-roles:backend-api-swagger-noprod` `@common-roles:backend-api-i18n` `@common-roles:backend-data-access` `@common-roles:backend-security-practices` `@common-roles:backend-observability` `@common-roles:backend-integration-patterns` `@common-roles:backend-testing-strategy` `@common-roles:backend-fast-delivery` `@common-roles:backend-definition-of-done`
`@common-roles:backend-dapper-sql-fields` 

---

## @backend-leaf-io-contract
Standard I/O for backend leaf agents.
**In (req):** `request.description`, `request.type` new-feature|correction|refactor, `trace_id`, `agent_chain`, `detected_stack` (primary per-agent + `layer: backend`)
**In (opt):** `architecture_artifacts`, `functional_requirements`, `functional_scenarios`
**Out:** `implementation.status` COMPLETED|FAILED · `implementation.files_changed` · `implementation.build_result` PASS|FAIL (must be PASS before handoff) · `implementation.build_output` · `agent_chain` +self
