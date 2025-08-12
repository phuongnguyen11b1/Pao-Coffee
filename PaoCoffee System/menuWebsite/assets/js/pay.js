// Utility functions
function normalizePrice(rawPrice) {
  let price = Number(rawPrice);
  if (price > 0 && price < 1000) price = price * 1000;
  return price;
}

function renderOrderSummary(orderDetails) {
  if (!orderDetails || orderDetails.length === 0) return "";

  return orderDetails
    .map((detail) => {
      const name =
        detail.productName || detail.ProductName || "(Không tìm thấy tên món)";
      const img =
        detail.productImageUrl ||
        detail.ProductImageUrl ||
        "./assets/imgs/menu/capheden.jpg";
      const priceNum = normalizePrice(detail.price ?? detail.Price ?? 0);
      const price =
        priceNum.toLocaleString("vi-VN", { minimumFractionDigits: 0 }) + "đ";
      const quantity = detail.quantity ?? detail.Quantity ?? 1;

      return `
        <li class="header__cart-item-sum">
          <img src="${img}" alt="${name}" class="header__cart-img">
          <div class="header__cart-item-info">
            <div class="header__cart-item-head">
              <h5 class="header__cart-item-name">${name}</h5>
            </div>
            <div class="header__cart-item-body">
              <div class="header__cart-item-price-wrap">
                <span class="header__cart-item-price">${price}</span>
                <span class="header__cart-item-multiply">x</span>
                <span class="header__cart-item-qnt">${quantity}</span>
              </div>
            </div>
          </div>
        </li>`;
    })
    .join("");
}

function calcOrderTotal(orderDetails) {
  if (!orderDetails || !Array.isArray(orderDetails)) return 0;

  return orderDetails.reduce((sum, d) => {
    const price = normalizePrice(d.price ?? d.Price ?? 0);
    const quantity = d.quantity ?? d.Quantity ?? 1;
    return sum + price * Number(quantity);
  }, 0);
}

