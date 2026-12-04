// ============================================================
//  Shopme – App Data & Shared Logic
// ============================================================

// ---- Product Catalog ----
const PRODUCTS = [
  {
    id: 1,
    title: "Apple AirPods Pro (2nd Generation) Wireless Ear Buds",
    brand: "Apple",
    category: "Electronics",
    price: 189.00,
    originalPrice: 249.00,
    rating: 4.7,
    reviews: 82341,
    badge: "Best Seller",
    delivery: "FREE delivery Tomorrow",
    stock: "In Stock",
    image: "/images/airpods-pro-1.jpg",
    images: [
      "/images/airpods-pro-1.jpg",
      "/images/airpods-pro-2.jpg",
      "/images/airpods-pro-3.jpg"
    ],
    features: [
      "Active Noise Cancellation reduces unwanted background noise",
      "Adaptive Transparency lets outside sounds in while reducing loud environmental noise",
      "Personalized Spatial Audio with dynamic head tracking",
      "Up to 6 hours of listening time (30 hours with case)",
      "Sweat and water resistant (IPX4)"
    ],
    variants: { colors: [], sizes: [] }
  },
  {
    id: 2,
    title: "Samsung 65-Inch Class QLED 4K UHD Smart TV",
    brand: "Samsung",
    category: "Electronics",
    price: 697.99,
    originalPrice: 999.99,
    rating: 4.5,
    reviews: 12450,
    badge: "Deal",
    delivery: "FREE delivery in 2 days",
    stock: "In Stock",
    image: "/images/samsung-tv-1.jpg",
    images: [
      "/images/samsung-tv-1.jpg",
      "/images/samsung-tv-2.jpg"
    ],
    features: [
      "Quantum Processor 4K: Intelligently upgrades any content to 4K",
      "100% Color Volume with Quantum Dot",
      "Quantum HDR for breathtaking brightness and contrast",
      "Motion Rate 240 for fast-moving content",
      "Smart TV powered by Tizen OS"
    ],
    variants: { sizes: ["55\"", "65\"", "75\"", "85\""] }
  },
  {
    id: 3,
    title: "Nike Air Max 270 Men's Running Shoes",
    brand: "Nike",
    category: "Clothing",
    price: 99.95,
    originalPrice: 150.00,
    rating: 4.6,
    reviews: 34210,
    badge: "Best Seller",
    delivery: "FREE delivery Tomorrow",
    stock: "In Stock",
    image: "/images/nike-airmax-1.jpg",
    images: [
      "/images/nike-airmax-1.jpg",
      "/images/nike-airmax-2.jpg"
    ],
    features: [
      "Large Max Air unit delivers all-day comfort",
      "Foam midsole feels soft and springy",
      "Mesh upper is lightweight and breathable",
      "Rubber outsole offers durable traction",
      "Available in multiple colors"
    ],
    variants: { sizes: ["7", "8", "9", "10", "11", "12"], colors: ["Black", "White", "Red"] }
  },
  {
    id: 4,
    title: "Instant Pot Duo 7-in-1 Electric Pressure Cooker, 6 Quart",
    brand: "Instant Pot",
    category: "Home & Kitchen",
    price: 59.99,
    originalPrice: 99.95,
    rating: 4.8,
    reviews: 152000,
    badge: "Amazon's Choice",
    delivery: "FREE delivery Tomorrow",
    stock: "In Stock",
    image: "/images/instant-pot-1.jpg",
    images: [
      "/images/instant-pot-1.jpg"
    ],
    features: [
      "7-IN-1 APPLIANCE: Pressure cooker, slow cooker, rice cooker, steamer, sauté pan, yogurt maker, and food warmer",
      "FAST: Dinner in as fast as 30 minutes",
      "EASY: 13 customizable Smart Programs for consistent, easy-to-make meals",
      "SAFE: 10+ built-in safety features",
      "Cook two foods simultaneously with the stainless steel cooking pot"
    ],
    variants: { sizes: ["3 Qt", "6 Qt", "8 Qt"] }
  },
  {
    id: 5,
    title: "The Alchemist - Paulo Coelho (Paperback)",
    brand: "HarperOne",
    category: "Books",
    price: 9.99,
    originalPrice: 16.99,
    rating: 4.7,
    reviews: 68900,
    badge: "Best Seller",
    delivery: "FREE delivery Tomorrow with Prime",
    stock: "In Stock",
    image: "/images/alchemist-book-1.jpg",
    images: [
      "/images/alchemist-book-1.jpg",
      "/images/alchemist-book-2.jpg"
    ],
    features: [
      "Paperback – 208 pages",
      "A fable about following your dream",
      "Published by HarperOne",
      "Language: English",
      "Over 150 million copies sold worldwide"
    ],
    variants: {}
  },
  {
    id: 6,
    title: "Dyson V15 Detect Cordless Vacuum Cleaner",
    brand: "Dyson",
    category: "Home & Kitchen",
    price: 449.99,
    originalPrice: 599.99,
    rating: 4.5,
    reviews: 9870,
    badge: "Deal",
    delivery: "FREE delivery in 2 days",
    stock: "In Stock",
    image: "/images/dyson-v15-1.jpg",
    images: [
      "/images/dyson-v15-1.jpg"
    ],
    features: [
      "Laser detects microscopic dust on hard floors",
      "HEPA filtration captures 99.97% of particles",
      "Automatically optimizes suction with real-time particle counts",
      "Up to 60 minutes of fade-free power",
      "Comes with 9 attachments"
    ],
    variants: {}
  },
  {
    id: 7,
    title: "Levi's Men's 511 Slim Fit Jeans",
    brand: "Levi's",
    category: "Clothing",
    price: 39.99,
    originalPrice: 69.50,
    rating: 4.4,
    reviews: 45320,
    badge: null,
    delivery: "FREE delivery Tomorrow",
    stock: "In Stock",
    image: "/images/levis-511-1.jpg",
    images: [
      "/images/levis-511-1.jpg"
    ],
    features: [
      "Slim fit from hip to ankle",
      "100% Cotton denim",
      "Sits below the waist",
      "Button fly and zip fly options",
      "Machine wash"
    ],
    variants: { sizes: ["28x30", "30x30", "32x30", "34x30", "36x30"], colors: ["Blue", "Black", "Grey"] }
  },
  {
    id: 8,
    title: "Sony WH-1000XM5 Wireless Noise Canceling Headphones",
    brand: "Sony",
    category: "Electronics",
    price: 279.99,
    originalPrice: 399.99,
    rating: 4.6,
    reviews: 28800,
    badge: "Deal",
    delivery: "FREE delivery Tomorrow",
    stock: "In Stock",
    image: "/images/sony-xm5-1.jpg",
    images: [
      "/images/sony-xm5-1.jpg",
      "/images/sony-xm5-2.jpg"
    ],
    features: [
      "Industry-leading noise cancellation with 8 mics",
      "30-hour battery life, 3-min quick charge = 3 hours playback",
      "Multipoint connection: Connect to 2 Bluetooth devices simultaneously",
      "Crystal clear hands-free calling",
      "Ultra-comfortable lightweight design"
    ],
    variants: { colors: ["Black", "Silver"] }
  },
  {
    id: 9,
    title: "KitchenAid 5-Qt. Artisan Stand Mixer – Empire Red",
    brand: "KitchenAid",
    category: "Home & Kitchen",
    price: 329.99,
    originalPrice: 499.99,
    rating: 4.8,
    reviews: 37600,
    badge: "Best Seller",
    delivery: "FREE delivery in 2 days",
    stock: "In Stock",
    image: "/images/kitchenaid-mixer-1.jpg",
    images: [
      "/images/kitchenaid-mixer-1.jpg"
    ],
    features: [
      "5-quart stainless steel bowl for up to 9 dozen cookies",
      "10 speeds to thoroughly mix, whip, and fold ingredients",
      "Tilt-Head design allows clear access to bowl and attached accessories",
      "Power Hub fits optional attachments including pasta maker, vegetable spiralizer",
      "Includes flat beater, dough hook, and wire whip"
    ],
    variants: { colors: ["Empire Red", "Contour Silver", "Ice Blue", "Onyx Black"] }
  },
  {
    id: 10,
    title: "Kindle Paperwhite (16 GB) – Waterproof E-Reader",
    brand: "Amazon",
    category: "Electronics",
    price: 109.99,
    originalPrice: 139.99,
    rating: 4.7,
    reviews: 98200,
    badge: "Amazon's Choice",
    delivery: "FREE delivery Tomorrow",
    stock: "In Stock",
    image: "/images/kindle-paperwhite-1.jpg",
    images: [
      "/images/kindle-paperwhite-1.jpg"
    ],
    features: [
      "The thinnest, lightest Paperwhite ever",
      "6.8\" display with thinner borders and adjustable warm light",
      "300 ppi glare-free display",
      "Waterproof (IPX8): read in the bath or pool",
      "Weeks of battery life, not hours"
    ],
    variants: { colors: ["Black", "Denim", "Agave"] }
  },
  {
    id: 11,
    title: "LEGO Icons Eiffel Tower Building Set – 10307",
    brand: "LEGO",
    category: "Toys & Games",
    price: 209.99,
    originalPrice: 249.99,
    rating: 4.9,
    reviews: 7200,
    badge: null,
    delivery: "FREE delivery Tomorrow",
    stock: "In Stock",
    image: "/images/lego-eiffel-1.jpg",
    images: [
      "/images/lego-eiffel-1.jpg"
    ],
    features: [
      "10,001 pieces, standing over 59in (149cm) tall",
      "Authentic replica of Paris's famous Eiffel Tower",
      "Features 3 internal floors, elevator and viewing platform",
      "Collector's display piece for adults",
      "Ages 18+"
    ],
    variants: {}
  },
  {
    id: 12,
    title: "Adidas Ultraboost 22 Running Shoes – Women's",
    brand: "Adidas",
    category: "Clothing",
    price: 119.00,
    originalPrice: 190.00,
    rating: 4.5,
    reviews: 22100,
    badge: null,
    delivery: "FREE delivery Tomorrow",
    stock: "In Stock",
    image: "/images/adidas-ultraboost-1.jpg",
    images: [
      "/images/adidas-ultraboost-1.jpg"
    ],
    features: [
      "BOOST midsole returns energy with every step",
      "Primeknit+ upper adapts to your foot",
      "Continental rubber outsole for superior grip",
      "Lightstrike cushioning for explosive energy",
      "Recycled materials"
    ],
    variants: { sizes: ["5", "6", "7", "8", "9", "10"], colors: ["White/Black", "Core Black", "Wonder White"] }
  }
];

