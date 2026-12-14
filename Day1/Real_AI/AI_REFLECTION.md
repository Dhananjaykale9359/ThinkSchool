# AI Reflection

**What Claude Code got right:** Claude moved the coupon `if / else if` chain out of `OrderService` and replaced it with the Strategy Pattern: an `IDiscountStrategy` interface and one class each for SAVE10, SAVE5 and WELCOME. The service receives them as `IEnumerable<IDiscountStrategy>`, and `Program.cs` registers all three, so a new coupon only needs a new class and one registration.

**Where I could have caught Claude's bug:** Claude did not get everything right. In my first commit it added a two-parameter constructor "for existing unit tests" that created the strategies with `new`. That undermined the refactor by bypassing dependency injection. I found it during review and removed it. I could have caught it straight away by checking every constructor and searching the service for `new ...Strategy()`. The tests passed, but passing tests did not prove the design was correct.

**What GitHub Copilot got wrong:** Copilot drafted the three validation tests but expected `InvalidOperationException`, while the service throws `ArgumentException`. It also called `ValidRequest(productId: -1)`, a parameter that helper does not have.

**What I corrected:** I changed the expected exception to `ArgumentException` and set `request.Items[0].ProductId = -1` on a valid request instead. I also made each test load valid mock data and assert the validation message, so validation is clearly the reason the order fails and `SaveOrderAsync` is never called. Finally, I added an integration test proving the SAVE10 registration works through real DI. All 14 tests pass.

**At 2 AM IST in production:** I would reach for Claude Code first, because it can trace a failure across controllers, services and repositories and run the tests. I would then use Copilot for small in-editor fixes, and review every change before deploying.