function displayOrder(order) {
  if (!order) return;

  // Get order details
  const orderType = (order.OrderType || order.orderType || "").toLowerCase();
  const orderTypeText =
    orderType === "tại quán"
      ? `Đơn hàng Bàn ${order.TableID || order.tableID || ""}`
      : "Đơn hàng mang về";

  const orderDetails = order.OrderDetails || order.orderDetails || [];
  const total = calcOrderTotal(orderDetails);
  const orderId = order.OrderID || order.orderID;

  // Create order container with white background
  const orderContainer = document.createElement("div");
  orderContainer.className = "row sm-gutter order-item-row";
  orderContainer.style.backgroundColor = "#fff";
  orderContainer.style.borderRadius = "8px";
  orderContainer.style.padding = "15px";
  orderContainer.style.marginBottom = "20px";
  orderContainer.style.boxShadow = "0 1px 2px 0 rgba(0, 0, 0, 0.1)";

  // Set the order HTML
  orderContainer.innerHTML = `
    <div class="col l-12 m-12 c-12">
      <div class="paybill__header">
        <h4 class="paybill__status">Đang chờ thanh toán</h4>
        <h4 class="paybill__table">${orderTypeText}</h4>
      </div>
    </div>
    
    <div class="col l-6 m-6 c-12">
      <div class="tracking__summary-user-info"><label class="user-info__heading">Mã đơn hàng: </label><input class="user-tracking-code" type="text" value="${
        (order.OrderID ?? order.orderID) || ""
      }" size="20" /></div>
      <div class="tracking__summary">
        <h4 class="tracking__type">Tóm tắt đơn hàng</h4>
      </div>
      <ul class="header__cart-list-item">
        ${renderOrderSummary(orderDetails)}
      </ul>

      <div class="row tracking__total">
        <h4 class="order-total">Tổng thanh toán: ${total.toLocaleString(
          "vi-VN"
        )}đ</h4>
      </div>
    </div>

    <div class="col l-6 m-6 c-12">
      <div class="tracking__summary">
        <h4 class="tracking__type">Chọn hình thức thanh toán</h4>
      </div>
      
      <div class="paying__tab">
        <div class="paying__tab-btn">
          <button class="tab-btn btn" data-pay="payoffline">Thanh toán tiền mặt</button>
          <button class="tab-btn btn btn--primary" data-pay="payonline">Thanh toán chuyển khoản</button>
        </div>
        <div class="paying__tab-content">
          <div class="tab-content" id="payoffline" style="display: none;">
            <p class="paying__tab-text">Vui lòng chuẩn bị đủ tiền mặt và tiến hành thanh toán tại quầy Order</p>
            <p class="paying__tab-text">Pao Coffee cảm ơn quý khách!</p>
            <div class="paying__summary-btn">
              <button class="paying__btn btn btn--primary confirm-payment-method" data-method="cash">Xác nhận phương thức</button>
              <a href="#" class="paying__btn btn btn--primary staff-contact-btn">Liên hệ nhân viên</a>
            </div>
          </div>
          <div class="tab-content" id="payonline">
            <p class="paying__tab-text">Vui lòng chuyển khoản vào tài khoản sau:</p>
            <img src="assets/imgs/QRthanhtoan.png" alt="QR chuyển khoản Pao Coffee" class="qrchuyenkhoan" style="max-width:220px; width:100%; height:auto; display:block; margin:auto; box-shadow:0 2px 12px #0001; border-radius:12px;">
            <div class="paying__summary-btn" style="text-align:center;">
              <button class="paying__btn btn btn--primary confirm-payment-method" data-method="bank_transfer">Xác nhận phương thức</button>
              <a href="#" class="paying__btn btn btn--primary">Lưu mã QR</a>
            </div>
          </div>
        </div>
      </div>
    </div>`;

  // Sau khi render, kiểm tra trạng thái payment để hiển thị thông báo xác nhận
  const payments = order.Payments || order.payments || [];
  const confirmedPayment = payments.find((p) =>
    ["cash", "bank_transfer"].includes(
      (p.PaymentMethod || p.paymentMethod || "").toLowerCase()
    )
  );
  if (confirmedPayment) {
    // Hiển thị thông báo ở đúng tab phương thức đã chọn
    const method = (
      confirmedPayment.PaymentMethod ||
      confirmedPayment.paymentMethod ||
      ""
    ).toLowerCase();
    let tabContentSelector = "";
    if (method === "cash") tabContentSelector = "#payoffline";
    if (method === "bank_transfer") tabContentSelector = "#payonline";
    if (tabContentSelector) {
      const tabContent = orderContainer.querySelector(tabContentSelector);
      if (tabContent) {
        // Tạo thông báo
        if (!tabContent.querySelector(".payment-confirm-notice")) {
          const notice = document.createElement("div");
          notice.textContent = "Bạn đã xác nhận phương thức này!";
          notice.className = "payment-confirm-notice";
          notice.style.fontSize = "1.3rem";
          notice.style.fontWeight = "bold";
          notice.style.color = "#026838";
          notice.style.textAlign = "center";
          notice.style.width = "100%";
          notice.style.marginBottom = "10px";
          const btnSection = tabContent.querySelector(".paying__summary-btn");
          if (btnSection) {
            btnSection.parentNode.insertBefore(notice, btnSection);
          }
        }
      }
    }
    // Disable cả hai nút xác nhận phương thức trong đơn này (kể cả khi reload)
    orderContainer
      .querySelectorAll(".confirm-payment-method")
      .forEach((btn) => {
        btn.disabled = true;
        btn.classList.add("btn--disabled");
        btn.style.background = "#ccc";
        btn.style.cursor = "not-allowed";
      });
  }

  // Thêm sự kiện click cho nút xác nhận phương thức thanh toán
  const confirmButtons = orderContainer.querySelectorAll(
    ".confirm-payment-method"
  );
  confirmButtons.forEach((button) => {
    button.addEventListener("click", () => {
      const paymentMethod = button.getAttribute("data-method");
      confirmPaymentMethod(orderId, paymentMethod);
    });
  });

  // Chỉ append, không xóa nội dung container
  const paywaitContainer = document.getElementById("paywait");
  if (paywaitContainer) {
    paywaitContainer.appendChild(orderContainer);
  }
}

