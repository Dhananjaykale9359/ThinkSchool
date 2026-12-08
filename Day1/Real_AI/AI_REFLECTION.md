AI Reflection

During this task, I used Claude Code to help refactor the discount calculation logic using the Strategy Pattern. Claude helped separate discount rules into individual strategy classes, making it easier to introduce new coupon types without changing the main OrderService logic. While reviewing the changes, I identified a compatibility issue: the existing unit tests used a two-parameter constructor, whereas the updated service required a third parameter for discount strategies. I resolved this by adding a constructor overload to support the existing tests.

Claude also helped me with validation test cases for negative quantity, zero quantity, and invalid product IDs. I reviewed the suggested test cases and ran the test suite to verify the implementation.

One important lesson was that AI-generated code can look correct but still introduce compatibility problems. I should always inspect the diff, understand the code, and run tests instead of accepting suggestions blindly.