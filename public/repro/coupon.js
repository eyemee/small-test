// REPRO ONLY: the original, unfixed coupon.js (lookbehind regex breaks Safari < 16.4).
// Served at /repro/ so the bug can be reproduced on an iOS simulator. Not used by the real checkout.
// Coupon handling for the checkout page.

// Adds thousands separators: 1249.5 -> "$1,249.50"
function formatMoney(amount) {
  return '$' + amount.toFixed(2).replace(/\B(?<!\.\d*)(?=(\d{3})+(?!\d))/g, ',');
}
window.formatMoney = formatMoney;

function setMessage(text, kind) {
  const el = document.getElementById('coupon-msg');
  el.textContent = text;
  el.className = kind;
}

async function applyCoupon(event) {
  event.preventDefault();
  const code = document.getElementById('coupon-code').value.trim();
  if (!code) return setMessage('Enter a coupon code.', 'error');

  const res = await fetch('/api/coupons/validate', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ code }),
  });
  const data = await res.json();
  if (!data.ok) return setMessage(data.error, 'error');

  const { type, value } = data.coupon;
  window.cart.discount = type === 'percent' ? (window.cart.subtotal * value) / 100 : value;
  window.renderTotals();
  setMessage(`Coupon applied: you save ${formatMoney(window.cart.discount)}.`, 'success');
}

document.getElementById('coupon-form').addEventListener('submit', applyCoupon);
