// Coupon handling for the checkout page.

// 1249.5 -> "$1,249.50"
// Uses Intl rather than a regex: the previous lookbehind regex (?<!...) is a
// parse-time SyntaxError in Safari < 16.4, which dropped this whole file and
// left the "Apply coupon" button with no handler on older iPhones.
const moneyFormat = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' });
function formatMoney(amount) {
  return moneyFormat.format(amount);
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
