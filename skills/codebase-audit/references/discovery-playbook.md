# Discovery Playbook — Nhận diện Stack & Cấu trúc

Dùng ở Pha 0. Mục tiêu: từ manifest files và đặc trưng thư mục, xác định chính xác
stack mà không cần đọc business code.

## 1. Manifest files → Stack

| File | Hệ sinh thái | Đọc thêm gì |
|---|---|---|
| `package.json` | Node.js/JS/TS | `dependencies` → framework; `scripts` → cách build/run; `engines` → version Node |
| `tsconfig.json` | TypeScript | `paths` (alias import), `strict` mode |
| `pom.xml` / `build.gradle(.kts)` | Java/Kotlin | parent/BOM → Spring Boot version; modules → multi-module |
| `*.csproj` / `*.sln` | .NET | `TargetFramework`; PackageReference → ASP.NET Core, EF Core |
| `requirements.txt` / `pyproject.toml` / `Pipfile` | Python | django/flask/fastapi trong deps |
| `go.mod` | Go | module path, deps: gin/echo/fiber/chi |
| `composer.json` | PHP | laravel/symfony trong require |
| `Gemfile` | Ruby | rails version |
| `pubspec.yaml` | Dart/Flutter | — |
| `Cargo.toml` | Rust | actix/axum/rocket |

Lưu ý monorepo: tìm `pnpm-workspace.yaml`, `lerna.json`, `nx.json`, `turbo.json`,
`settings.gradle` nhiều module, `.sln` nhiều project, hoặc nhiều manifest ở thư mục con.

## 2. Nhận diện framework từ dependencies

- **Node**: `express`, `@nestjs/core`, `fastify`, `koa`, `next`, `nuxt`, `react`,
  `vue`, `@angular/core`. ORM: `prisma`, `typeorm`, `sequelize`, `mongoose`, `knex`,
  `drizzle-orm`.
- **Java**: `spring-boot-starter-web` (REST), `spring-cloud-*` (microservice),
  `spring-boot-starter-data-jpa` (Hibernate), `mybatis`, `quarkus`, `micronaut`.
- **.NET**: `Microsoft.AspNetCore.*`, `Microsoft.EntityFrameworkCore.*`, `Dapper`,
  `MediatR` (dấu hiệu CQRS), `MassTransit`/`NServiceBus` (messaging).
- **Python**: `django`, `djangorestframework`, `flask`, `fastapi`, `sqlalchemy`,
  `celery` (async task), `alembic` (migration).
- **PHP**: `laravel/framework`, `symfony/*`, `doctrine/orm`.

## 3. Nhận diện database & hạ tầng

- Connection string: grep `DATABASE_URL|jdbc:|Server=|mongodb://|redis://|amqp://|kafka`
  trong file config, `.env.example`, `appsettings*.json`, `application*.yml|properties`,
  `config/*.js|ts|py`.
- Migration folder: `migrations/`, `db/migrate/`, `prisma/migrations/`,
  `src/main/resources/db/migration` (Flyway), `alembic/versions/`.
- Hạ tầng: `Dockerfile`, `docker-compose*.yml` (đọc để biết toàn bộ service phụ thuộc —
  rất giá trị), `k8s/`/`helm/`/`charts/`, `.github/workflows/`, `.gitlab-ci.yml`,
  `Jenkinsfile`, `terraform/`/`*.tf`, `serverless.yml`.

## 4. Tìm entry point & routing theo framework (dùng ở Pha 2)

| Framework | Entry point | Pattern grep route |
|---|---|---|
| Express/Koa/Fastify | `index.js|ts`, `app.js|ts`, `server.ts` | `\.(get|post|put|patch|delete)\(` , `router\.` |
| NestJS | `main.ts` | `@(Get|Post|Put|Patch|Delete|Controller)\(` |
| Next.js | `app/` hoặc `pages/api/` | cấu trúc thư mục = route |
| Spring | class có `@SpringBootApplication` | `@(Get|Post|Put|Delete|Request)Mapping` |
| ASP.NET Core | `Program.cs`, `Startup.cs` | `\[Http(Get|Post|Put|Delete)\]`, `Map(Get|Post|...)\(` minimal API, `[Route` |
| Django | `manage.py`, `settings.py` | `urls.py` (`path\(|re_path\(`), DRF `ViewSet|APIView` |
| FastAPI | `main.py` | `@(app|router)\.(get|post|put|delete)\(` |
| Flask | `app.py` | `@app\.route\(|@bp\.route\(` |
| Laravel | `routes/web.php`, `routes/api.php` | `Route::(get|post|...)` |
| Rails | `config/routes.rb` | `resources :|get '|post '` |
| Go (gin/echo/chi) | `main.go`, `cmd/` | `\.(GET|POST|PUT|DELETE)\(|HandleFunc\(` |
| gRPC | — | file `*.proto`, `service \w+ \{` |
| GraphQL | — | `*.graphql|gql`, `type Query|Mutation`, resolver folder |

## 5. Lệnh đo quy mô gợi ý

```bash
# Đếm file nguồn theo extension (loại trừ thư mục rác)
find . -type f \( -name "*.ts" -o -name "*.js" -o -name "*.java" -o -name "*.cs" \
  -o -name "*.py" -o -name "*.go" -o -name "*.php" -o -name "*.rb" \) \
  -not -path "*/node_modules/*" -not -path "*/vendor/*" -not -path "*/dist/*" \
  -not -path "*/.git/*" -not -path "*/build/*" -not -path "*/target/*" \
  | sed 's/.*\.//' | sort | uniq -c | sort -rn

# Tổng LOC (nếu có cloc thì ưu tiên: cloc . --exclude-dir=node_modules,vendor,dist)
# Top 20 file lớn nhất (ứng viên god class / vùng rủi ro)
find . -type f -name "*.<ext>" -not -path "*/node_modules/*" -not -path "*/.git/*" \
  -exec wc -l {} + | sort -rn | head -21

# Đếm TODO/FIXME/HACK
grep -rniE "TODO|FIXME|HACK|XXX" --include="*.<ext>" . \
  --exclude-dir={node_modules,vendor,dist,.git} | wc -l
```

## 6. Tín hiệu chất lượng nhanh (ghi vào overview)

- Có thư mục `tests/`/`__tests__/`/`*Test.java`/`*.spec.ts` không, tỷ lệ so với file nguồn.
- Có linter/formatter config: `.eslintrc*`, `.prettierrc*`, `ruff.toml`, `.editorconfig`.
- README có hướng dẫn chạy không; có `Makefile`/`scripts` chuẩn hóa không.
- Git: `git log --oneline | head` xem độ active; `git shortlog -sn | head` xem
  số contributor (tín hiệu bus factor).
