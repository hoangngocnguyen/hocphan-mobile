- thêm vào giỏ chỉ thực hiện được khi đăng nhập, nếu chưa đăng nhập thì hiển thị `SnackBar` với thông báo “Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng”.

- API lấy giỏ hàng của người dùng:
ví dụ: https://dummyjson.com/carts/user/1
{
  "carts": [
    {
      "id": 1,
      "products": [
        {
          "id": 162,
          "title": "Blue Frock",
          "price": 29.99,
          "quantity": 4,
          "total": 119.96,
          "discountPercentage": 12.13,
          "discountedTotal": 105.41,
          "thumbnail": "https://cdn.dummyjson.com/product-images/tops/blue-frock/thumbnail.webp"
        },
        {
          "id": 113,
          "title": "Generic Motorcycle",
          "price": 3999.99,
          "quantity": 3,
          "total": 11999.97,
          "discountPercentage": 12.1,
          "discountedTotal": 10547.97,
          "thumbnail": "https://cdn.dummyjson.com/product-images/motorcycle/generic-motorcycle/thumbnail.webp"
        },
        {
          "id": 122,
          "title": "iPhone 6",
          "price": 299.99,
          "quantity": 3,
          "total": 899.97,
          "discountPercentage": 6.69,
          "discountedTotal": 839.76,
          "thumbnail": "https://cdn.dummyjson.com/product-images/smartphones/iphone-6/thumbnail.webp"
        },
        {
          "id": 138,
          "title": "Baseball Ball",
          "price": 8.99,
          "quantity": 2,
          "total": 17.98,
          "discountPercentage": 1.71,
          "discountedTotal": 17.67,
          "thumbnail": "https://cdn.dummyjson.com/product-images/sports-accessories/baseball-ball/thumbnail.webp"
        }
      ],
      "total": 13037.88,
      "discountedTotal": 11510.81,
      "userId": 1,
      "totalProducts": 4,
      "totalQuantity": 12
    }
  ],
  "total": 1,
  "skip": 0,
  "limit": 1
}

- CartNotifier kết hợp API + Lưu tạm: để lưu các sản phẩm đã thêm vào giỏ sau này. thao tác sửa cart, số lượng các kiểu thì lưu luôn ở ram. bởi vì dummy không có api sửa trực tiếp.

- Hiển thị số lượng sản phẩm trong giỏ hàng đồng bộ.


