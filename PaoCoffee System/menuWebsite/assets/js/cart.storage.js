// cart.storage.js - Quản lý đồng bộ giỏ hàng qua localStorage trên mọi trang

// Lưu giỏ hàng vào localStorage
function saveCartToStorage(cartItems) {
  localStorage.setItem('cartItems', JSON.stringify(cartItems));
}

// Thêm 1 sản phẩm vào cart (hoặc cập nhật số lượng nếu đã có)
function addOrUpdateCartItem(product) {
  let cartItems = loadCartFromStorage();
  const idx = cartItems.findIndex(item => item.productID === product.productID);
  if (idx !== -1) {
    cartItems[idx].quantity = product.quantity;
    cartItems[idx].price = product.price;
  } else {
    cartItems.push(product);
  }
  saveCartToStorage(cartItems);
}

// Xóa 1 sản phẩm khỏi cart
function removeCartItem(productID) {
  let cartItems = loadCartFromStorage();
  cartItems = cartItems.filter(item => item.productID !== productID);
  saveCartToStorage(cartItems);
}


// Lấy giỏ hàng từ localStorage
function loadCartFromStorage() {
  return JSON.parse(localStorage.getItem('cartItems') || '[]');
}

// Cập nhật số lượng hiển thị trên icon giỏ hàng
function updateCartIconCount() {
  const cartItems = loadCartFromStorage();
  let count = 0;
  cartItems.forEach(item => { count += item.quantity || 1; });
  const cartCountEls = document.querySelectorAll('.header__cart-notice, .cart-count');
  cartCountEls.forEach(el => { el.textContent = count > 0 ? count : ''; });
}

function renderCartFromStorage(renderCallback) {
  const cartItems = loadCartFromStorage();
  if (typeof renderCallback === 'function') {
    renderCallback(cartItems);
  }
  updateCartIconCount();
}

// Khi load trang, luôn cập nhật số lượng lên icon
window.addEventListener('DOMContentLoaded', updateCartIconCount);
