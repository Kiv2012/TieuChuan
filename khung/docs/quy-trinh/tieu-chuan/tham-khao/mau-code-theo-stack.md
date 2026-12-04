# Mẫu code chuẩn theo stack (tài liệu tham chiếu theo nhu cầu)

> Chỉ đọc mục tương ứng với stack đang làm khi cần xem mẫu code chi tiết cho xử lý lỗi, DI, validation hoặc boundary.

## 1. Envelope lỗi RFC 9457 (`api.md`)

```json
{
  "type": "https://api.example.com/problems/validation-error",
  "title": "Dữ liệu không hợp lệ",
  "status": 400,
  "code": "VALIDATION_ERROR",
  "detail": "Có 1 trường không hợp lệ",
  "traceId": "4bf92f3577b34da6a3ce929d0e0e4736",
  "errors": [{ "field": "email", "code": "INVALID_FORMAT", "message": "Email không đúng định dạng" }]
}
```

## 2. TypeScript / Node.js (`AppError`)

```ts
export class AppError extends Error {
  constructor(
    readonly code: string,
    message: string,
    readonly httpStatus = 500,
    options?: ErrorOptions, // { cause: err }
  ) {
    super(message, options);
    this.name = new.target.name;
  }
}
```

## 3. Python / FastAPI (`Annotated` dependency)

```python
DbSession = Annotated[AsyncSession, Depends(get_db)]

async def valid_order_id(order_id: UUID, db: DbSession) -> Order:
    order = await service.get_order(db, order_id)
    if order is None:
        raise OrderNotFound(order_id)
    return order

@router.get("/orders/{order_id}", response_model=OrderOut)
async def get_order(order: Annotated[Order, Depends(valid_order_id)]) -> Order:
    return order
```

## 4. Go (Repository dịch lỗi driver sang lỗi miền)

```go
func (r *Repository) FindByID(ctx context.Context, id uuid.UUID) (Order, error) {
    var o Order
    err := r.db.QueryRow(ctx, `SELECT id, status FROM orders WHERE id = $1`, id).Scan(&o.ID, &o.Status)
    if errors.Is(err, pgx.ErrNoRows) {
        return Order{}, ErrNotFound
    }
    if err != nil {
        return Order{}, fmt.Errorf("find order %s: %w", id, err)
    }
    return o, nil
}
```

## 5. Java / Spring Boot (`ProblemDetail` RFC 9457)

```java
@RestControllerAdvice
class GlobalExceptionHandler {
    @ExceptionHandler(OrderNotFoundException.class)
    ProblemDetail handleNotFound(OrderNotFoundException ex) {
        var problem = ProblemDetail.forStatusAndDetail(HttpStatus.NOT_FOUND, ex.getMessage());
        problem.setType(URI.create("https://api.example.com/problems/order-not-found"));
        problem.setProperty("code", "ORDER_NOT_FOUND");
        return problem;
    }
}
```

## 6. C# / ASP.NET Core (Minimal API + Validation RFC 9457)

```csharp
public sealed record CreateOrderRequest(Guid CustomerId, IReadOnlyList<OrderLineDto> Lines);

app.MapPost("/orders", async (CreateOrderRequest req, IValidator<CreateOrderRequest> validator,
    IOrderService orders, CancellationToken ct) =>
{
    var check = await validator.ValidateAsync(req, ct);
    if (!check.IsValid) return ApiProblems.Validation(check);
    var order = await orders.CreateAsync(req, ct);
    return Results.Created($"/orders/{order.Id}", order);
}).RequireAuthorization("orders:write");
```

## 7. PHP / Laravel (Controller mỏng + Action + Resource)

```php
final class OrderController extends Controller
{
    public function store(StoreOrderRequest $request, CreateOrderAction $createOrder): JsonResponse
    {
        $order = $createOrder->execute(OrderData::fromArray($request->validated()));

        return OrderResource::make($order)->response()->setStatusCode(201);
    }
}
```

## 8. Flutter / Dart (`sealed class` + exhaustive `switch`)

```dart
sealed class OrderState { const OrderState(); }
final class OrderLoading extends OrderState { const OrderLoading(); }
final class OrderLoaded extends OrderState { const OrderLoaded(this.order); final Order order; }
final class OrderFailed extends OrderState { const OrderFailed(this.message); final String message; }

return switch (state) {
  OrderLoading() => const Center(child: CircularProgressIndicator()),
  OrderLoaded(:final order) => OrderView(order: order),
  OrderFailed(:final message) => ErrorView(message: message, onRetry: cubit.load),
};
```

## 9. React / Next.js (Server Component mỏng)

```tsx
export default async function OrderPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const order = await getOrderForCurrentUser(id);
  if (!order) notFound();
  return <OrderDetail order={toOrderView(order)} />;
}
```

## 10. React Native / Expo (Validate param từ deep link)

```tsx
const Params = z.object({ id: z.string().uuid() });

export default function OrderRoute() {
  const parsed = Params.safeParse(useLocalSearchParams());
  if (!parsed.success) return <NotFoundScreen />;
  return <OrderScreen orderId={parsed.data.id} />;
}
```

## 11. Vue 3 / Nuxt (`<script setup lang="ts">` + `useFetch`)

```vue
<script setup lang="ts">
const props = defineProps<{ orderId: string }>()
const emit = defineEmits<{ cancel: [id: string] }>()
const { data: order, status, error } = await useFetch(() => `/api/orders/${props.orderId}`)
</script>

<template>
  <p v-if="status === 'pending'">Đang tải…</p>
  <p v-else-if="error" role="alert">Không tải được đơn hàng.</p>
  <OrderSummary v-else-if="order" :order="order" @cancel="emit('cancel', props.orderId)" />
</template>
```

