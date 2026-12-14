# REFACTOR_NOTES.md

## 1. God Method

**Original Problem:**
- The `CreateOrder` method handled the complete order-processing workflow.
- It contained validation, calculations, database operations, and response generation.

**Consequence:**
- The method was difficult to understand and maintain.
- Changes in one part of the workflow could affect other operations.

**Intended Fix:**
- Divide responsibilities into Controller, Service, and Repository layers.
- Keep methods focused on specific tasks.

---

## 2. Fat Controller

**Original Problem:**
- The controller contained business logic along with HTTP request handling.
- It performed multiple operations instead of delegating them.

**Consequence:**
- The controller became unnecessarily large.
- Reusing business logic in other parts of the application became difficult.

**Intended Fix:**
- Move order-processing logic into `OrderService`.
- Keep the controller responsible for handling HTTP requests and responses.

---

## 3. Mixed Responsibilities

**Original Problem:**
- Request validation, product calculations, stock updates, and database operations were handled together.

**Consequence:**
- Different responsibilities were tightly connected.
- Changes to one operation made the code harder to manage.

**Intended Fix:**
- Separate responsibilities into dedicated classes.
- Follow the Controller, Service, and Repository pattern.

---

## 4. Direct Database Access

**Original Problem:**
- Business logic directly interacted with Entity Framework Core and database operations.

**Consequence:**
- Business logic became dependent on database implementation.
- Testing individual components became difficult.

**Intended Fix:**
- Create `IOrderRepository` and `OrderRepository`.
- Move database-related operations into the repository layer.

---

## 5. Repeated Validation Logic

**Original Problem:**
- Different input checks were performed throughout the large order-processing method.

**Consequence:**
- Validation rules were difficult to manage.
- Updating validation requirements could require changes in multiple places.

**Intended Fix:**
- Centralize order-related validation in `OrderService`.
- Keep validation checks organized and reusable.

---

## 6. Empty Catch Blocks

**Original Problem:**
- Some exception handling blocks contained empty `catch` statements.
- Exceptions were caught without logging or meaningful handling.

**Consequence:**
- Errors could be silently ignored.
- Identifying and debugging application failures became difficult.

**Intended Fix:**
- Remove unnecessary empty catch blocks.
- Handle expected exceptions specifically and log meaningful information.

---

## 7. Synchronous Database Operations

**Original Problem:**
- Database operations were performed synchronously inside an asynchronous request workflow.

**Consequence:**
- Threads could remain blocked while waiting for database operations.
- Application scalability and responsiveness could be affected.

**Intended Fix:**
- Use asynchronous EF Core methods such as `FirstOrDefaultAsync`, `ToListAsync`, and `SaveChangesAsync`.
- Use `await` for database operations.

---

## 8. Missing Cancellation Support

**Original Problem:**
- Database operations did not consistently support request cancellation.

**Consequence:**
- Unnecessary database operations could continue after a client cancelled the request.
- Application resources could be used unnecessarily.

**Intended Fix:**
- Pass `CancellationToken` from the controller to the service and repository.
- Use cancellation-aware asynchronous EF Core methods.

---

## 9. Unstructured Exception Handling

**Original Problem:**
- Different application errors were not handled through a consistent error-response approach.

**Consequence:**
- API error responses could be inconsistent.
- Debugging and understanding failures became more difficult.

**Intended Fix:**
- Handle expected exceptions with specific catch blocks in `OrderController` (`ArgumentException` → 400, `KeyNotFoundException` → 404, `InvalidOperationException` → 400).
- Future work: centralized exception handling using ProblemDetails is not implemented yet. Unexpected exceptions currently use the default ASP.NET Core behavior.

---

## 10. Hardcoded Business Values

**Original Problem:**
- Tax rates, shipping charges, and discount-related values were embedded directly in business logic.

**Consequence:**
- Changing business rules required modifying the processing code.
- Important business values were difficult to identify.

**Intended Fix:**
- Use named constants for fixed business values.
- Keep pricing and order calculations organized inside `OrderService`.

---

## 11. Anonymous API Response

**Original Problem:**
- The controller returned an anonymous object containing order details and calculated values.

**Consequence:**
- The response structure was difficult to reuse and maintain.
- Managing API response properties became difficult.

**Intended Fix:**
- Create `CreateOrderResponse` and `OrderItemResponse` DTO classes.
- Return a strongly typed response from the API.

---

## 12. Inefficient Product Retrieval

**Original Problem:**
- Product information could be retrieved through multiple individual database queries.

**Consequence:**
- Unnecessary database calls could increase response time.
- Database access became less efficient when processing multiple products.

**Intended Fix:**
- Retrieve all requested products together using a repository method.
- Use a single query with `Where` and `Contains`.

---

## 13. Difficult Unit Testing

**Original Problem:**
- Business logic was closely connected to controller and database responsibilities.
- Individual operations were difficult to test independently.

**Consequence:**
- Testing different order-processing scenarios became complicated.
- Changes could introduce bugs without being detected easily.

**Intended Fix:**
- Introduce interfaces such as `IOrderService` and `IOrderRepository`.
- Use dependency injection to make components independently testable.
- Add unit tests for service logic.

---

## 14. Poor Separation of API Contracts

**Original Problem:**
- Request handling and response-related information were mixed with the main order-processing workflow.

