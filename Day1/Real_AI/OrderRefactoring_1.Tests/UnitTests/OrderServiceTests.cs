
using Microsoft.Extensions.Logging.Abstractions;
using Moq;
using OrderRefactoring_1.DTOs;
using OrderRefactoring_1.Models;
using OrderRefactoring_1.Repositories;
using OrderRefactoring_1.Services;

namespace OrderRefactoring_1.Tests.UnitTests;

public class OrderServiceTests
{
    private readonly Mock<IOrderRepository> _repository = new();

    private OrderService CreateService()
    {
        return new OrderService(
            _repository.Object,
            NullLogger<OrderService>.Instance);
    }

    private void SetupValidData(
        decimal creditLimit = 500000,
        int stock = 10)
    {
        _repository
            .Setup(r => r.GetCustomerByIdAsync(
                1, It.IsAny<CancellationToken>()))
            .ReturnsAsync(new Customer
            {
                Id = 1,
                Name = "Ganesh",
                Email = "ganesh@gmail.com",
                IsActive = true,
                CreditLimit = creditLimit,
                CurrentBalance = 0
            });

        _repository
            .Setup(r => r.GetProductsByIdsAsync(
                It.IsAny<List<int>>(),
                It.IsAny<CancellationToken>()))
            .ReturnsAsync(new List<Product>
            {
                new Product
                {
                    Id = 1,
                    Name = "Laptop",
                    Price = 50000,
                    StockQuantity = stock,
                    IsAvailable = true
                }
            });

        _repository
            .Setup(r => r.SaveOrderAsync(
                It.IsAny<Order>(),
                It.IsAny<CancellationToken>()))
            .Callback<Order, CancellationToken>((order, token) =>
            {
                order.Id = 100;
            })
            .Returns(Task.CompletedTask);
    }

    private CreateOrderRequest ValidRequest(int quantity = 2)
    {
        return new CreateOrderRequest
        {
            CustomerId = 1,
            ShippingAddress = "Pune, Maharashtra",
            Items = new List<CreateOrderLine>
            {
                new CreateOrderLine
                {
                    ProductId = 1,
                    Quantity = quantity
                }
            }
        };
    }

    [Fact]
    public async Task CreateOrderAsync_ValidRequest_ReturnsSuccess()
    {
        SetupValidData();

        var service = CreateService();

        var result = await service.CreateOrderAsync(
            ValidRequest(),
            CancellationToken.None);

        Assert.True(result.Success);
        Assert.Equal(100, result.OrderId);
        Assert.Equal(1, result.CustomerId);
        Assert.Equal(2, result.ItemCount);
        Assert.Equal(100000m, result.SubTotal);
        Assert.Equal(118000m, result.GrandTotal);

        _repository.Verify(
            r => r.SaveOrderAsync(
                It.IsAny<Order>(),
                It.IsAny<CancellationToken>()),
            Times.Once);
    }

    [Fact]
    public async Task CreateOrderAsync_QuantityExceedsStock_ThrowsException()
    {
        SetupValidData(stock: 10);

        var service = CreateService();

        await Assert.ThrowsAsync<InvalidOperationException>(
            () => service.CreateOrderAsync(
                ValidRequest(quantity: 11),
                CancellationToken.None));

        _repository.Verify(
            r => r.SaveOrderAsync(
                It.IsAny<Order>(),
                It.IsAny<CancellationToken>()),
            Times.Never);
    }

    [Fact]
    public async Task CreateOrderAsync_InsufficientCredit_ThrowsException()
    {
        SetupValidData(creditLimit: 100000);

        var service = CreateService();

        await Assert.ThrowsAsync<InvalidOperationException>(
            () => service.CreateOrderAsync(
                ValidRequest(quantity: 2),
                CancellationToken.None));

        _repository.Verify(
            r => r.SaveOrderAsync(
                It.IsAny<Order>(),
                It.IsAny<CancellationToken>()),
            Times.Never);
    }
}
