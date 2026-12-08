namespace OrderRefactoring_1.Services.Discounts
{
    public class Save10DiscountStrategy : IDiscountStrategy
    {
        public string CouponCode => "SAVE10";

        public decimal CalculateDiscount(
            decimal subTotal,
            decimal customerCurrentBalance)
        {
            return subTotal * 0.10m;
        }
    }
}