// ---- Helpers ----
function starsHTML(rating) {
  const full = Math.floor(rating);
  const half = rating - full >= 0.5 ? 1 : 0;
  const empty = 5 - full - half;
  return "★".repeat(full) + (half ? "½" : "") + "☆".repeat(empty);
}

function formatPrice(p) {
  return p.toFixed(2);
}

function discountPct(orig, curr) {
  return Math.round((1 - curr / orig) * 100);
}

// ---- Cart (localStorage) ----
function getCart() {
  return JSON.parse(localStorage.getItem("shopme_cart") || "[]");
}
function saveCart(cart) {
  localStorage.setItem("shopme_cart", JSON.stringify(cart));
  updateCartCount();
}
function addToCart(productId, qty = 1, variant = {}) {
  const cart = getCart();
  const existing = cart.find(i => i.id === productId && JSON.stringify(i.variant) === JSON.stringify(variant));
  if (existing) {
    existing.qty += qty;
  } else {
    const product = PRODUCTS.find(p => p.id === productId);
    if (product) {
      cart.push({ id: productId, qty, variant, price: product.price });
    }
  }
  saveCart(cart);
}
function removeFromCart(productId, variant = {}) {
  let cart = getCart();
  cart = cart.filter(i => !(i.id === productId && JSON.stringify(i.variant) === JSON.stringify(variant)));
  saveCart(cart);
}
function updateQty(productId, qty, variant = {}) {
  const cart = getCart();
  const item = cart.find(i => i.id === productId && JSON.stringify(i.variant) === JSON.stringify(variant));
  if (item) {
    item.qty = qty;
    if (item.qty <= 0) return removeFromCart(productId, variant);
  }
  saveCart(cart);
}
function updateCartCount() {
  const cart = getCart();
  const total = cart.reduce((sum, i) => sum + i.qty, 0);
  document.querySelectorAll(".cart-count").forEach(el => { el.textContent = total; });
}

// ---- Toast ----
function showToast(msg) {
  let toast = document.getElementById("toast");
  if (!toast) {
    toast = document.createElement("div");
    toast.id = "toast";
    toast.className = "toast";
    document.body.appendChild(toast);
  }
  toast.innerHTML = `<span class="toast-icon">✓</span>${msg}`;
  toast.classList.add("show");
  clearTimeout(toast._timer);
  toast._timer = setTimeout(() => toast.classList.remove("show"), 2800);
}

// ---- Navigate to product detail ----
function goToProduct(id) {
  window.location.href = `product.html?id=${id}`;
}

// ---- Navigate to cart ----
function goToCart() {
  window.location.href = "cart.html";
}

// ---- Search (used from any page) ----
function performSearch(query) {
  if (query.trim()) {
    window.location.href = `index.html?search=${encodeURIComponent(query.trim())}`;
  }
}

// Init cart count on page load
document.addEventListener("DOMContentLoaded", updateCartCount);
