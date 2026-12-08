namespace OrderRefactoring_1.Services.Discounts
{
    public class WelcomeDiscountStrategy : IDiscountStrategy
    {
        public string CouponCode => "WELCOME";

        public decimal CalculateDiscount(
            decimal subTotal,
            decimal customerCurrentBalance)
        {
            return customerCurrentBalance == 0 ? 100m : 0m;
        }
    }
}
