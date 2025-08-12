document.addEventListener("DOMContentLoaded", function () {
  // Xử lý đặt hàng từ modal
  const orderBtn = document.getElementById("order-confirm");
  if (orderBtn) {
    orderBtn.addEventListener("click", async function (e) {
      e.preventDefault();
      // Lấy thông tin khách hàng
      const customerName =
        document.getElementById("order__user-name")?.value || "";
      const customerPhone =
        document.getElementById("order__phone-number")?.value || "";
      const notes = document.getElementById("order__user-note")?.value || "";
      // Lấy TableID nếu có (tuỳ app bạn)
      const tableID = 1; // Hoặc lấy từ UI nếu có
      // Lấy giỏ hàng từ localStorage
      const cartItems = JSON.parse(localStorage.getItem("cartItems") || "[]");
      // Chuyển cartItems thành OrderDetails đúng định dạng
      const orderDetails = cartItems
        .map((item) => {
          let rawId = item.productID ?? item.ProductID ?? item.id;
          let productID = Number.isInteger(rawId) ? rawId : parseInt(rawId, 10);
          if (isNaN(productID)) {
            console.warn(
              "Sản phẩm trong giỏ hàng không có productID hợp lệ:",
              item
            );
            return null;
          }
          // Lấy đủ thông tin món từ cart
          return {
            productID,
            quantity: item.quantity || item.qnt || 1,
            price: item.price || item.unitPrice || item.productPrice || 0,
            productName: item.name || item.productName || "",
            productPrice: item.productPrice || item.price || 0,
            productImageUrl: item.img || item.productImageUrl || "",
            notes: item.notes || "",
          };
        })
        .filter(Boolean);
      // Tạo object OrderCreateDto
      const orderData = {
        tableID,
        customerName,
        customerPhone,
        notes,
        status: "Pending",
        orderType:
          document.querySelector('input[name="orderType"]:checked')?.id ===
          "takeaway"
            ? "Mang về"
            : "Tại quán",
        createdAt: new Date().toISOString(),
        orderDetails,
        payments: [],
      };
      // Gửi lên API
      try {
        // Gửi đơn hàng lên backend
        // Đảm bảo productID là số nguyên
        if (orderData.orderDetails && Array.isArray(orderData.orderDetails)) {
          orderData.orderDetails = orderData.orderDetails.map((item) => ({
            ...item,
            productID: parseInt(item.productID, 10),
          }));
        }
        // Đảm bảo productID là số nguyên và orderDetails là mảng đúng chuẩn
        if (orderData.orderDetails && Array.isArray(orderData.orderDetails)) {
          orderData.orderDetails = orderData.orderDetails.map((item) => ({
            ...item,
            productID: parseInt(item.productID, 10),
          }));
        }
        // Gửi đúng định dạng backend yêu cầu: gửi trực tiếp orderData
        console.log("Order gửi đi:", orderData);
        const res = await fetch("http://localhost:5011/api/Order", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify(orderData),
        });
        if (!res.ok) throw new Error("Lỗi gửi đơn hàng");
        const result = await res.json();
        alert("Đặt hàng thành công! Mã đơn: " + result.orderID);
        // Xoá giỏ hàng sau khi đặt
        localStorage.removeItem("cartItems");
        // Reload lại trang hoặc update UI tuỳ bạn
        window.location.reload();
      } catch (err) {
        alert("Đặt hàng thất bại: " + err.message);
      }
    });
  }
  // --- ĐIỀU HƯỚNG & ACTIVE DANH MỤC (PC & MOBILE) ---
  const headerHeight =
    parseInt(
      getComputedStyle(document.documentElement).getPropertyValue(
        "--header-height"
      )
    ) + 50;
  const mobileCategoryHeight =
    parseInt(
      getComputedStyle(document.documentElement).getPropertyValue(
        "--mobile-category-height"
      )
    ) || 0;

  // PC menu
  document
    .getElementById("category-list-pc")
    ?.addEventListener("click", function (e) {
      const link = e.target.closest("a");
      if (link && link.getAttribute("href").startsWith("#")) {
        e.preventDefault();
        const id = link.getAttribute("href").substring(1);
        window.setActiveCategoryPC("#" + id);
        window.smoothScrollToId(id, headerHeight);
      }
    });

  // Mobile menu
  document
    .getElementById("category-list-mobile")
    ?.addEventListener("click", function (e) {
      const link = e.target.closest("a");
      if (link && link.getAttribute("href").startsWith("#")) {
        e.preventDefault();
        const id = link.getAttribute("href").substring(1);
        window.setActiveCategoryMobile("#" + id);
        window.smoothScrollToId(id, headerHeight + mobileCategoryHeight + 19);
      }
    });

  // Active khi scroll (PC & mobile)
  window.addEventListener("scroll", function () {
    const sections = Array.from(document.querySelectorAll(".product-category"));
    let current = sections.length ? "#" + sections[0].id : "";
    for (let sec of sections) {
      if (sec.getBoundingClientRect().top - headerHeight <= 0) {
        current = "#" + sec.id;
      }
    }
    window.setActiveCategoryPC(current);

    // Mobile active + auto scroll menu
    let currentMobile = sections.length ? "#" + sections[0].id : "";
    for (let sec of sections) {
      if (
        sec.getBoundingClientRect().top -
          (headerHeight + mobileCategoryHeight + 19) <=
        0
      ) {
        currentMobile = "#" + sec.id;
      }
    }
    window.setActiveCategoryMobile(currentMobile);
    // Auto scroll menu mobile (nếu cần)
    const activeMobile = document.querySelector(
      ".mobile-category__link.category-item-mobile-active"
    );
    if (activeMobile) {
      activeMobile.scrollIntoView({
        behavior: "smooth",
        inline: "center",
        block: "nearest",
      });
    }
  });

  // Xử lý số lượng sản phẩm ngoài màn hình chính - Thêm và xóa
  document.addEventListener("click", function (event) {
    if (
      event.target.closest(
        ".home-product-item__add, .home-product-item__add-icon"
      )
    ) {
      event.preventDefault();
      const addBtn = event.target.closest(".home-product-item__add");
      const addIcon = event.target.closest(".home-product-item__add-icon");
      const productItem = event.target.closest(".home-product-item");
      const addedSection = productItem.querySelector(
        ".home-product-item__added"
      );
      const quantityElement = productItem.querySelector(
        ".home-product-item__qnt-current"
      );
      let quantity = parseInt(quantityElement.textContent);

      // Nếu là nút + ngoài cùng (chưa thêm sp)
      if (
        addBtn &&
        (addedSection.style.display === "none" ||
          addedSection.style.display === "")
      ) {
        addedSection.style.display = "flex";
        addBtn.style.display = "none";
        quantity = 0;
      }
      quantity++;
      quantityElement.textContent = quantity;

      // Thêm/cập nhật vào giỏ hàng
      const productName = productItem.querySelector(
        ".home-product-item__name"
      ).innerText;
      const productImg = productItem.querySelector(
        ".home-product-item__img"
      ).src;
      const productPrice = productItem.querySelector(
        ".home-product-item__price-current"
      ).innerText;
      const productID =
        productItem.getAttribute("data-id") ||
        productItem.dataset.id ||
        productName;
      // Lưu vào localStorage
      addOrUpdateCartItem({
        productID: productID,
        name: productName,
        img: productImg,
        price: parseFloat(productPrice.replace(/[^\d.]/g, "")),
        quantity: quantity,
      });
      let cartItem = document.querySelector(
        `.header__cart-item[data-name="${productName}"]`
      );
      if (cartItem) {
        cartItem.querySelector(".header__cart-item-qnt").innerText = quantity;
      } else {
        const cartList = document.querySelector(".header__cart-list-item");
        cartItem = document.createElement("li");
        cartItem.classList.add("header__cart-item");
        cartItem.setAttribute("data-name", productName);
        cartItem.innerHTML = `
          <img src="${productImg}" alt="" class="header__cart-img">
          <div class="header__cart-item-info">
            <div class="header__cart-item-head">
              <h5 class="header__cart-item-name">${productName}</h5>
            </div>
            <div class="header__cart-item-body">
              <div class="header__cart-item-price-wrap">
                <span class="header__cart-item-price">${productPrice}</span>
                <span class="header__cart-item-multiply">x</span>
                <span class="header__cart-item-qnt">${quantity}</span>
              </div>
              <span class="header__cart-item-remove">Xóa</span>
            </div>
          </div>`;
        cartList.appendChild(cartItem);
        cartItem
          .querySelector(".header__cart-item-remove")
          .addEventListener("click", function () {
            cartItem.remove();
            // Đồng bộ localStorage khi xóa
            removeCartItem(productID);
            updateCartTotal();
            updateCartCount();
            checkCartEmpty();
          });
      }
      updateCartTotal();
      updateCartCount();
      checkCartEmpty();
      return;
    }

    // Giảm số lượng sản phẩm
    if (
      event.target.closest(
        ".home-product-item__minus, .home-product-item__minus-icon"
      )
    ) {
      event.preventDefault();
      const productItem = event.target.closest(".home-product-item");
      const addedSection = productItem.querySelector(
        ".home-product-item__added"
      );
      const addButton = productItem.querySelector(".home-product-item__add");
      const quantityElement = productItem.querySelector(
        ".home-product-item__qnt-current"
      );
      let quantity = parseInt(quantityElement.textContent);

      if (quantity > 1) {
        quantity--;
        quantityElement.textContent = quantity;
      } else {
        quantity = 0;
        quantityElement.textContent = quantity;
        addedSection.style.display = "none";
        addButton.style.display = "flex";
      }
      updateCartQuantity(productItem, quantity);
      return;
    }
  });

  //Cập nhật số lượng giỏ hàng tương ứng
  function updateCartQuantity(productItem, quantity) {
    const productName = productItem.querySelector(
      ".home-product-item__name"
    ).innerText;
    const cartItem = document.querySelector(
      `.header__cart-item[data-name="${productName}"]`
    );

    if (cartItem) {
      const cartQuantityElement = cartItem.querySelector(
        ".header__cart-item-qnt"
      );
      if (quantity > 0) {
        cartQuantityElement.textContent = quantity;
      } else {
        cartItem.remove();
        checkCartEmpty();
      }
    }

    updateCartTotal();
    updateCartCount();
    checkCartEmpty();
  }

  //Thêm sản phẩm vào giỏ hàng
  function addProductToCart(productItem, quantity) {
    const cartList = document.querySelector(".header__cart-list-item");
    const productImg = productItem.querySelector(".home-product-item__img").src;
    const productName = productItem.querySelector(
      ".home-product-item__name"
    ).innerText;
    const productPrice = productItem.querySelector(
      ".home-product-item__price-current"
    ).innerText;

    const cartItem = document.createElement("li");
    cartItem.classList.add("header__cart-item");
    cartItem.setAttribute("data-name", productName);
    cartItem.innerHTML = `
            <img src="${productImg}" alt="" class="header__cart-img">
            <div class="header__cart-item-info">
                <div class="header__cart-item-head">
                    <h5 class="header__cart-item-name">${productName}</h5>
                </div>
                <div class="header__cart-item-body">
                    <div class="header__cart-item-price-wrap">
                        <span class="header__cart-item-price">${productPrice}</span>
                        <span class="header__cart-item-multiply">x</span>
                        <span class="header__cart-item-qnt">${quantity}</span>
                    </div>
                    <span class="header__cart-item-remove">Xóa</span>
                </div>
            </div>`;

    cartList.appendChild(cartItem);

    cartItem
      .querySelector(".header__cart-item-remove")
      .addEventListener("click", function () {
        cartItem.remove();
        updateCartTotal();
        updateCartCount();
        checkCartEmpty();
      });
  }

  function updateCartTotal() {
    let total = 0;
    const cartItems = document.querySelectorAll(".header__cart-item");
    cartItems.forEach((item) => {
      const price = parseFloat(
        item
          .querySelector(".header__cart-item-price")
          .innerText.replace(/[^\d]/g, "")
      );
      const quantity = parseInt(
        item.querySelector(".header__cart-item-qnt").innerText
      );
      total += price * quantity;
    });
    document.querySelector(
      ".header__cart-total"
    ).innerText = `Tổng thanh toán: ${total.toLocaleString()}đ`;
  }

  function updateCartCount() {
    let count = 0;
    const cartItems = document.querySelectorAll(".header__cart-item");
    cartItems.forEach((item) => {
      count += parseInt(item.querySelector(".header__cart-item-qnt").innerText);
    });
    document.querySelector(".header__cart-count").innerText = count;
  }

  function checkCartEmpty() {
    const cartList = document.querySelector(".header__cart-list-item");
    const noCartImg = document.querySelector(".no-cart-img");
    const noCartMsg = document.querySelector(".no-cart-msg");
    const orderButton = document.querySelector(".header__cart-view");

    if (cartList.querySelectorAll(".header__cart-item").length === 0) {
      noCartImg.style.display = "block";
      noCartMsg.style.display = "block";
      // Vô hiệu hóa nút đặt đơn
      orderButton.classList.add("btn--disabled");
      orderButton.style.cursor = "not-allowed";
      orderButton.style.backgroundColor = "#ccc";
      orderButton.style.opacity = "0.7";
    } else {
      noCartImg.style.display = "none";
      noCartMsg.style.display = "none";
      // Kích hoạt lại nút đặt đơn
      orderButton.classList.remove("btn--disabled");
      orderButton.style.cursor = "pointer";
      orderButton.style.backgroundColor = "";
      orderButton.style.opacity = "1";
    }
  }
  checkCartEmpty();

  // Xử lý giỏ hàng
  const cartIcon = document.querySelector(".header__cart-icon");
  const cartLayout = document.querySelector(".header__cart-list");
  const cartWrap = document.querySelector(".header__cart-wrap");
  const body = document.querySelector("body");
  const addIcons = document.querySelectorAll(".home-product-item__add-icon");
  const cartList = document.querySelector(".header__cart-list-item");
  const cartTotal = document.querySelector(".header__cart-total");
  const cartCount = document.querySelector(".header__cart-count");
  const noCartImg = document.querySelector(".no-cart-img");
  const noCartMsg = document.querySelector(".no-cart-msg");

  cartIcon.addEventListener("click", function (event) {
    event.stopPropagation();
    cartLayout.classList.toggle("active");
  });

  cartWrap.addEventListener("click", function (event) {
    event.stopPropagation();
    cartLayout.classList.remove("active");
  });

  cartLayout.addEventListener("click", function (event) {
    event.stopPropagation();
  });

  function formatPrice(priceString) {
    return parseFloat(priceString.replace(/[^\d]/g, ""));
  }

  // Xử lý sự kiện click vào icon + (cả trong added và ngoài added)
  addIcons.forEach((icon) => {
    icon.addEventListener("click", function (event) {
      event.preventDefault();
      // Tìm đến sản phẩm gần nhất
      const product = icon.closest(".home-product-item");

      // Kiểm tra xem icon này có nằm trong phần added không
      if (icon.closest(".home-product-item__added")) {
        // Đây là icon + trong phần added (khi đã thêm sản phẩm)
        const quantityElement = product.querySelector(
          ".home-product-item__qnt-current"
        );
        let quantity = parseInt(quantityElement.textContent);
        quantity++;
        quantityElement.textContent = quantity;

        // Cập nhật giỏ hàng
        const productName = product.querySelector(
          ".home-product-item__name"
        ).innerText;
        let cartItem = document.querySelector(
          `.header__cart-item[data-name="${productName}"]`
        );
        if (cartItem) {
          let quantityElem = cartItem.querySelector(".header__cart-item-qnt");
          quantityElem.innerText = quantity;
        } else {
          // Nếu không tìm thấy trong giỏ hàng, thêm mới
          const productImg = product.querySelector(
            ".home-product-item__img"
          ).src;
          const productPrice = product.querySelector(
            ".home-product-item__price-current"
          ).innerText;
          addNewItemToCart(productName, productImg, productPrice, quantity);
        }
        updateCartTotal();
        updateCartCount();
        checkCartEmpty();
      } else {
        // Đây là icon + chính (khi chưa thêm sản phẩm)
        const addButton = product.querySelector(".home-product-item__add");
        const addedSection = product.querySelector(".home-product-item__added");
        if (addButton && addedSection) {
          // Hiển thị phần thêm/bớt số lượng
          addedSection.style.display = "flex";
          addButton.style.display = "none";

          // Cập nhật số lượng
          const quantityElement = product.querySelector(
            ".home-product-item__qnt-current"
          );
          quantityElement.textContent = "1";

          // Thêm vào giỏ hàng
          const productName = product.querySelector(
            ".home-product-item__name"
          ).innerText;
          const productImg = product.querySelector(
            ".home-product-item__img"
          ).src;
          const productPrice = product.querySelector(
            ".home-product-item__price-current"
          ).innerText;

          // Kiểm tra xem sản phẩm đã có trong giỏ hàng chưa
          let cartItem = document.querySelector(
            `.header__cart-item[data-name="${productName}"]`
          );
          if (cartItem) {
            // Nếu đã có, chỉ cập nhật số lượng
            let quantityElem = cartItem.querySelector(".header__cart-item-qnt");
            quantityElem.innerText = "1";
          } else {
            // Nếu chưa có, thêm mới vào giỏ hàng
            addNewItemToCart(productName, productImg, productPrice, 1);
          }

          updateCartTotal();
          updateCartCount();
          checkCartEmpty();
        }
      }
    });
  });

  // Hàm thêm một sản phẩm mới vào giỏ hàng
  function addNewItemToCart(productName, productImg, productPrice, quantity) {
    const cartList = document.querySelector(".header__cart-list-item");
    const cartItem = document.createElement("li");
    cartItem.classList.add("header__cart-item");
    cartItem.setAttribute("data-name", productName);
    cartItem.innerHTML = `
      <img src="${productImg}" alt="" class="header__cart-img">
      <div class="header__cart-item-info">
        <div class="header__cart-item-head">
          <h5 class="header__cart-item-name">${productName}</h5>
        </div>
        <div class="header__cart-item-body">
          <div class="header__cart-item-price-wrap">
            <span class="header__cart-item-price">${productPrice}</span>
            <span class="header__cart-item-multiply">x</span>
            <span class="header__cart-item-qnt">${quantity}</span>
          </div>
          <span class="header__cart-item-remove">Xóa</span>
        </div>
      </div>`;
    cartList.appendChild(cartItem);

    // Thêm sự kiện xóa sản phẩm khỏi giỏ hàng
    cartItem
      .querySelector(".header__cart-item-remove")
      .addEventListener("click", function () {
        cartItem.remove();
        updateCartTotal();
        updateCartCount();
        checkCartEmpty();
      });
  }

  //Ngăn reload trang từ product item
  const productItems = document.querySelectorAll(".home-product-item");
  productItems.forEach((item) => {
    item.addEventListener("click", function (event) {
      event.preventDefault();
    });
  });
  checkCartEmpty();

  // ====== Chức năng tìm kiếm sản phẩm ======
  const searchInput = document.querySelector(".header__search-input");
  const searchBtn = document.querySelector(".header__search-btn");

  function filterProducts(keyword) {
    const keywordLower = keyword.trim().toLowerCase();
    let anyVisible = false;
    document.querySelectorAll(".product-category").forEach((category) => {
      let categoryVisible = false;
      category.querySelectorAll(".home-product-item").forEach((item) => {
        const name = item
          .querySelector(".home-product-item__name")
          .innerText.toLowerCase();
        if (name.includes(keywordLower)) {
          item.parentElement.style.display = "";
          categoryVisible = true;
          anyVisible = true;
        } else {
          item.parentElement.style.display = "none";
        }
      });
      category.style.display = categoryVisible ? "" : "none";
    });
    // Hiển thị/thêm thông báo nếu không có sản phẩm nào
    let noti = document.getElementById("search-not-found");
    if (!anyVisible) {
      if (!noti) {
        noti = document.createElement("div");
        noti.id = "search-not-found";
        noti.style.display = "flex";
        noti.style.flexDirection = "column";
        noti.style.alignItems = "center";
        noti.style.justifyContent = "center";
        noti.style.minHeight = "340px";
        noti.style.width = "100%";
        noti.style.background = "transparent";
        noti.innerHTML = `
          <img src="./assets/imgs/notfound.svg" alt="Không tìm thấy" style="width:200px;max-width:30vw;margin-bottom:24px;opacity:0.8;">
          <div style="font-size:2.5rem;font-weight:700;color:var(--primary-color);margin-bottom:20px;">Không tìm thấy sản phẩm phù hợp</div>
          <div style="font-size:1.5rem;color:#555;">Vui lòng thử từ khóa khác!</div>
        `;
        const container = document.getElementById(
          "product-categories-container"
        );
        if (container) {
          // Xóa mọi thông báo cũ nếu có
          Array.from(container.querySelectorAll("#search-not-found")).forEach(
            (e) => e.remove()
          );
          container.appendChild(noti);
        }
      }
    } else {
      if (noti) noti.remove();
    }
  }

  function clearProductFilter() {
    document.querySelectorAll(".product-category").forEach((category) => {
      category.style.display = "";
      category.querySelectorAll(".home-product-item").forEach((item) => {
        item.parentElement.style.display = "";
      });
    });
  }

  // ==== Lưu và hiển thị lịch sử tìm kiếm ====
  function saveSearchHistory(keyword) {
    if (!keyword || !keyword.trim()) return;
    let history = JSON.parse(localStorage.getItem("searchHistory") || "[]");
    keyword = keyword.trim();
    history = history.filter(
      (item) => item.toLowerCase() !== keyword.toLowerCase()
    );
    history.unshift(keyword);
    if (history.length > 5) history = history.slice(0, 5);
    localStorage.setItem("searchHistory", JSON.stringify(history));
    renderSearchHistory();
  }
  function renderSearchHistory() {
    const history = JSON.parse(localStorage.getItem("searchHistory") || "[]");
    const historyList = document.querySelector(
      ".header__search-history .history-list"
    );
    if (!historyList) return;
    historyList.innerHTML = "";
    if (history.length === 0) {
      historyList.innerHTML =
        '<li class="history-item"><span style="color:#888">Chưa có lịch sử tìm kiếm</span></li>';
      return;
    }
    history.forEach((item, idx) => {
      const li = document.createElement("li");
      li.className = "history-item";
      li.style.display = "flex";
      li.style.alignItems = "center";
      // Link từ khóa
      const a = document.createElement("a");
      a.href = "#";
      a.innerText = item;
      a.style.flex = "1";
      a.style.overflow = "hidden";
      a.style.textOverflow = "ellipsis";
      a.style.whiteSpace = "nowrap";
      a.addEventListener("click", function (e) {
        e.preventDefault();
        if (searchInput) searchInput.value = item;
        filterProducts(item);
      });
      // Nút xoá
      const delBtn = document.createElement("button");
      delBtn.type = "button";
      delBtn.title = "Xoá khỏi lịch sử";
      delBtn.innerHTML =
        '<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M4.64645 4.64645C4.84171 4.45118 5.15829 4.45118 5.35355 4.64645L8 7.29289L10.6464 4.64645C10.8417 4.45118 11.1583 4.45118 11.3536 4.64645C11.5488 4.84171 11.5488 5.15829 11.3536 5.35355L8.70711 8L11.3536 10.6464C11.5488 10.8417 11.5488 11.1583 11.3536 11.3536C11.1583 11.5488 10.8417 11.5488 10.6464 11.3536L8 8.70711L5.35355 11.3536C5.15829 11.5488 4.84171 11.5488 4.64645 11.3536C4.45118 11.1583 4.45118 10.8417 4.64645 10.6464L7.29289 8L4.64645 5.35355C4.45118 5.15829 4.45118 4.84171 4.64645 4.64645Z" fill="#aaa"/></svg>';
      delBtn.style.background = "none";
      delBtn.style.border = "none";
      delBtn.style.marginLeft = "8px";
      delBtn.style.cursor = "pointer";
      delBtn.style.padding = "2px";
      delBtn.addEventListener("click", function (e) {
        e.stopPropagation();
        e.preventDefault();
        let history = JSON.parse(localStorage.getItem("searchHistory") || "[]");
        history = history.filter((h) => h.toLowerCase() !== item.toLowerCase());
        localStorage.setItem("searchHistory", JSON.stringify(history));
        renderSearchHistory();
      });
      li.appendChild(a);
      li.appendChild(delBtn);
      historyList.appendChild(li);
    });
  }
  renderSearchHistory();

  // Giữ tab lịch sử khi click vào bên trong
  const searchHistory = document.querySelector(".header__search-history");
  if (searchInput && searchHistory) {
    // Hiện tab khi focus vào input
    searchInput.addEventListener("focus", function () {
      searchHistory.style.display = "block";
    });
    // Ẩn tab khi blur, trừ khi blur là do click vào chính tab lịch sử
    searchInput.addEventListener("blur", function (e) {
      setTimeout(() => {
        if (!searchHistory.matches(":hover")) {
          searchHistory.style.display = "none";
        }
      }, 120);
    });
    // Khi rê chuột ra khỏi tab lịch sử thì ẩn nếu input không focus
    searchHistory.addEventListener("mouseleave", function () {
      if (document.activeElement !== searchInput) {
        searchHistory.style.display = "none";
      }
    });
    // Khi click vào bất kỳ phần tử con nào trong tab lịch sử thì giữ lại tab
    searchHistory.addEventListener("mousedown", function (e) {
      e.preventDefault();
    });
  }

  // Sự kiện nút tìm kiếm
  if (searchBtn && searchInput) {
    searchBtn.addEventListener("click", function (e) {
      e.preventDefault();
      const keyword = searchInput.value;
      if (keyword.trim() === "") {
        clearProductFilter();
      } else {
        filterProducts(keyword);
        saveSearchHistory(keyword);
      }
    });
    // Sự kiện Enter trong input
    searchInput.addEventListener("keydown", function (e) {
      if (e.key === "Enter") {
        e.preventDefault();
        const keyword = searchInput.value;
        if (keyword.trim() === "") {
          clearProductFilter();
        } else {
          filterProducts(keyword);
          saveSearchHistory(keyword);
        }
      }
    });
  }

  // Hàm set active category cho PC
  window.setActiveCategoryPC = function (categoryId) {
    const categoryLinks = document.querySelectorAll(".category-item__link");
    categoryLinks.forEach((link) => {
      if (link.getAttribute("href") === `#${categoryId}`) {
        link.classList.add("category-item--active");
      } else {
        link.classList.remove("category-item--active");
      }
    });
  };
});