**Consequence:**
- Changes to API response requirements could affect business logic.
- The API contract became harder to maintain.

**Intended Fix:**
- Use dedicated DTO classes such as `CreateOrderRequest` and `CreateOrderResponse`.
- Keep API request and response models separate from database entities.

---

## 15. Potential Stock and Credit Calculation Errors

**Original Problem:**
- Stock availability and customer credit calculations required careful validation during order processing.

**Consequence:**
- Incorrect validation could allow invalid quantities or orders exceeding available customer credit.
- Incorrect calculations could affect order accuracy.

**Intended Fix:**
- Validate requested quantities against available stock.
- Check customer credit availability before saving an order.
- Keep these business rules inside `OrderService`.

---

# Refactoring Architecture

The application follows a layered architecture to separate responsibilities and improve maintainability.

### 1. Controller Layer
- Handles incoming HTTP requests.
- Calls the order service through `IOrderService`.
- Returns appropriate HTTP status codes.
- Uses strongly typed API responses.

**Main file:** `Controllers/OrderController.cs`

### 2. Service Layer
- Contains the main order-processing business logic.
- Validates customers and products.
- Calculates discounts, taxes, shipping charges, and order totals.
- Checks product stock and customer credit limits.
- Creates and processes orders.

**Main files:**
- `Services/IOrderService.cs`
- `Services/OrderService.cs`

### 3. Repository Layer
- Handles database communication using Entity Framework Core.
- Retrieves customers and products asynchronously.
- Saves orders and related entity changes.
- Supports cancellation using `CancellationToken`.

**Main files:**
- `Repositories/IOrderRepository.cs`
- `Repositories/OrderRepository.cs`

### 4. Data Layer
- Contains the database context and entity configurations.
- Manages database operations through Entity Framework Core.
- Uses SQLite as the database provider.

**Main file:** `Data/ApplicationDbContext.cs`

### Architecture Flow

```text
       HTTP Request
             |
             v
    OrderController
             |
             v
       IOrderService
             |
             v
       OrderService
             |
             v
     IOrderRepository
             |
             v
      OrderRepository
             |
             v
       ApplicationDbContext
             |
             v
          SQLite
```

---

# Discount Strategy Pattern

**Why:** The original controller calculated coupons with an `if / else if` chain (`SAVE10`, `SAVE5`, `WELCOME`). Every new coupon meant editing the main order method, and the rules could not be tested on their own.

**`IDiscountStrategy`:** The common contract for every discount rule. It exposes the `CouponCode` it handles and `CalculateDiscount(subTotal, customerCurrentBalance)`.

**Individual strategies** (`Services/Discounts/`):
- `Save10DiscountStrategy`: 10% of the subtotal.
- `Save5DiscountStrategy`: 5% of the subtotal.
- `WelcomeDiscountStrategy`: a flat 100 discount, only when the customer's current balance is 0.

**Dependency injection:** Each strategy is registered in `Program.cs` as `IDiscountStrategy`. `OrderService` receives them all as `IEnumerable<IDiscountStrategy>` and never creates one with `new`. It trims the coupon, matches it case-insensitively against `CouponCode`, and adds a warning instead of a discount when no strategy matches. The total discount is capped between 0 and the subtotal.

**Adding a new discount:** Create a new class that implements `IDiscountStrategy` and register it in `Program.cs`. `OrderService` does not change.

**Verification:** Unit tests cover each coupon, mixed case and whitespace, unknown coupons and the WELCOME positive-balance case. An integration test sends `SAVE10` through the real DI container to prove the registrations work.

---

# Testing Status

Latest run of `dotnet test` on `OrderRefactoring_1.Tests`: **14 tests passed, 0 failed, 0 skipped.**

| Test Type | Test Scenario | Status |
|---|---|---|
| Unit | Successful order creation with valid customer and products | Passed |
| Unit (4 cases) | SAVE10, ` save10 ` (mixed case and whitespace), SAVE5 and WELCOME apply the correct discount | Passed |
| Unit | WELCOME gives no discount when the customer's balance is positive | Passed |
| Unit | Unknown coupon gives no discount and adds a warning to the message | Passed |
| Unit | Quantity above available stock is rejected | Passed |
| Unit | Order above available customer credit is rejected | Passed |
| Unit | Negative quantity is rejected with `ArgumentException` and the order is not saved | Passed |
| Unit | Zero quantity is rejected with `ArgumentException` and the order is not saved | Passed |
| Unit | Invalid product ID is rejected with `ArgumentException` and the order is not saved | Passed |
| Integration | POST `/api/orders` with a valid request returns 200 through `WebApplicationFactory` | Passed |
| Integration | POST `/api/orders` with `SAVE10` applies a 10% discount through the real `Program.cs` DI registrations | Passed |

### Application Verification

- Application build: Successful.
- Application startup: Successful (the integration tests start the real application).
- Database connection: Verified by the integration tests against a temporary SQLite database.
- Development seed data: Executed during integration test startup.
- API endpoint tests: Passed.
- Automated test execution: 14 passed, 0 failed, 0 skipped.

### Conclusion

The refactored application now has a clear separation of responsibilities and uses dependency injection, asynchronous database operations, cancellation support, typed responses, and the Strategy Pattern for discounts.

Unit and integration tests confirm the order workflow, validation rules, discount strategies and DI registrations. Centralized ProblemDetails exception handling remains future work.

