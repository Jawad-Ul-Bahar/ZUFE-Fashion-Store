Jawad Ul Bahar | Full-Stack AI Developer | Python • React • AI Automation | SQL & MongoDB

# ZUFÉ — Fashion E-commerce Store

ZUFÉ is a PHP/MySQL fashion store with a customer storefront, an admin panel,
and a built-in shopping assistant that answers from live store data. Shoppers
can browse collections, open product pages with size/colour options, use the
cart and wishlist, place orders, track them, and ask the assistant about
prices, delivery charges and returns without leaving the page.

![PHP](https://img.shields.io/badge/PHP-8.2%2B-777BB4?style=for-the-badge&logo=php&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL%20%2F%20MariaDB-005C84?style=for-the-badge&logo=mysql&logoColor=white)
![Bootstrap](https://img.shields.io/badge/Bootstrap-563D7C?style=for-the-badge&logo=bootstrap&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?style=for-the-badge&logo=javascript&logoColor=black)

## What is inside

**Storefront**

- Home page with seasonal hero slider, category banners and product showcase
- Shop page with category filtering and product search
- Product detail pages with front/back images per colour, size and colour
  selection, ratings, and add-to-cart
- Cart with per-area delivery charges, product tax and order submission
- Wishlist, account registration/login, order history and order tracking
- About, contact, FAQs, shipping and returns pages
- Responsive layout with a polished ZUFÉ purple/plum identity

**ZUFÉ shopping assistant**

- Floating "Ask ZUFÉ" chat on storefront pages (`js/zufe-assistant.js`)
- Answers from the **live database**: product prices, stock, sizes, colours,
  collections and per-area delivery charges (`chatbot.php`, `chatbot_lib.php`)
- Store policies from the published pages: 1–2 business-day processing and
  14-day returns/exchanges in original condition and packaging
- Product cards in chat link straight to the product page
- Honest fallback: when the store data does not cover a question, the
  assistant says so and points to support instead of inventing an answer
- No paid API or API key is required; matching is rule-based retrieval over
  the store catalogue

**Admin panel** (`adminpanel3/`)

- Dashboard, product and category management (add/edit with images)
- Order management, completed/deleted orders and sales reports
- Delivery-area and charge management (these values feed the assistant)

## Tech stack

- PHP 8.2+ (verified on PHP 8.3.6), MySQL/MariaDB (verified on MariaDB 10.11)
- Bootstrap, jQuery, Slick slider, Font Awesome (bundled in `vendor/`)
- PHPMailer (bundled) for optional contact/newsletter/order email

## How to run

You need PHP with the `mysqli` extension and a MySQL/MariaDB server. On
Windows the easiest route is XAMPP, which bundles both.

### 1. Install XAMPP (one time)

Download **XAMPP 8.2.x** (PHP 8.2 + MariaDB 10.4) from
<https://www.apachefriends.org/download.html> and install it with the default
options. You do not need to keep it running all the time — only while using
the store.

### 2. Get the code

```bash
git clone https://github.com/Jawad-Ul-Bahar/E-commerce-store.git
cd E-commerce-store
```

### 3. Create and import the database (one time)

1. Open the **XAMPP Control Panel** and click **Start** next to **MySQL**.
2. Open <http://localhost/phpmyadmin>, go to **Databases**, create a database
   named **`adminpanel`** (collation `utf8mb4_general_ci`).
3. Select `adminpanel`, open the **Import** tab, choose
   **`database/schema.sql`** from this project, and click **Import**.

   Command-line alternative (from the project folder, with MySQL running):

   ```bash
   mysql -u root -e "CREATE DATABASE IF NOT EXISTS adminpanel CHARACTER SET utf8mb4;"
   mysql -u root adminpanel < database/schema.sql
   ```

The import creates all tables and seeds the starter catalogue: 3 collections,
4 products with images, and 3 delivery areas. It contains **no user accounts
and no default passwords**.

### 4. Start the store

Double-click **`run.bat`** in the project folder. It finds PHP (PATH or
`C:\xampp\php\php.exe`), opens your browser, and serves the store at:

- Storefront: <http://localhost:8080>
- Admin panel: <http://localhost:8080/adminpanel3/>

Press **Ctrl+C** in the `run.bat` window to stop. Keep MySQL running in the
XAMPP Control Panel while the store is open.

Without `run.bat`, the equivalent command is:

```bash
php -S localhost:8080
```

### 5. Create your admin account

There is no default admin login. Register a normal account from the store
(**Register** page), then promote it once in phpMyAdmin (SQL tab, database
`adminpanel`), using your own email:

```sql
UPDATE users SET role = 'admin' WHERE email = 'you@example.com';
```

Then sign in at <http://localhost:8080/adminpanel3/>.

### Optional configuration

Defaults match a standard local XAMPP install, so no configuration is needed
locally. To override, set environment variables (see `.env.example`):
`ZUFE_DB_HOST`, `ZUFE_DB_USER`, `ZUFE_DB_PASS`, `ZUFE_DB_NAME`,
`ZUFE_DB_PORT`. Outgoing mail (contact form, newsletter, order emails) is
optional and only sends when `ZUFE_SMTP_USER` and `ZUFE_SMTP_PASS` are set,
with optional `ZUFE_SMTP_HOST`, `ZUFE_MAIL_FROM` and `ZUFE_MAIL_TO`. Never
commit real credentials.

## Verify the assistant

With the database imported:

```bash
php tests/chatbot_test.php
```

This checks live price lookup, delivery charges, the returns policy, the
catalogue listing and the honest fallback against your database.

## Project structure

```text
index.php              Home page
product.php            Shop / category / search
product-detail.php     Product page (size, colour, ratings, add to cart)
shoping-cart.php       Cart, delivery area, tax, order submission
wishlist-view.php      Wishlist
your_orders.php        Order history
track_order.php        Order tracking
login.php / register.php   Customer account
about.php, contact.php, faqs.php, shipping.php, returns.php
header.php / footer.php    Shared storefront layout
chatbot.php            Shopping assistant endpoint (JSON)
chatbot_lib.php        Assistant logic over live store data
css/zufe-polish.css    Storefront polish + assistant styles
js/zufe-assistant.js   Assistant chat widget
connection.php         Database connection (environment-based)
database/schema.sql    Schema + starter catalogue seed
adminpanel3/           Admin panel (products, orders, delivery, reports)
tests/chatbot_test.php Assistant smoke test
run.bat                Windows one-click local run
```

## Honest notes and limitations

- The starter catalogue is small (4 products, 3 delivery areas in Karachi);
  add products and areas from the admin panel and the assistant picks them up
  immediately.
- Delivery charges are configured per area. Areas that are not configured
  must be confirmed with the store team — the assistant says exactly that.
- The assistant is rule-based retrieval over store data, not a general
  language model; outside store topics it declines honestly.
- Legacy account passwords are stored as plain text in `users.pass` (original
  design). Do not reuse a real password here, and hash passwords before any
  production deployment.
- Email features need your own SMTP credentials in environment variables;
  without them the store runs and mail simply does not send.

## Author

Jawad Ul Bahar — [GitHub](https://github.com/Jawad-Ul-Bahar)

## Demo

🎬 **Demo video:** [zufe-demo-v2.mp4](zufe-demo-v2.mp4)

## Screenshots

| Home | Shop |
|---|---|
| ![ZUFÉ home](screenshots/01-home.png) | ![ZUFÉ shop](screenshots/02-shop.png) |
| ![Product detail](screenshots/03-product-detail.png) | ![AI assistant — live price](screenshots/04-assistant-live-price.png) |
| ![AI assistant — delivery](screenshots/05-assistant-delivery.png) | ![Cart](screenshots/06-cart.png) |
| ![Admin login](screenshots/07-admin-login.png) | |






