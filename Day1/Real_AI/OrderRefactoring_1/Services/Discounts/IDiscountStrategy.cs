namespace OrderRefactoring_1.Services.Discounts
{
    public interface IDiscountStrategy
    {
        string CouponCode { get; }

        decimal CalculateDiscount(
            decimal subTotal,
            decimal customerCurrentBalance);
    }
}