// Hàm lưu đơn hàng đã thanh toán
async function saveCompletedPayment(order) {
  try {
    if (!window.ApiService) {
      console.error("API Service is not available");
      throw new Error("Hệ thống đang bảo trì. Vui lòng thử lại sau.");
    }

    // Cập nhật trạng thái thanh toán lên server
    const paymentData = {
      paymentMethod: order.paymentMethod || "cash",
      paymentStatus: "completed",
      paidAt: new Date().toISOString(),
    };

    await window.ApiService.updatePaymentStatus(
      order.orderID || order.OrderID,
      paymentData
    );

    // Cập nhật local storage để hiển thị ngay lập tức
    const completedPayments = JSON.parse(
      localStorage.getItem("completedPayments") || "[]"
    );
    const existingIndex = completedPayments.findIndex(
      (item) =>
        (item.orderID || item.OrderID) === (order.orderID || order.OrderID)
    );

    if (existingIndex === -1) {
      order.paidAt = paymentData.paidAt;
      order.paymentStatus = "completed";
      completedPayments.push(order);
      localStorage.setItem(
        "completedPayments",
        JSON.stringify(completedPayments)
      );
    }

    return completedPayments;
  } catch (error) {
    console.error("Lỗi khi lưu thanh toán:", error);
    throw error;
  }
}

// Hàm hiển thị đơn hàng đã thanh toán
async function displayCompletedPayments() {
  const container = document.getElementById("paydone");
  if (!container) return;

  try {
    if (!window.ApiService) {
      throw new Error("API Service is not available");
    }

    // Hiển thị loading
    container.innerHTML = `
      <div class="col l-12 m-12 c-12" style="text-align: center; padding: 30px;">
        <div class="spinner-border text-primary" role="status">
          <span class="visually-hidden">Loading...</span>
        </div>
        <p>Đang tải đơn hàng đã thanh toán...</p>
      </div>`;

    // Lấy danh sách đơn hàng đã thanh toán từ API
    const completedPayments = await window.ApiService.getCompletedOrders();
    console.log("Đơn đã thanh toán:", completedPayments);

    if (!completedPayments || completedPayments.length === 0) {
      container.innerHTML = `
        <div class="no-orders" style="text-align: center; padding: 40px; background: #fff; border-radius: 8px; margin: 20px 0;">
          <i class="fas fa-receipt" style="font-size: 55px; color: #ccc; margin-bottom: 16px;"></i>
          <h4>Chưa có đơn hàng đã thanh toán</h4>
        </div>`;
      return;
    }

    // Sắp xếp đơn đã thanh toán theo thời gian mới nhất (CreatedAt giảm dần, fallback orderID giảm dần)
    completedPayments.sort((a, b) => {
      const timeA = new Date(a.CreatedAt || a.createdAt || 0).getTime();
      const timeB = new Date(b.CreatedAt || b.createdAt || 0).getTime();
      if (timeA && timeB && timeA !== timeB) return timeB - timeA;
      return (b.OrderID || b.orderID || 0) - (a.OrderID || a.orderID || 0);
    });

    // Hiển thị đơn hàng đã thanh toán
    container.innerHTML = completedPayments
      .map((order) => createCompletedOrderHtml(order))
      .join("");

    // Gán sự kiện cho nút Liên hệ nhân viên ở tab Đơn đã thanh toán
    setTimeout(() => {
      document
        .querySelectorAll("#paydone .staff-contact-btn")
        .forEach((btn) => {
          btn.onclick = async function (e) {
            e.preventDefault();
            const phone = await getActiveStaffPhone();
            window.location.href = "tel:" + phone;
          };
        });
    }, 0);
  } catch (error) {
    console.error("Lỗi khi tải đơn hàng đã thanh toán:", error);
    container.innerHTML = `
      <div class="col l-12 m-12 c-12" style="background: #fff; padding: 20px; border-radius: 8px; text-align: center; color: #dc3545;">
        <p>Đã xảy ra lỗi khi tải đơn hàng đã thanh toán: ${
          error.message || "Vui lòng thử lại sau"
        }</p>
        <button onclick="displayCompletedPayments()" class="btn btn--primary mt-3">Thử lại</button>
      </div>`;
  }
}

