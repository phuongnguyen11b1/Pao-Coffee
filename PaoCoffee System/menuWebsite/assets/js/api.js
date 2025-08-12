const API_BASE_URL = "http://localhost:5011/api";

class ApiService {
  constructor() {
    // Bind all methods to the instance
    this.getProducts = this.getProducts.bind(this);
    this.createOrder = this.createOrder.bind(this);
    this.getPendingOrders = this.getPendingOrders.bind(this);
    this.updatePaymentStatus = this.updatePaymentStatus.bind(this);
    this.getOrderDetails = this.getOrderDetails.bind(this);
    this.getCompletedOrders = this.getCompletedOrders.bind(this);
  }

  // Lấy danh sách sản phẩm
  async getProducts() {
    try {
      const response = await fetch(`${API_BASE_URL}/Product`);
      if (!response.ok) throw new Error("Lỗi khi lấy danh sách sản phẩm");
      return await response.json();
    } catch (error) {
      console.error("Lỗi getProducts:", error);
      throw error;
    }
  }

  // Tạo đơn hàng mới
  async createOrder(orderData) {
    try {
      const response = await fetch(`${API_BASE_URL}/Order`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify(orderData),
      });
      if (!response.ok) throw new Error("Lỗi khi tạo đơn hàng");
      return await response.json();
    } catch (error) {
      console.error("Lỗi createOrder:", error);
      throw error;
    }
  }

  // Lấy danh sách đơn hàng chờ thanh toán
  async getPendingOrders() {
    try {
      const response = await fetch(`${API_BASE_URL}/Order/pending`);
      if (!response.ok) throw new Error("Lỗi khi lấy danh sách đơn hàng chờ");
      return await response.json();
    } catch (error) {
      console.error("Lỗi getPendingOrders:", error);
      throw error;
    }
  }

  // Cập nhật trạng thái thanh toán
  async updatePaymentStatus(orderId, paymentData) {
    try {
      console.log("Updating payment status for order:", orderId);
      console.log("Payment data:", paymentData);

      const response = await fetch(`${API_BASE_URL}/Payment`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify(paymentData),
      });

      if (!response.ok) {
        const errorData = await response.json().catch(() => null);
        console.error("API Error Response:", errorData);
        throw new Error(
          errorData?.message || "Lỗi khi cập nhật trạng thái thanh toán"
        );
      }

      return await response.json();
    } catch (error) {
      console.error("Lỗi updatePaymentStatus:", error);
      throw error;
    }
  }

  // Cập nhật trạng thái thanh toán sang completed (PUT)
  async updatePaymentStatusToCompleted(orderId) {
    try {
      const response = await fetch(
        `${API_BASE_URL}/Payment/update-status/${orderId}`,
        {
          method: "PUT",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify("completed"),
        }
      );
      if (!response.ok)
        throw new Error("Lỗi khi cập nhật trạng thái thanh toán");
      return await response.json();
    } catch (error) {
      console.error("Lỗi updatePaymentStatusToCompleted:", error);
      throw error;
    }
  }

  // Lấy chi tiết đơn hàng
  async getOrderDetails(orderId) {
    try {
      const response = await fetch(`${API_BASE_URL}/Order/${orderId}`);
      if (!response.ok) throw new Error("Lỗi khi lấy chi tiết đơn hàng");
      return await response.json();
    } catch (error) {
      console.error("Lỗi getOrderDetails:", error);
      throw error;
    }
  }

  // Lấy danh sách đơn hàng đã hoàn thành
  async getCompletedOrders() {
    try {
      const response = await fetch(`${API_BASE_URL}/Order/completed`);
      if (!response.ok)
        throw new Error("Lỗi khi lấy danh sách đơn hàng đã hoàn thành");
      return await response.json();
    } catch (error) {
      console.error("Lỗi getCompletedOrders:", error);
      throw error;
    }
  }
}

// Tạo một instance duy nhất của ApiService
const apiService = new ApiService();

// Xuất các phương thức cần thiết ra global scope
window.ApiService = apiService;

// Hàm load sản phẩm ban đầu
function loadProducts() {
  if (
    !window.ApiService ||
    typeof window.ApiService.getProducts !== "function"
  ) {
    console.error("API Service or getProducts method not available");
    return;
  }

  window.ApiService.getProducts()
    .then((products) => {
      if (!products || !Array.isArray(products)) {
        console.log("No products found or invalid products data");
        return;
      }

      console.log("Products loaded:", products);
      let html = "";
      products.forEach((product) => {
        html += `
                <tr>
                    <td>${product.ProductID || ""}</td>
                    <td>${product.Name || ""}</td>
                    <td>${product.Price || ""}</td>
                </tr>`;
      });

      const tableBody = document.getElementById("productTableBody");
      if (tableBody) {
        tableBody.innerHTML = html;
      } else {
        console.warn("productTableBody element not found");
      }
    })
    .catch((error) => {
      console.error("Lỗi khi tải sản phẩm:", error);
    });
}

// Tự động load sản phẩm khi trang được tải
document.addEventListener("DOMContentLoaded", () => {
  loadProducts();
});

// Khởi tạo API service ngay khi file được tải
console.log("Initializing API Service...");
if (typeof window !== "undefined") {
  window.ApiService = apiService;
  console.log("API Service initialized and attached to window.ApiService");

  // Log available methods on the instance
  const methodNames = Object.getOwnPropertyNames(
    Object.getPrototypeOf(apiService)
  ).filter(
    (prop) => typeof apiService[prop] === "function" && prop !== "constructor"
  );
  console.log("Available API methods on instance:", methodNames);
} else {
  console.warn("Window object not available. API Service not initialized.");
}

// Log that the API module has been loaded
console.log("API module loaded successfully");
