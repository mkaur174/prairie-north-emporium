# Prairie North Board Game & Hobby Emporium — WEBD-3011 E-Commerce Project

## Completed Features Summary (52% Total — 18 Features, All 4 Starred Features Included)

- **1.1** — Gain access to an admin dashboard by providing a username and password. (2%)
- **1.2** — Add, edit or delete product listings by way of an admin dashboard. ✩ (2%)
- **1.4** — Edit the content of the website's contact and about page. (2%)
- **1.5** — Create and maintain a list of product categories and assign categories to new or existing products. (2%)
- **1.6** — Seed your product database with products and associated categories. (2%)
- **2.1** — Navigate through the available products by way of a front page. ✩ (2%)
- **2.2** — Navigate through the available products by category. (2%)
- **2.3** — View the details of any of the available products on their own product page. ✩ (2%)
- **2.4** — Two or more of the following. Filter the products to see only the products that are: on sale, new, recently updated. (2%)
- **2.5** — Products listing are paginated. (There's a gem for that.) (2%)
- **2.6** — Search through the available products using a keyword search by category. (4%)
- **3.1.1** — Add various products to a shopping cart saved in session. (4%)
- **3.1.2** — Edit quantity of items in shopping cart and remove items from cart. Be able to edit quantity on its own after adding to cart. (4%)
- **3.1.3** — Complete a checkout process after filling their shopping cart. (8%)
- **3.2.1** — List all past orders along with the order details. (Can also be implemented for all customers from the admin dashboard.) (4%)
- **4.1.4** — Make use of Rails "View Partials" to DRY up your views. (2%)
- **4.2.1** — Use Rails validations in all of your models (except join models) to ensure that data submitted to the site by administrator and customers is present and correctly formatted. (2%)
- **5.1** — Use git and github to keep your source under control with the ability to push from master to origin. 32 commits and three branch minimum. ✩ (4%)

**Total:** 52% | **Starred Features Completed:** 4 / 4 (1.2, 2.1, 2.3, 5.1) |

---

## Feature-by-Feature Implementation & Demonstration Guide

### 1. Product Administration

#### **1.1 — Admin Dashboard Login (2%)**
- **How Built It:** Installed the `activeadmin` and `devise` gems (`rails generate active_admin:install`), creating the `AdminUser` model with encrypted password authentication and a seeded admin account (`admin@prairienorth.ca` / `password123`).
- **How:** Navigate to `http://127.0.0.1:3000/admin`, log out if already signed in, and log in using `admin@prairienorth.ca` and `password123`.

#### **1.2 — Add, Edit, or Delete Product Listings via Admin Dashboard ✩ (2%)**
- **How We Built It:** Registered `Product` in `app/admin/products.rb` with `permit_params :title, :description, :price, :stock_quantity, :category_id`, custom index columns, and a form supporting category assignment, pricing, stock, and descriptions (no lorem ipsum).
- **How:** Go to **Admin -> Products** (`/admin/products`). Create a new board game product, edit an existing product's price or description (this also sets up Feature `2.4` Recently Updated), and delete a test product.

#### **1.4 — Edit Contact and About Page Content (2%)**
- **How Built It:** Created a `Page` model (`title`, `slug`, `content`) seeded with `"about"` and `"contact"` records, registered `app/admin/pages.rb` restricted to `actions :index, :show, :edit, :update` (no scaffolded CRUD), and mapped `/about` and `/contact` routes to `PagesController#show`.
- **How** Open `/about` and `/contact` on the storefront, then go to **Admin -> Pages** (`/admin/pages`), edit the text on one of the pages, save it, and refresh the public page to show the updated content.

#### **1.5 — Create and Maintain Categories & Assign to Products (2%)**
- **How Built It:** Created the `Category` model (`has_many :products`) and `Product` association (`belongs_to :category`), and registered `app/admin/categories.rb` with `permit_params :name, :description`.
- **How** Open **Admin -> Categories** (`/admin/categories`), create or edit a category, and assign a product to that category inside **Admin -> Products**.

#### **1.6 — Seed Product Database with Products & Categories (2%)**
- **How Built It:** Wrote `db/seeds.rb` to populate 4 distinct tabletop categories (*Board Games*, *Miniatures*, *Trading Cards*, *Artisan Puzzles*) with 104 authentic products (26 per category) and all 13 Canadian provinces/territories with their GST/PST/HST tax rates.
- **How** Show `db/seeds.rb` in VS Code and point out the 104 seeded products across 4 categories on the storefront (`104 products found`).

---

### 2. Product Display

#### **2.1 — Navigate Available Products via Front Page ✩ (2%)**
- **How Built It:** Configured `root "products#index"` in `config/routes.rb` and queried `Product.includes(:category).order(:title)` in `ProductsController#index`, rendering products in a responsive Bootstrap card grid.
- **How** Visit `http://127.0.0.1:3000/` and scroll through the main product catalog.

#### **2.2 — Navigate Available Products by Category (2%)**
- **How Built It:** Built a dedicated `CategoriesController#show` route (`/categories/:id`) and rendered dynamic category links in `app/views/shared/_navbar.html.erb` separate from the search form.
- **How** Click any category link in the top navigation bar (*Artisan Puzzles*, *Board Games*, *Miniatures*, *Trading Cards*) to view only that category's products.

#### **2.3 — View Product Details on Individual Product Page ✩ (2%)**
- **How Built It:** Implemented `ProductsController#show` (`/products/:id`) and `app/views/products/show.html.erb` displaying the product title, category badge, full description, price, available stock quantity, and an **Add to Cart** button.
- **How** Click any product title or **View Details** button on a product card to open its individual product page.

#### **2.4 — Filter Products by New and Recently Updated (2%)**
- **How Built It:** Added `scope :new_arrivals` (`created_at >= 3.days.ago`) and `scope :recently_updated` (`updated_at >= 3.days.ago AND updated_at > created_at`) in `app/models/product.rb`, wired to `params[:filter]` in `ProductsController#index` with filter buttons on the front page.
- **How** Click **New Arrivals** and **Recently Updated** buttons above the search bar on the front page to filter the catalog dynamically.

#### **2.5 — Paginated Product Listings (2%)**
- **How Built It:** Added the `kaminari` gem, chained `.page(params[:page]).per(12)` in `ProductsController#index` and `CategoriesController#show`, and rendered `<%= paginate @products %>` with Bootstrap pagination views.
- **How** Scroll to the bottom of the front page (`104 products found`, 12 per page) and click page numbers (`2`, `3`, `Next`) to navigate across pages.

#### **2.6 — Keyword Search by Category Dropdown (4%)**
- **How Built It:** Built a search form in `app/views/products/index.html.erb` with a keyword text input and a category `<select>` dropdown (`All Categories` or a specific category), querying `WHERE title LIKE ? OR description LIKE ?` combined with `category_id` filtering in `ProductsController#index`.
- **How** Enter a keyword (e.g., `"Dragon"` or `"Winnipeg"`), test searching across **All Categories**, and then restrict the same keyword to a specific category from the dropdown.

---

### 3. Product Orders

#### **3.1.1 — Add Products to Session-Based Shopping Cart (4%)**
- **How Built It:** Initialized `session[:cart] ||= {}` in `ApplicationController` (`{ product_id => quantity }`) and implemented `CartsController#add` (`POST /cart/add/:product_id`) with a live cart item counter in the navbar.
- **How** Click **Add to Cart** on multiple different products and show the navbar button updating to `Cart (2)`, `Cart (3)`, etc., then click **Cart** to view the session items.

#### **3.1.2 — Edit Cart Item Quantity & Independent Remove Button (4%)**
- **How Built It:** Built `app/views/carts/show.html.erb` with a dedicated quantity number field + **Update** form (`PATCH /cart/update/:product_id`) and a completely separate **Remove** button (`DELETE /cart/remove/:product_id`) handled by `CartsController#update` and `CartsController#remove`.
- **How** On `/cart`, change an item's quantity in the number box and click **Update** to recalculate the line total and subtotal; then click the separate **Remove** button on another item to delete it independently.

#### **3.1.3 — Checkout Process with Provincial Tax Invoice (8%)**
- **How Built It:** Implemented `OrdersController#new` and `#create` collecting customer contact and shipping details including a `Province` dropdown (`Customer belongs_to :province`). On submission, the controller looks up the selected province's `gst`, `pst`, and `hst` rates, calculates itemized taxes and `total_amount`, persists the `Customer`, `Order`, and `OrderItem` records (locking in unit prices), clears `session[:cart]`, and renders the itemized tax invoice on `OrdersController#show`.
- **How** Click **Proceed to Checkout**, fill out customer details, select **Manitoba** (5% GST + 7% PST) or **Ontario** (13% HST), submit the order, and walk through the generated tax invoice.

#### **3.2.1 — List All Past Orders with Customer, Products, Taxes & Grand Total in Admin (4%)**
- **How Built It:** Customized `app/admin/orders.rb` using `includes(customer: :province, order_items: :product)` so the `/admin/orders` index table displays every order alongside the customer's name/email/province, a bulleted list of ordered products with quantities and unit prices, the GST/PST/HST tax breakdown, and the grand total on a single screen without navigating to other pages.
- **How** Open **Admin -> Orders** (`/admin/orders`) and show the newly placed order with its customer info, product list, taxes, and grand total all visible on the main table.

---

### 4. Layout and Application Design

#### **4.1.4 — Rails View Partials to DRY Up Views (2%)**
- **How Built It:** Extracted reusable UI components into `app/views/shared/_navbar.html.erb`, `app/views/shared/_flash.html.erb`, and `app/views/products/_product_card.html.erb`, rendering them across `layouts/application.html.erb`, `products/index.html.erb`, and `categories/show.html.erb`.
- **How** Open `app/views/layouts/application.html.erb`, `app/views/products/index.html.erb`, and `app/views/categories/show.html.erb` in VS Code to show the `render` calls to the three partials.

#### **4.2.1 — Rails Model Validations on All Non-Join Models (2%)**
- **How Built It:** Added presence, uniqueness, numericality, and regex format validations across all non-join models (`Province`, `Category`, `Product`, `Customer`, `Order`, `Page`), leaving only the join model (`OrderItem`) without validations.
- **How** Open `app/models/customer.rb` and `app/models/product.rb` in VS Code, and submit invalid data on `/orders/new` (e.g., an invalid email or postal code) to trigger the validation error alerts.

---

### 5. Source Control, Deployment, Testing, and Dependency Management

#### **5.1 — Git & GitHub Version Control (32+ Commits, 3+ Branches) ✩ (4%)**
- **How Built It:** Initialized Git from day one (`master` pushed to `origin` on GitHub), developed features across separate feature branches (`feature/database-models`, `feature/admin-and-seeds`, `feature/storefront-and-search`, `feature/cart-and-checkout`, `feature/pagination`, `feature/product-filters`, `feature/admin-pages-and-orders`), and merged them into `master` with 35+ descriptive commits.
- **How** Open your GitHub repository (`https://github.com/mkaur174/prairie-north-emporium`)

git rev-list --count HEAD
git branch -a
git log --oneline --graph --all

git add README.md
git commit -m "changes in readme.md"
git push origin master

## Demonstration 2:
- **1.3** — Upload images for products by way of an admin dashboard. (4%)
- **3.3.2** — Store historical prices and taxes on orders so future product price or tax rate edits do not alter past orders. (2%)
- **4.1.3** — Include breadcrumb navigation to help users navigate through categories and products. (2%)
- **4.2.1** — Use Rails validations in all of your models (except join models) to ensure that data submitted to the site by administrator and customers is present and correctly formatted. (2%)
- **5.2** — Automatically resize uploaded product images into multiple sizes using Active Storage variants. (2%)

### *** 1.3- add or update image ***
- How I Built It:***  Configured Rails Active Storage (`rails active_storage:install` and `rails db:migrate`), added `has_one_attached :image` to `app/models/product.rb`, permitted `:image` in `app/admin/products.rb`, added `f.input :image, as: :file` to the ActiveAdmin product form, and configured Ransack allowlisting for `ActiveStorage::Record` in `config/initializers/active_admin.rb`.
- **How**
  1. Log in to **Admin -> Products** (`/admin/products`).
  2. Click **Edit** on any product, choose an image file under **Image**, and click **Update Product**.
  3. Show the uploaded image displayed on the Admin index table, Admin show page, storefront product card (`/`), and product detail page (`/products/:id`).

#### **3.3.2 — Preserve Historical Prices & Taxes on Past Orders (2%)**
- **How I Built It:** `OrderItem` stores its own `price` decimal column copied at checkout time (`unit_price: product.price`), and `Order` stores `subtotal`, `gst_amount`, `pst_amount`, `hst_amount`, and `total_amount` at the moment the order is submitted. Editing a product's price or provincial tax rate later never alters existing order records.
- **How**
  1. Open **Admin -> Orders** (`/admin/orders`) and note the unit price and total on an existing order.
  2. Go to **Admin -> Products** (`/admin/products`), edit that same product's price, and save it.
  3. Return to **Admin -> Orders** (`/admin/orders`) and refresh to show that the past order still displays the original price and tax amounts.

#### **4.1.3 — Breadcrumb Navigation (2%)**
- **How I Built It:** Created a reusable Bootstrap breadcrumb partial in `app/views/shared/_breadcrumbs.html.erb` and rendered it on `app/views/categories/show.html.erb` (`Home > Category`) and `app/views/products/show.html.erb` (`Home > Category > Product Title`).
- **How** Click into any category from the navbar (`Home / Board Games`), then click into a product (`Home / Board Games / Product Title`), and click the breadcrumb links to navigate back up the hierarchy.

#### **4.2.1 — Complete Validations Across All Non-Join Models & Admin Forms (2%)**
- **How I Built It:** Added `presence: true` and datatype-specific validations (`numericality`, `format`, `length`, `inclusion`, `uniqueness`) for **every property** across **all 7 non-join models** (`AdminUser`, `Category`, `Product`, `Province`, `Customer`, `Order`, `Page`), leaving only the join model (`OrderItem`) without validations. ActiveAdmin automatically enforces these model validations on admin form submissions.
- **How**
  1. Open `app/models/` in VS Code (`admin_user.rb`, `product.rb`, `category.rb`, `province.rb`, `customer.rb`, `order.rb`, `page.rb`) to show every property has presence and datatype validations (e.g., `numericality` on all numeric columns).
  2. **Admin Validation Demo:** Go to `/admin/products/new` (or `/admin/admin_users/new`), submit blank fields or non-numeric text in **Price** / **Stock quantity**, and show ActiveAdmin blocking the submission with validation errors.
  3. **Customer Validation Demo:** Go to `/orders/new` and submit an invalid postal code or phone number to show checkout validation errors.

###  *** 5.2- add gem for resize ***
- **How I Built It:** Added the `image_processing` gem with `libvips` and rendered Active Storage `.variant(resize_to_limit: ...)` transformations across views:
  - `[60, 60]` thumbnail in ActiveAdmin `/admin/products` index table
  - `[150, 150]` / `[300, 300]` previews in ActiveAdmin edit/show views
  - `[400, 260]` card image in `app/views/products/_product_card.html.erb`
  - `[500, 400]` detail image in `app/views/products/show.html.erb`
- **How** Open `app/admin/products.rb`, `app/views/products/_product_card.html.erb`, and `app/views/products/show.html.erb` in VS Code to show the `.variant(resize_to_limit: [...])` calls, then inspect the rendered image dimensions in the browser.

## demonstration 3rd
## Final Marking Session — Step-by-Step Demonstration Guide

### 1. Feature 4.1.1 — W3C Valid HTML Markup (Demonstrate First)
- **What Was Built:** Added `<html lang="en">` to `app/views/layouts/application.html.erb`, enforced sequential semantic headings (`<h1>` -> `<h2>` -> `<h3>`) across all storefront views, created `app/views/pages/show.html.erb` for `/about` and `/contact`, and configured `W3cHtmlSanitizer` middleware (`app/middleware/w3c_html_sanitizer.rb`) to strip `autocomplete="off"` from hidden CSRF inputs.
- **How:**
  1. Open the storefront pages in Chrome: `http://127.0.0.1:3000/`, `/products/103`, `/categories/1`, `/cart`, `/about`, `/contact`, and `/customers/sign_in`.
  2. Press **`Ctrl + U`** (View Page Source) -> **`Ctrl + A`** -> **`Ctrl + C`**.
  3. Open the **W3C Nu Html Checker** (`https://validator.w3.org/#validate_by_input`), paste the source code, and click **Check** to show **0 Errors**.

---

### 2. Feature 4.1.2, 4.1.6 & 4.1.7 — Consistent & Responsive Storefront Design
- **What Was Built:** Unified Bootstrap 5.3.3 layout (`application.html.erb`), shared partials (`shared/navbar`, `shared/breadcrumbs`, `shared/flash`), responsive product cards, and custom theme rules in `app/assets/stylesheets/application.css`.
- **How:**
  1. Navigate across Home, Category, Product Detail, Cart, Checkout, Invoice, `/about`, and `/contact` to show consistent styling, cards, badges, and breadcrumbs.
  2. Open Chrome DevTools (**`F12`** -> Toggle Device Toolbar) to show the responsive collapsible navbar and mobile-friendly single-column layout.

---

### 3. Feature 3.1.4 & 3.1.5 — Customer Accounts & Saved Addresses (Devise)
- **What Was Built:** Customer authentication (`Customer` model via `devise` with `bcrypt` password hashing) and saved shipping address fields (`first_name`, `last_name`, `phone`, `street_address`, `city`, `postal_code`, and `province_id` foreign key to `provinces`).
- **How**
  1. Register a new account at `http://127.0.0.1:3000/customers/sign_up` (or sign in at `/customers/sign_in`) and show the saved profile/address under **Edit Profile**.
  2. Show `encrypted_password` and `province_id` in `db/schema.rb` or Rails console, and show the session remaining logged in across page reloads.

---

### 4. Feature 3.3.1 — Credit Card Payment Processing (Stripe Test Mode)
- **What Was Built:** Integrated the `stripe` gem (`config/initializers/stripe.rb` and `OrdersController`) with a Stripe Test-Mode Card Gateway (`GET /orders/:id/payment_cancel`), test card validation, automatic `paid` status updates (`GET /orders/:id/payment_success`), and `stripe_payment_id` storage on `orders`.
- **How to Demonstrate:**
  1. Add a product to the cart and click **Proceed to Checkout** (`GET /orders/new`)—show the customer's saved address and provincial GST/PST/HST taxes auto-filled.
  2. Submit the order to reach the Stripe Test-Mode Gateway and enter Stripe test card **`4242 4242 4242 4242`** (Expiry: `12/28`, CVC: `424`).
  3. Show the redirected Order Tax Invoice (`GET /orders/:id`) displaying the green **`STATUS: PAID`** badge and the saved **`Stripe Payment ID`** (`pi_test_...`).

---

### 6. Feature 5.1 — Git & GitHub Source Control
- **What Was Built:** Local Git repository connected to GitHub (`origin/master`) with 32+ descriptive commits spread across the project timeline and multiple feature branches merged into `master`.
- **How to Demonstrate:**
  1. Run these commands in the terminal during the marking session:
     ```bash
     git rev-list --count HEAD
     git log --oneline --graph --all -n 20
     git branch --merged master
     git status
     ```
  2. Show the synced `master` branch on GitHub.

## Final Marking Session — Step-by-Step Demonstration Guide

### 1. Feature 4.1.1 — W3C Valid HTML Markup (Demonstrate First)
- **What Was Built:** Added `<html lang="en">` to `app/views/layouts/application.html.erb`, enforced sequential semantic headings (`<h1>` -> `<h2>` -> `<h3>`) across all storefront views, created `app/views/pages/show.html.erb` for `/about` and `/contact`, and configured `W3cHtmlSanitizer` middleware (`app/middleware/w3c_html_sanitizer.rb`) to strip `autocomplete="off"` from hidden CSRF inputs.
- **How to Demonstrate:**
  1. Open the storefront pages in Chrome: `http://127.0.0.1:3000/`, `/products/103`, `/categories/1`, `/cart`, `/about`, `/contact`, and `/customers/sign_in`.
  2. Press **`Ctrl + U`** (View Page Source) -> **`Ctrl + A`** -> **`Ctrl + C`**.
  3. Open the **W3C Nu Html Checker** (`https://validator.w3.org/#validate_by_input`), paste the source code, and click **Check** to show **0 Errors**.

---

### 2. Feature 4.1.2, 4.1.6 & 4.1.7 — Consistent & Responsive Storefront Design
- **What Was Built:** Unified Bootstrap 5.3.3 layout (`application.html.erb`), shared partials (`shared/navbar`, `shared/breadcrumbs`, `shared/flash`), responsive product cards, and custom theme rules in `app/assets/stylesheets/application.css`.
- **How to Demonstrate:**
  1. Navigate across Home, Category, Product Detail, Cart, Checkout, Invoice, `/about`, and `/contact` to show consistent styling, cards, badges, and breadcrumbs.
  2. Open Chrome DevTools (**`F12`** -> Toggle Device Toolbar) to show the responsive collapsible navbar and mobile-friendly single-column layout.

---

### 3. Feature 3.1.4 & 3.1.5 — Customer Accounts & Saved Addresses (Devise)
- **What Was Built:** Customer authentication (`Customer` model via `devise` with `bcrypt` password hashing) and saved shipping address fields (`first_name`, `last_name`, `phone`, `street_address`, `city`, `postal_code`, and `province_id` foreign key to `provinces`).
- **How to Demonstrate:**
  1. Register a new account at `http://127.0.0.1:3000/customers/sign_up` (or sign in at `/customers/sign_in`) and show the saved profile/address under **Edit Profile**.
  2. Show `encrypted_password` and `province_id` in `db/schema.rb` or Rails console, and show the session remaining logged in across page reloads.

---

### 4. Feature 3.3.1 — Credit Card Payment Processing (Stripe Test Mode)
- **What Was Built:** Integrated the `stripe` gem (`config/initializers/stripe.rb` and `OrdersController`) with a Stripe Test-Mode Card Gateway (`GET /orders/:id/payment_cancel`), test card validation, automatic `paid` status updates (`GET /orders/:id/payment_success`), and `stripe_payment_id` storage on `orders`.
- **How to Demonstrate:**
  1. Add a product to the cart and click **Proceed to Checkout** (`GET /orders/new`)—show the customer's saved address and provincial GST/PST/HST taxes auto-filled.
  2. Submit the order to reach the Stripe Test-Mode Gateway and enter Stripe test card **`4242 4242 4242 4242`** (Expiry: `12/28`, CVC: `424`).
  3. Show the redirected Order Tax Invoice (`GET /orders/:id`) displaying the green **`STATUS: PAID`** badge and the saved **`Stripe Payment ID`** (`pi_test_...`).

---

### 5. Feature 3.2.2 — Order Status Management
- **What Was Built:** Order lifecycle statuses (`pending`, `paid`, `shipped`, `cancelled`) updated automatically upon Stripe payment confirmation and manageable manually via ActiveAdmin (`app/admin/orders.rb`).
- **How to Demonstrate:**
  1. Open `http://127.0.0.1:3000/admin/orders` to show the newly paid order with its `paid` badge and saved `stripe_payment_id`.
  2. Edit the order in ActiveAdmin, change its status from **`paid`** to **`shipped`**, and refresh `/my_orders` on the customer side to show the updated `SHIPPED` badge.

---

### 6. Feature 5.1 — Git & GitHub Source Control
- **What Was Built:** Local Git repository connected to GitHub (`origin/master`) with 32+ descriptive commits spread across the project timeline and multiple feature branches merged into `master`.
- **How to Demonstrate:**
  1. Run `git rev-list --count HEAD`, `git log --oneline --graph --all -n 20`, `git branch --merged master`, and `git status` in the terminal.
  2. Show the synced `master` branch on GitHub.