// Tạo HTML cho đơn hàng đã thanh toán
function createCompletedOrderHtml(order) {
  const orderDetails = order.OrderDetails || order.orderDetails || [];
  const total = calcOrderTotal(orderDetails);
  const orderType = (order.OrderType || order.orderType || "").toLowerCase();
  const tableId = order.TableID || order.tableID || "";
  const orderTypeText =
    orderType === "tại quán" ? `Đơn hàng Bàn ${tableId}` : "Đơn hàng mang về";

  // Lấy thông tin thanh toán
  const payment =
    order.Payments && order.Payments.length > 0 ? order.Payments[0] : {};
  let paymentMethodRaw = payment.PaymentMethod || payment.paymentMethod || "";
  let paymentMethod = "";
  if (
    paymentMethodRaw.toLowerCase() === "transfer" ||
    paymentMethodRaw.toLowerCase() === "bank_transfer"
  ) {
    paymentMethod = "Chuyển khoản";
  } else if (paymentMethodRaw.toLowerCase() === "cash") {
    paymentMethod = "Tiền mặt";
  } else if (paymentMethodRaw) {
    paymentMethod = paymentMethodRaw;
  } else {
    paymentMethod = "Tiền mặt";
  }

  // Định dạng thời gian
  const formatDate = (dateString) => {
    if (!dateString) return "";
    const date = new Date(dateString);
    return `${date.getDate()}/${
      date.getMonth() + 1
    }/${date.getFullYear()} ${date.getHours()}:${date
      .getMinutes()
      .toString()
      .padStart(2, "0")}`;
  };

  const orderTime = formatDate(order.CreatedAt || order.createdAt);
  const paidTime = formatDate(
    order.PaidAt || order.paidAt || order.CompletedAt || order.completedAt
  );
  const orderId = order.OrderID || order.orderID || "";

  return `
    <div class="row sm-gutter order-item-row" style="margin-bottom: 16px; background: #fff; border-radius: 8px; padding: 15px; box-shadow: 0 1px 2px 0 rgba(0,0,0,0.1);">
      <div class="col l-12 m-12 c-12">
        <div class="paybill__header" style="margin-bottom: 15px; display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #f0f0f0; padding-bottom: 10px;">
          <h4 class="paybill__status" style="color: #026838; margin: 0; font-size: 16px; display: flex; align-items: center; gap: 5px; font-weight: bold;">
            Đã thanh toán
          </h4>
          <h4 class="paybill__table" style="margin: 0; font-size: 14px; color: #555; font-weight: normal;">
            ${orderTypeText}
          </h4>
        </div>
      </div>
      
      <div class="col l-6 m-6 c-12">
        <div class="tracking__summary">
          <h4 class="tracking__type">Tóm tắt đơn hàng</h4>
        </div>
        <ul class="header__cart-list-item" style="max-height: 300px; overflow-y: auto; margin: 0; padding: 0; list-style: none;">
          ${renderOrderSummary(orderDetails)}
        </ul>
      </div>

      <div class="col l-6 m-6 c-12">
        <div class="tracking__summary">
          <h4 class="tracking__type">Tóm tắt thanh toán</h4>
        </div>
        <div class="paydone__tab">
          <p class="paydone__total"><b>Tổng thanh toán:</b> ${total.toLocaleString(
            "vi-VN"
          )}đ</p>
          <p class="paydone__tab-text"><b>Mã đơn hàng:</b> ${String(
            orderId
          )}</p>
          <p class="paydone__tab-text"><b>Thời gian đặt hàng:</b> ${
            orderTime || ""
          }</p>
          <p class="paydone__tab-text"><b>Thời gian thanh toán:</b> ${
            paidTime || ""
          }</p>
          <p class="paydone__tab-text"><b>Hình thức thanh toán:</b> ${paymentMethod}</p>
          <div class="paydone__summary-btn" style="margin-top: 20px;">
            <a href="#" class="paying__btn btn btn--primary staff-contact-btn">Liên hệ nhân viên</a>
          </div>
        </div>
      </div>
    </div>
  `;
}

// Hàm kiểm tra và cập nhật trạng thái thanh toán
function checkAndUpdatePaymentStatus() {
  const pendingPayments = JSON.parse(
    localStorage.getItem("pendingPayments") || "[]"
  );
  const updatedPayments = [];
  const paidOrders = [];

  pendingPayments.forEach((order) => {
    // Giả sử đơn hàng đã thanh toán nếu có trường paidAt
    if (order.paidAt) {
      paidOrders.push(order);
    } else {
      updatedPayments.push(order);
    }
  });

  localStorage.setItem("pendingPayments", JSON.stringify(updatedPayments));

  // Lưu các đơn đã thanh toán
  paidOrders.forEach((order) => {
    saveCompletedPayment(order);
  });

  // Cập nhật giao diện
  if (paidOrders.length > 0) {
    loadPendingPayment(); // Tải lại danh sách chờ thanh toán
    displayCompletedPayments(); // Hiển thị đơn đã thanh toán
  }

  return paidOrders.length > 0;
}

