# Cấu hình linter và trình biên dịch khởi đầu theo stack

> Chỉ đọc file này khi dựng khung dự án mới (`/khoi-tao` hoặc mốc "Khung dự án") hay khi thiết lập CI. Chép phần của stack đang dùng ra gốc repo.

## 1. TypeScript / Node.js / React / Vue (`tsconfig.json` & `eslint.config.mjs`)

`tsconfig.json` (nền chung):
```json
{
  "compilerOptions": {
    "target": "ES2023",
    "module": "ESNext",
    "moduleResolution": "Bundler",
    "strict": true,
    "noUncheckedIndexedAccess": true,
    "noImplicitOverride": true,
    "forceConsistentCasingInFileNames": true,
    "skipLibCheck": true
  }
}
```

`eslint.config.mjs` (kèm ép ranh giới `features/` tự động):
```js
import fs from "node:fs";
import tseslint from "typescript-eslint";

const features = fs.existsSync("./src/features") ? fs.readdirSync("./src/features") : [];

export default tseslint.config(
  ...tseslint.configs.strictTypeChecked,
  {
    rules: {
      "@typescript-eslint/no-explicit-any": "error",
      "@typescript-eslint/no-floating-promises": "error",
      ...(features.length > 0 && {
        "import/no-restricted-paths": ["error", {
          zones: [
            ...features.map((f) => ({ target: `./src/features/${f}`, from: "./src/features", except: [`./${f}`] })),
            { target: "./src/features", from: "./src/app" },
            { target: ["./src/components", "./src/hooks", "./src/lib", "./src/types"], from: ["./src/features", "./src/app"] },
          ],
        }],
      }),
    },
  },
);
```

## 2. Python (`pyproject.toml`)

```toml
[tool.ruff]
target-version = "py312"
line-length = 100

[tool.ruff.lint]
select = ["E", "F", "I", "UP", "B", "SIM", "FAST", "S"]

[tool.mypy]
python_version = "3.12"
strict = true

[tool.pytest.ini_options]
addopts = "--cov=src --cov-report=term-missing --cov-fail-under=80"
```

## 3. Go (`.golangci.yml`)

```yaml
version: "2"
linters:
  default: standard
  enable:
    - errcheck
    - errorlint
    - gosec
    - gocritic
    - revive
    - bodyclose
    - noctx
```

## 4. C# / .NET (`Directory.Build.props`)

```xml
<Project>
  <PropertyGroup>
    <TargetFramework>net10.0</TargetFramework>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
    <TreatWarningsAsErrors>true</TreatWarningsAsErrors>
    <AnalysisLevel>latest-recommended</AnalysisLevel>
    <EnforceCodeStyleInBuild>true</EnforceCodeStyleInBuild>
  </PropertyGroup>
</Project>
```

## 5. Flutter / Dart (`analysis_options.yaml`)

```yaml
include: package:very_good_analysis/analysis_options.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
```

