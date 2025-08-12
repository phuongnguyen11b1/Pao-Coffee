// main.js: Xử lý điều hướng và active danh mục dùng chung cho toàn website
(function() {
  // Hàm scroll mượt đến id, có offset (dùng cho mọi trang)
  window.smoothScrollToId = function(id, offset = 0) {
    const target = document.getElementById(id);
    if (target) {
      const targetPosition = target.getBoundingClientRect().top + window.pageYOffset - offset;
      window.scrollTo({ top: targetPosition, behavior: 'smooth' });
    }
  };

  // Hàm set active cho menu PC
  window.setActiveCategoryPC = function(href) {
    document.querySelectorAll('.category-item').forEach(li => {
      li.classList.remove('category-item--active');
      const a = li.querySelector('a');
      if (a && a.getAttribute('href') === href) {
        li.classList.add('category-item--active');
      }
    });
  };

  // Hàm set active cho menu mobile
  window.setActiveCategoryMobile = function(href) {
    document.querySelectorAll('.mobile-category__link').forEach(link => {
      link.classList.remove('category-item-mobile-active');
      if (link.getAttribute('href') === href) {
        link.classList.add('category-item-mobile-active');
      }
    });
  };
})();