// Hàm tải đơn hàng chờ thanh toán
async function loadPendingPayment() {
  const container = document.getElementById("paywait");
  if (!container) return;

  try {
    if (!window.ApiService) {
      throw new Error("API Service is not available");
    }

    // Hiển thị loading
    container.innerHTML = `
      <div class="col l-12 m-12 c-12" style="text-align: center; padding: 30px;">
        <div class="spinner-border text-primary" role="status">
          <span class="visually-hidden">Loading...</span>
        </div>
        <p>Đang tải đơn hàng...</p>
      </div>`;

    // Lấy danh sách đơn hàng chờ thanh toán từ localStorage
    const pendingPayments = JSON.parse(
      localStorage.getItem("pendingPayments") || "[]"
    );

    if (pendingPayments && pendingPayments.length > 0) {
      // Lấy danh sách orderID từ pendingPayments
      const orderIds = pendingPayments.map(
        (order) => order.OrderID || order.orderID
      );

      // Lấy thông tin chi tiết các đơn hàng từ API
      const allPendingOrders = await window.ApiService.getPendingOrders();

      // Lọc chỉ lấy các đơn hàng có trong pendingPayments
      let ordersToDisplay = allPendingOrders.filter((order) =>
        orderIds.includes(order.OrderID || order.orderID)
      );

      // Lọc bỏ các đơn đã hoàn thành (status = completed, hoàn thành, complete, done)
      ordersToDisplay = ordersToDisplay.filter((order) => {
        const status = (order.Status || order.status || "")
          .toLowerCase()
          .trim();
        return ![
          "completed",
          "hoàn thành",
          "complete",
          "done",
          "cancelled",
          "đã hủy",
          "canceled",
          "hủy",
        ].includes(status);
      });

      // Sắp xếp theo thời gian mới nhất (CreatedAt giảm dần, fallback orderID giảm dần)
      ordersToDisplay.sort((a, b) => {
        const timeA = new Date(a.CreatedAt || a.createdAt || 0).getTime();
        const timeB = new Date(b.CreatedAt || b.createdAt || 0).getTime();
        if (timeA && timeB && timeA !== timeB) return timeB - timeA;
        return (b.OrderID || b.orderID || 0) - (a.OrderID || a.orderID || 0);
      });

      console.log("DEBUG - Orders to display:", ordersToDisplay);

      if (ordersToDisplay.length > 0) {
        container.innerHTML = "";
        // Hiển thị các đơn hàng đã chọn
        ordersToDisplay.forEach((order, idx) => {
          console.log("DEBUG - Render order index", idx, order);
          displayOrder(order);
        });
      } else {
        showNoPendingOrders(container);
      }
    } else {
      showNoPendingOrders(container);
    }
  } catch (error) {
    console.error("Lỗi khi tải đơn hàng chờ:", error);
    container.innerHTML = `
      <div class="col l-12 m-12 c-12" style="background: #fff; padding: 20px; border-radius: 8px; text-align: center; color: #dc3545;">
        <p>Đã xảy ra lỗi khi tải đơn hàng: ${
          error.message || "Vui lòng thử lại sau"
        }</p>
        <button onclick="loadPendingPayment()" class="btn btn--primary mt-3">Thử lại</button>
      </div>`;
  }
}

// Hàm hiển thị thông báo không có đơn hàng chờ thanh toán
function showNoPendingOrders(container) {
  container.innerHTML = `
    <div class="col l-12 m-12 c-12" style="background: #fff; padding: 20px; border-radius: 8px; text-align: center;">
      <div class="tracking__summary">
        <h4 class="tracking__type">Không có đơn hàng nào đang chờ thanh toán</h4>
      </div>
      <div class="tracking__summary-btn" style="margin-top: 20px;">
        <a href="tracking.html" class="btn btn--primary">Quay lại theo dõi đơn hàng</a>
      </div>
    </div>`;
}

