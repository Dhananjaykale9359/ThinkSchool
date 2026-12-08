namespace OrderRefactoring_1.Services.Discounts
{
    public class Save5DiscountStrategy : IDiscountStrategy
    {
        public string CouponCode => "SAVE5";

        public decimal CalculateDiscount(
            decimal subTotal,
            decimal customerCurrentBalance)
        {
            return subTotal * 0.05m;
        }
    }
}
