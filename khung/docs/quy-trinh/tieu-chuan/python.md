# Tiêu chuẩn: Python

> Áp dụng cho: Python 3.12+, FastAPI với Pydantic v2, Django 5.x+ (kèm Django REST Framework). Đọc kèm [chung.md](chung.md), [api.md](api.md), [co-so-du-lieu.md](co-so-du-lieu.md). Nguồn tham khảo: zhanymkanov/fastapi-best-practices, PEP 8, Django documentation, ECC rules (MIT).

## 1. Cấu trúc thư mục

```text
src/app/
├── main.py              # create_app(): router, exception handler, lifespan
├── config.py            # Settings (pydantic-settings), đọc env một lần
├── database.py
└── orders/              # một package cho mỗi miền nghiệp vụ
    ├── router.py        # endpoint mỏng
    ├── schemas.py       # Pydantic request/response
    ├── service.py       # nghiệp vụ
    ├── dependencies.py  # validate + nạp tài nguyên (valid_order_id)
    └── exceptions.py
tests/orders/test_service.py
```

- FastAPI: router chỉ nhận request, gọi service, trả response schema. Import chéo miền ghi rõ tên module: `from app.auth import service as auth_service`.
- Django: mỗi app là một miền nhỏ và tập trung; nghiệp vụ nằm trong `services.py`/`selectors.py`, không dồn vào view, `save()` hay signal.

## 2. Đặt tên và phong cách

- PEP 8: `snake_case` cho hàm, biến, module; `PascalCase` cho class; `UPPER_SNAKE_CASE` cho hằng số; thêm `_` đầu tên cho thành phần nội bộ.
- Type hint cho mọi hàm (tham số và giá trị trả về); code mới qua được mypy `--strict` hoặc pyright `strict`.
- Ruff vừa lint vừa format (thay black, isort, flake8), bật thêm nhóm luật `B` (bugbear) và `FAST`; cấu hình mọi công cụ trong `pyproject.toml` (mẫu tại [tham-khao/cau-hinh-linter-mau.md](tham-khao/cau-hinh-linter-mau.md) §2).
- FastAPI: khai báo dependency bằng `Annotated[Session, Depends(get_db)]`, không để `Depends(...)` làm giá trị mặc định (Ruff B008, FAST002).
- Pydantic cho mọi dữ liệu qua biên; tách riêng schema tạo, schema cập nhật và schema trả về. Dữ liệu bất biến: `@dataclass(frozen=True)`, `ConfigDict(frozen=True)`.
- Dùng `pathlib`, f-string, context manager (`with`) cho tài nguyên. Không dùng giá trị mặc định có thể thay đổi (`def f(items=[])`).

## 3. Xử lý lỗi và log

- Exception riêng theo miền (`class OrderNotFound(AppError)`). Chỉ bắt exception cụ thể; khi bọc lỗi giữ nguyên nguyên nhân: `raise PaymentFailed(...) from exc`.
- FastAPI: đăng ký `exception_handler` cho `AppError` và `RequestValidationError` để trả envelope trong [api.md](api.md). DRF: cấu hình `EXCEPTION_HANDLER` riêng.
- Kiểm tra cần đến DB (bản ghi có tồn tại, có thuộc người dùng hiện tại không) đặt trong dependency để nhiều route dùng lại.
- `logging` (hoặc structlog) với `logger = logging.getLogger(__name__)`, log JSON ở production; trong `except` dùng `logger.exception(...)` để giữ traceback. Mẫu dependency `Annotated` nạp và kiểm tra tài nguyên: xem [tham-khao/mau-code-theo-stack.md](tham-khao/mau-code-theo-stack.md) §3.

## 4. Kiểm thử

- pytest + pytest-cov; dùng fixture thay cho setup lặp lại, `@pytest.mark.parametrize` cho nhiều trường hợp.
- FastAPI: `httpx.AsyncClient` với `ASGITransport` (hoặc `TestClient`); ghi đè đúng dependency qua `app.dependency_overrides` và dọn sạch sau mỗi test.
- Django: pytest-django, factory_boy thay cho fixture JSON; `django_assert_num_queries` để bắt N+1.
- Test tích hợp chạy với DB cùng loại với production (Testcontainers hoặc docker compose). Quy trình: [03-kiem-thu.md](../03-kiem-thu.md).

## 5. Bảo mật

- Cấu hình qua `pydantic-settings` (FastAPI) hoặc `django-environ`. Production: `DEBUG=False`, `ALLOWED_HOSTS` và `SECRET_KEY` lấy từ env.
- SQL dùng ORM hoặc `text()` với tham số bind, không đưa f-string vào câu SQL. Không `pickle.loads`, `yaml.load` (dùng `yaml.safe_load`), `eval`, `subprocess` với `shell=True` trên dữ liệu từ bên ngoài.
- Django: giữ CSRF middleware, ưu tiên hasher argon2. JWT kiểm tra đủ `exp`, `iss`, `aud` và cố định thuật toán.
- CI chạy `bandit -r src` và `pip-audit`. Chi tiết: [05-bao-mat.md](../05-bao-mat.md).

## 6. Hiệu năng

- Trong `async def` không gọi hàm chặn (`requests`, `time.sleep`, driver DB đồng bộ, đọc file lớn). Dùng thư viện async (`httpx`, `asyncpg`, SQLAlchemy async), hoặc khai báo route là `def` để FastAPI chạy trong threadpool. Việc nặng CPU đưa sang worker (Celery, ARQ).
- SQLAlchemy async: tạo session bằng `async_sessionmaker(engine, expire_on_commit=False)`, vì đọc thuộc tính đã hết hạn sau commit sẽ kéo I/O ngầm và lỗi; nạp quan hệ trước bằng `selectinload`, không dựa vào lazy load.
- Django ORM: `select_related` cho FK, `prefetch_related` cho quan hệ nhiều, `only()`/`values()` khi cần ít cột, `bulk_create`/`bulk_update` cho lô.
- Tạo client HTTP và engine DB một lần trong lifespan, tái sử dụng; không tạo mới mỗi request.

## 7. Lệnh chuẩn

Mặc định dùng uv; repo dùng pip hoặc Poetry thì đổi tương ứng (`pip install -r requirements.txt` trong venv, `poetry install`).

| Việc | Lệnh |
|---|---|
| Cài đặt | `uv sync` (CI: `uv sync --locked`) |
| Chạy dev | `uv run fastapi dev src/app/main.py` · Django: `uv run python manage.py runserver` |
| Build | `uv build` (thư viện) hoặc `docker build .` (dịch vụ) |
| Lint | `uv run ruff check .` |
| Format | `uv run ruff format .` |
| Typecheck | `uv run mypy src` (hoặc `uv run pyright`) |
| Test | `uv run pytest` |
| Test + độ phủ | `uv run pytest --cov=src --cov-report=term-missing --cov-fail-under=80` |

## 8. Không được làm

- Gọi I/O đồng bộ bên trong `async def`; lazy load quan hệ trong session async.
- `except:` trần (bắt cả `KeyboardInterrupt`, `SystemExit`), `except Exception: pass`.
- Đọc `os.environ` rải rác thay vì qua `Settings`.
- Cài package vào Python hệ thống thay vì venv; chạy `makemigrations` trên server production.