// Hàm xử lý xác nhận phương thức thanh toán
async function confirmPaymentMethod(orderId, paymentMethod) {
  try {
    if (!window.ApiService) {
      throw new Error("API Service is not available");
    }

    // Gửi request xác nhận phương thức
    // 1. Kiểm tra đã có payment PayPending chưa
    const res = await fetch(
      `http://localhost:5011/api/Payment/by-order?orderId=${orderId}&status=PayPending`
    );
    let payment = null;
    if (res.ok) {
      payment = await res.json();
    }

    const paymentData = {
      orderID: parseInt(orderId),
      paymentMethod: paymentMethod,
      paymentStatus: "PayPending",
      paidAt: null,
      amount: payment ? payment.amount : 0,
      paymentID: payment ? payment.paymentID : 0,
      qrCode: null,
      bankAccount: null,
      bankName: null,
    };

    if (payment) {
      // Nếu đã có, gọi PUT để update phương thức
      await fetch(
        `http://localhost:5011/api/Payment/update-method/${orderId}`,
        {
          method: "PUT",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify(paymentData),
        }
      );
    } else {
      // Nếu chưa có, gọi POST để tạo mới
      await fetch("http://localhost:5011/api/Payment", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(paymentData),
      });
    }

    // Sau khi xác nhận, disable cả hai nút xác nhận phương thức trong đơn này và hiển thị thông báo ngay
    const allOrderRows = document.querySelectorAll(".order-item-row");
    let foundOrder = null;
    allOrderRows.forEach((row) => {
      if (row.innerHTML.includes(`value=\"${orderId}\"`)) foundOrder = row;
    });
    if (foundOrder) {
      // Disable cả hai nút xác nhận phương thức trong đơn này
      foundOrder.querySelectorAll(".confirm-payment-method").forEach((btn) => {
        btn.disabled = true;
        btn.classList.add("btn--disabled");
        btn.style.background = "#ccc";
        btn.style.cursor = "not-allowed";
      });
      // Hiển thị thông báo ngay trên nút vừa xác nhận
      const tabSelector =
        paymentMethod === "cash" ? "#payoffline" : "#payonline";
      const tabContent = foundOrder.querySelector(tabSelector);
      if (tabContent) {
        // Kiểm tra nếu chưa có thông báo thì mới thêm
        if (!tabContent.querySelector(".payment-confirm-notice")) {
          const notice = document.createElement("div");
          notice.textContent = "Bạn đã xác nhận phương thức này!";
          notice.className = "payment-confirm-notice";
          notice.style.fontSize = "1.3rem";
          notice.style.fontWeight = "bold";
          notice.style.color = "#026838";
          notice.style.textAlign = "center";
          notice.style.width = "100%";
          notice.style.marginBottom = "10px";
          const btnSection = tabContent.querySelector(".paying__summary-btn");
          if (btnSection) {
            btnSection.parentNode.insertBefore(notice, btnSection);
          }
        }
      }
    }
    alert(
      `Đã xác nhận phương thức thanh toán: ${
        paymentMethod === "cash" ? "Tiền mặt" : "Chuyển khoản"
      }`
    );
    // KHÔNG gọi lại loadPendingPayment() để giữ nguyên tab hiện tại
  } catch (error) {
    console.error("Lỗi khi xác nhận phương thức thanh toán:", error);
    alert(
      `Lỗi: ${
        error.message || "Đã xảy ra lỗi khi xác nhận phương thức thanh toán"
      }`
    );
  }
}

// Hàm kiểm tra và khởi tạo API service
function ensureApiService() {
  console.log("ensureApiService: Checking for API service...");
  return new Promise((resolve, reject) => {
    let attempts = 0;
    const maxAttempts = 10;

    const checkApiService = () => {
      attempts++;
      console.log(`ensureApiService: Attempt ${attempts}/${maxAttempts}`, {
        ApiService: window.ApiService,
      });

      if (window.ApiService) {
        console.log("ensureApiService: API Service found!", window.ApiService);
        resolve();
      } else if (attempts >= maxAttempts) {
        const error = new Error(
          "API Service not available after multiple attempts"
        );
        console.error(
          "ensureApiService: Max attempts reached. API Service not found.",
          error
        );
        reject(error);
      } else {
        setTimeout(checkApiService, 300); // Check every 300ms
      }
    };

    checkApiService();
  });
}

// Xuất các hàm cần thiết ra global scope
window.saveCompletedPayment = saveCompletedPayment;
window.loadPendingPayment = loadPendingPayment;
window.displayCompletedPayments = displayCompletedPayments;
window.confirmPayment = confirmPayment;

