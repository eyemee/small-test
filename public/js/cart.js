// Cart state shared with coupon.js
window.cart = { subtotal: 1338.5, discount: 0 };

function renderTotals() {
  const fmt = window.formatMoney || ((n) => '$' + n.toFixed(2));
  document.getElementById('subtotal').textContent = fmt(window.cart.subtotal);
  document.getElementById('discount').textContent = window.cart.discount ? '-' + fmt(window.cart.discount) : '–';
  document.getElementById('total').textContent = fmt(window.cart.subtotal - window.cart.discount);
}
window.renderTotals = renderTotals;
document.addEventListener('DOMContentLoaded', renderTotals);