// Hàm xử lý chuyển tab thanh toán
function setupTabSwitching() {
  const tabLinks = document.querySelectorAll(".pay-tab-link");
  const payCategories = document.querySelectorAll(".pay-category");
  const mobileTabLinks = document.querySelectorAll(
    ".mobile-category__tracklink"
  );

  // Hàm chuyển tab
  function switchTab(targetId) {
    // Cập nhật active tab
    tabLinks.forEach((tab) => {
      if (tab.getAttribute("data-target") === targetId) {
        tab.classList.add("active");
        tab.closest(".pay-tab-item").classList.add("active");
      } else {
        tab.classList.remove("active");
        tab.closest(".pay-tab-item").classList.remove("active");
      }
    });

    // Cập nhật active tab mobile
    mobileTabLinks.forEach((tab) => {
      if (tab.getAttribute("href") === `#${targetId}`) {
        tab.classList.add("category-item-mobile-active");
      } else {
        tab.classList.remove("category-item-mobile-active");
      }
    });

    // Ẩn tất cả các tab content
    payCategories.forEach((category) => {
      category.style.display = "none";
    });

    // Hiển thị tab được chọn
    const targetTab = document.getElementById(targetId);
    if (targetTab) {
      targetTab.style.display = "block";

      // Tải dữ liệu tương ứng với tab
      if (targetId === "paydone") {
        displayCompletedPayments();
      } else if (targetId === "paywait") {
        loadPendingPayment();
      }
    }
  }

  // Thêm sự kiện click cho các tab desktop
  tabLinks.forEach((link) => {
    link.addEventListener("click", function (e) {
      e.preventDefault();
      const targetId = this.getAttribute("data-target");
      switchTab(targetId);
    });
  });

  // Thêm sự kiện click cho các tab mobile
  mobileTabLinks.forEach((link) => {
    link.addEventListener("click", function (e) {
      e.preventDefault();
      const targetId = this.getAttribute("href").substring(1);
      switchTab(targetId);
    });
  });

  // Xử lý hash URL khi load trang
  function handleHashChange() {
    const hash = window.location.hash.substring(1);
    if (hash === "paydone" || hash === "paywait") {
      switchTab(hash);
    } else {
      // Mặc định hiển thị tab chờ thanh toán
      switchTab("paywait");
    }
  }

  // Lắng nghe sự kiện hashchange
  window.addEventListener("hashchange", handleHashChange);

  // Khởi tạo tab ban đầu
  handleHashChange();
}

// Hàm xử lý chuyển tab phương thức thanh toán (tiền mặt/chuyển khoản)
function setupPaymentMethodTabSwitching() {
  document.body.addEventListener("click", function (e) {
    const tabBtn = e.target.closest(".tab-btn");
    if (tabBtn) {
      const payType = tabBtn.getAttribute("data-pay");
      const tabBtns = tabBtn.parentElement.querySelectorAll(".tab-btn");
      tabBtns.forEach((btn) => btn.classList.remove("btn--primary"));
      tabBtn.classList.add("btn--primary");
      // Ẩn/hiện nội dung
      const tabContent = tabBtn
        .closest(".paying__tab")
        .querySelectorAll(".tab-content");
      tabContent.forEach((tc) => (tc.style.display = "none"));
      const showTab = tabBtn
        .closest(".paying__tab")
        .querySelector(`#${payType}`);
      if (showTab) showTab.style.display = "block";
    }
  });
}

// Hàm xử lý xác nhận thanh toán hoàn tất
async function confirmPayment() {
  try {
    if (!window.ApiService) {
      throw new Error("API Service is not available");
    }

    // Hiển thị loading
    const confirmBtn = document.querySelector(".btn-confirm-payment");
    if (confirmBtn) {
      confirmBtn.disabled = true;
      confirmBtn.innerHTML =
        '<span class="spinner-border spinner-border-sm" role="status" aria-hidden="true"></span> Đang xử lý...';
    }

    // Lấy đơn hàng chờ thanh toán
    const pendingOrders = await window.ApiService.getPendingOrders();
    if (!pendingOrders || pendingOrders.length === 0) {
      throw new Error("Không tìm thấy đơn hàng chờ thanh toán");
    }

    const latestOrder = pendingOrders[pendingOrders.length - 1];
    console.log("Latest order:", latestOrder);

    // Kiểm tra xem đã chọn phương thức thanh toán chưa
    const payment =
      latestOrder.Payments && latestOrder.Payments.length > 0
        ? latestOrder.Payments[0]
        : null;
    if (!payment || !payment.PaymentMethod) {
      throw new Error(
        "Vui lòng chọn phương thức thanh toán trước khi xác nhận"
      );
    }

    // Tính tổng tiền
    const total = calcOrderTotal(
      latestOrder.OrderDetails || latestOrder.orderDetails || []
    );

    // Cập nhật trạng thái thanh toán (POST - tạo hoặc update payment)
    const paymentData = {
      orderID: parseInt(latestOrder.orderID || latestOrder.OrderID),
      paymentMethod: payment.PaymentMethod,
      paymentStatus: "completed", // vẫn gửi completed để backend nhận biết
      paidAt: new Date().toISOString(),
      amount: total,
      paymentID: payment.PaymentID || 0,
    };

    console.log("Sending payment data:", paymentData);

    await window.ApiService.updatePaymentStatus(
      latestOrder.orderID || latestOrder.OrderID,
      paymentData
    );
    // Gọi tiếp PUT để cập nhật trạng thái completed thực sự
    await window.ApiService.updatePaymentStatusToCompleted(
      latestOrder.orderID || latestOrder.OrderID
    );

    // Cập nhật giao diện
    await loadPendingPayment();
    await displayCompletedPayments();

    // Hiển thị thông báo thành công
    alert("Thanh toán thành công! Đơn hàng của bạn đã được thanh toán.");

    // Chuyển sang tab đã thanh toán
    document.querySelector('[data-target="paydone"]')?.click();
  } catch (error) {
    console.error("Lỗi khi xác nhận thanh toán:", error);
    alert(
      `Lỗi: ${
        error.message ||
        "Đã xảy ra lỗi khi xử lý thanh toán. Vui lòng thử lại sau."
      }`
    );
  } finally {
    const confirmBtn = document.querySelector(".btn-confirm-payment");
    if (confirmBtn) {
      confirmBtn.disabled = false;
      confirmBtn.textContent = "Xác nhận thanh toán";
    }
  }
}

// Gọi hàm này khi DOMContentLoaded
document.addEventListener("DOMContentLoaded", async function () {
  try {
    // Đảm bảo API service đã sẵn sàng
    await ensureApiService();

    // Thiết lập lại logic chuyển tab
    setupTabSwitching();

    // Khởi tạo trang
    const hash = window.location.hash.substring(1);
    if (hash === "paydone") {
      await displayCompletedPayments();
    } else {
      await loadPendingPayment();
    }

    setupPaymentMethodTabSwitching();
    setTimeout(() => {
      document.querySelectorAll(".staff-contact-btn").forEach((btn) => {
        btn.onclick = async function (e) {
          e.preventDefault();
          const phone = await getActiveStaffPhone();
          window.location.href = "tel:" + phone;
        };
      });
    }, 0);
  } catch (error) {
    console.error("Lỗi khi khởi tạo trang thanh toán:", error);
    // Hiển thị thông báo lỗi cho người dùng
    const container = document.querySelector(".app__content");
    if (container) {
      container.innerHTML = `
        <div class="col l-12 m-12 c-12" style="background: #fff; padding: 20px; border-radius: 8px; text-align: center; color: #dc3545;">
          <h3>Đã xảy ra lỗi khi tải trang thanh toán</h3>
          <p>${error.message || "Vui lòng tải lại trang hoặc thử lại sau"}</p>
          <button onclick="window.location.reload()" class="btn btn--primary mt-3">Tải lại trang</button>
        </div>`;
    }
  }
});

// Hàm lấy số điện thoại nhân viên đang Online
async function getActiveStaffPhone() {
  try {
    const res = await fetch("http://localhost:5011/api/User");
    if (!res.ok) throw new Error("Không lấy được danh sách nhân viên");
    const users = await res.json();
    // Ưu tiên quản lý online
    let staff = users.find((u) => u.isActive && u.role === "Quản lý");
    if (!staff) staff = users.find((u) => u.isActive);
    return staff ? staff.phone : "0982114572"; // fallback số mặc định
  } catch (e) {
    return "0982114572";
  }
}

const apiBaseUrl = `http://${window.location.hostname}:5011/api`;
