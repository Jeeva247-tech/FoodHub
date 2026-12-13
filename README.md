
# 🍔 FoodHub – Multi-Restaurant Food Ordering System

FoodHub is a full-stack web application that allows customers to explore restaurants, browse food menus, manage shopping carts, place orders, track order status, and submit ratings and reviews.

The application also includes a Super Admin portal for managing restaurants, customers, orders, and account settings.

FoodHub is developed using Core Java, JDBC, Jakarta Servlets, JSP, and MySQL, following the DAO design pattern without Maven.

## 🚀 Features

### 👤 Customer Module

#### User Management

- User registration and login
- BCrypt password hashing
- Session-based authentication
- Secure logout
- View and edit customer profile
- Change account password

#### Restaurant and Menu Management

- Browse 10 sample restaurants
- Explore 100 sample food items
- Search restaurants
- Filter restaurants by food category
- Restaurant-specific menus
- Search and filter food items
- View restaurant ratings and reviews

#### Shopping Cart

- Add food items to cart
- Maintain separate carts for multiple restaurants
- Increase and decrease item quantity
- Remove cart items
- View restaurant-specific cart details
- Automatic price calculation
- Persistent database-backed shopping carts

#### Order Management

- Checkout with delivery details
- Cash on Delivery payment
- Automatic order total and delivery fee calculation
- Restaurant-specific order placement
- Order confirmation
- Order history
- Detailed order information
- Order status tracking
- Cancel eligible orders
- Reorder items from delivered orders

#### Ratings and Reviews

- Rate restaurants after order delivery
- Submit customer reviews
- View restaurant average ratings
- View customer feedback
- Prevent duplicate reviews for the same order

### 🛡️ Super Admin Module

#### Admin Dashboard

- Total restaurant count
- Total customer count
- Total order count
- Active order statistics
- Delivered and cancelled order statistics
- Completed order value
- Weekly order activity
- Order status visualization
- Recent orders

#### Restaurant Management

- View all restaurants
- Search restaurants
- Add new restaurants
- Edit restaurant information
- Activate and deactivate restaurants
- View restaurant statistics

#### Customer Management

- View registered customers
- Search customers by name, email, or phone number
- View customer profile information
- View customer order history
- View delivered and cancelled order statistics

#### Order Management

- View all customer orders
- Search orders
- Filter orders by status
- View detailed order information
- View customer and restaurant information
- Update order status
- Cancel eligible orders
- Synchronize order status with customer order tracking

#### Admin Settings

- View admin account information
- Update admin profile
- Change admin password
- Current password verification
- Role-based access control
- Secure admin logout

## 🔄 Order Lifecycle

```text
PLACED
   ↓
CONFIRMED
   ↓
PREPARING
   ↓
OUT_FOR_DELIVERY
   ↓
DELIVERED
```

Eligible orders can be cancelled during the initial order stages.

Customers can view the latest order status through the order tracking page.

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Core Java | Backend programming |
| JDBC | Database connectivity |
| Jakarta Servlets | Request and response handling |
| JSP | Dynamic web pages |
| HTML5 | Web page structure |
| CSS3 | Responsive user interface |
| JavaScript | Customer-side UI interactions |
| MySQL 8 | Relational database management |
| Apache Tomcat 10.1 | Application server |
| BCrypt | Password hashing |
| Git and GitHub | Version control |
| VS Code | Development environment |

The project uses manually managed JAR dependencies without Maven or Spring Boot.

## 🏗️ Application Architecture

FoodHub follows a layered architecture using the DAO design pattern.

```text
Customer / Super Admin Browser
               ↓
       HTML / CSS / JSP
               ↓
       Jakarta Servlets
               ↓
         DAO Interfaces
               ↓
      DAO Implementations
               ↓
              JDBC
               ↓
         MySQL Database
```

Servlet filters provide access control for protected admin routes.

### Architecture Responsibilities

| Layer | Responsibility |
|---|---|
| Presentation Layer | JSP, HTML, CSS and JavaScript |
| Controller Layer | Servlets and request processing |
| Model Layer | Java objects representing application data |
| DAO Layer | Database operation interfaces |
| DAO Implementation Layer | SQL queries and JDBC operations |
| Filter Layer | Admin authentication and authorization |
| Database Layer | Persistent application data |

## 📁 Project Structure

```text
FoodHub/
│
├── src/
│   ├── db/
│   ├── model/
│   ├── dao/
│   ├── daoImpl/
│   ├── filter/
│   └── servlet/
│       └── admin/
│
├── WebContent/
│   ├── css/
│   │   └── admin/
│   ├── js/
│   ├── images/
│   ├── WEB-INF/
│   │   ├── admin/
│   │   │   ├── includes/
│   │   │   └── Admin JSP pages
│   │   ├── classes/
│   │   └── lib/
│   └── Customer JSP pages
│
├── lib/
│   └── servlet-api.jar
│
├── database/
│   ├── foodhub_db.sql
│   └── sample_data.sql
│
├── screenshots/
├── .gitignore
└── README.md
```

The `classes` directory contains generated Java class files and is excluded from version control.

## 🗄️ Database Design

Database name: `foodhub_db`

The application uses eight relational database tables.

| Table | Description |
|---|---|
| users | Customer and admin account information |
| restaurants | Restaurant details and availability status |
| menu | Restaurant food items, categories and prices |
| cart | Restaurant-specific customer shopping carts |
| cart_items | Food items and quantities in shopping carts |
| orders | Customer orders, delivery and payment information |
| order_items | Individual food items associated with orders |
| reviews | Customer ratings and restaurant reviews |

### Database Relationships

- One user can have multiple shopping carts.
- One user can place multiple orders.
- One restaurant can contain multiple menu items.
- One restaurant can receive multiple orders.
- One cart can contain multiple cart items.
- One order can contain multiple order items.
- One restaurant can receive multiple reviews.
- Each order can have a maximum of one review.

### Database Features

- Primary and foreign key relationships
- Unique constraints
- Relational database normalization
- ENUM-based account roles and order statuses
- Transaction-based order placement
- PreparedStatement queries
- Persistent shopping cart management

## 🔐 Security Features

- BCrypt password hashing
- PreparedStatement for parameterized SQL queries
- Session-based authentication
- Role-based authorization
- Admin authentication filter
- Session timeout
- Session regeneration after login
- CSRF protection for selected state-changing operations
- Server-side input validation
- Customer-specific cart and order access validation
- Current password verification for sensitive admin operations
- Protected admin JSP pages inside WEB-INF
- External database credential configuration
- Password confirmation during password changes

## 👥 User Roles

| Role | Implementation Status |
|---|---|
| CUSTOMER | Implemented |
| SUPER_ADMIN | Implemented |
| RESTAURANT_ADMIN | Reserved for future development |
| DELIVERY_PARTNER | Reserved for future development |

## ⚙️ Installation and Setup

### Prerequisites

- Java JDK 17 or later
- MySQL Server 8
- Apache Tomcat 10.1
- VS Code
- MySQL Connector/J
- jBCrypt library
- Jakarta Servlet API 6.0

### Step 1: Download the project

Clone or download this GitHub repository and open the FoodHub folder in VS Code.

### Step 2: Configure MySQL

Open MySQL Workbench and import the following SQL files in order:

1. `database/foodhub_db.sql`
2. `database/sample_data.sql`

The database schema file creates and selects the `foodhub_db` database.

The sample data file provides demonstration restaurant and menu information.

**Important:** The schema file may contain DROP TABLE statements. Import it into a fresh development database and back up any existing data before running it.

### Step 3: Configure database credentials

Create a file named `db.properties` in your operating system user home directory.

```properties
db.url=jdbc:mysql://localhost:3306/foodhub_db
db.user=YOUR_MYSQL_USERNAME
db.password=YOUR_MYSQL_PASSWORD
```

Replace the placeholder values with your local MySQL credentials.

On Windows, the file should be located at:

```text
C:\Users\YOUR_USERNAME\db.properties
```

Use a dedicated database account with appropriate permissions where possible.

Do not commit database credentials to GitHub.

### Step 4: Configure dependencies

Ensure that the required MySQL Connector/J and jBCrypt JAR files are available inside:

```text
WebContent/WEB-INF/lib/
```

Ensure that the Jakarta Servlet API JAR is available inside:

```text
lib/servlet-api.jar
```

Apache Tomcat provides the Servlet API at runtime.

### Step 5: Compile Java files

Open Windows PowerShell from the project root.

Create the output directory:

```powershell
New-Item -ItemType Directory -Force -Path "WebContent/WEB-INF/classes"
```

Collect all Java source files recursively:

```powershell
$files = Get-ChildItem -Path src -Recurse -Filter *.java -File |
    Select-Object -ExpandProperty FullName
```

Compile the Java source files:

```powershell
javac -cp "lib/servlet-api.jar;WebContent/WEB-INF/lib/*" -d "WebContent/WEB-INF/classes" $files
```

This command compiles all models, DAO classes, servlets, admin servlets, filters, and database connection classes.

### Step 6: Run the application

- Configure Apache Tomcat 10.1 in VS Code.
- Add the WebContent folder as an exploded deployment.
- Publish the application.
- Start the Tomcat server.

Open the application:

```text
http://localhost:8080/WebContent/login.jsp
```

The URL may vary depending on the configured port and application context path.

### Step 7: Create a Customer Account

- Open the registration page.
- Enter your name, email, phone number, and password.
- Register your account.
- Login using your registered credentials.

### Step 8: Configure a Super Admin Account

For local development, register a separate account using the application registration page.

Open MySQL Workbench and execute:

```sql
USE foodhub_db;

UPDATE users
SET role = 'SUPER_ADMIN'
WHERE email = 'YOUR_REGISTERED_ADMIN_EMAIL';
```

Replace the placeholder email with the email address of your dedicated local admin account.

Log out and log in again using the registered admin credentials.

The application redirects the Super Admin to:

```text
http://localhost:8080/WebContent/admin/dashboard
```

No default admin password or actual account credentials are included in the repository.

Admin role assignment must only be performed by an authorized database administrator.


## 📸 Project Screenshots

### 👤 Customer Module

#### 1. Login Page
![Login Page](screenshots/login.png)

#### 2. Registration Page
![Registration Page](screenshots/register.png)

#### 3. Restaurant Homepage
![Restaurant Homepage](screenshots/home.png)

#### 4. Food Menu
![Food Menu](screenshots/menu.png)

#### 5. My Carts
![My Carts](screenshots/card.png)

#### 6. Cart Details
![Cart Details](screenshots/cartDetails.png)

#### 7. Checkout Page
![Checkout Page](screenshots/chechOut.png)

#### 8. Order Confirmation
![Order Confirmation](screenshots/orderConform.png)

#### 9. My Orders
![My Orders](screenshots/myOrder.png)

#### 10. Order Details
![Order Details](screenshots/orderDetails.png)

#### 11. Order Tracking
![Order Tracking](screenshots/trackOrder.png)

#### 12. Customer Profile
![Customer Profile](screenshots/profile.png)

#### 13. Edit Profile
![Edit Profile](screenshots/editProfile.png)

#### 14. Change Password
![Change Password](screenshots/changePassword.png)

#### 15. Rate and Review
![Rate and Review](screenshots/review.png)

#### 16. Restaurant Reviews
![Restaurant Reviews](screenshots/restaurantReviews.png)

---

### 🛡️ Super Admin Module

#### 1. Admin Dashboard
![Admin Dashboard](screenshots/adminDashboard.png)

#### 2. Restaurant Management
![Restaurant Management](screenshots/adminRestaurants.png)

#### 3. Add Restaurant
![Add Restaurant](screenshots/addRestaurant.png)

#### 4. Edit Restaurant
![Edit Restaurant](screenshots/editRestaurant.png)

#### 5. Customer Management
![Customer Management](screenshots/adminCustomers.png)

#### 6. Customer Details
![Customer Details](screenshots/customerDetails.png)

#### 7. Order Management
![Order Management](screenshots/adminOrders.png)

#### 8. Admin Order Details
![Admin Order Details](screenshots/adminOrderDetails.png)

#### 9. Admin Settings
![Admin Settings](screenshots/adminSettings.png)

---


### Super Admin Module

Admin screenshots will be added for:

- Admin Dashboard
- Restaurant Management
- Add Restaurant
- Edit Restaurant
- Customer Management
- Customer Details
- Order Management
- Order Details
- Admin Settings

## 🧪 Application Testing

The following workflows have been manually tested during development:

- Customer registration and login
- Restaurant and menu browsing
- Shopping cart management
- Checkout and order placement
- Order history and tracking
- Customer profile management
- Ratings and reviews
- Reorder functionality
- Password changes
- Super Admin authentication
- Restaurant management
- Customer management
- Admin order status management
- Admin profile and password updates

Additional automated testing and fresh database installation testing are planned.

## 🔮 Future Enhancements

- Restaurant Admin Dashboard
- Delivery Partner Dashboard
- Restaurant menu management portal
- Online payment gateway integration
- Live GPS delivery tracking
- Forgot password with email OTP verification
- Favourite restaurants and food items
- Email and order notifications
- Advanced sales reports and analytics
- Pagination for large datasets
- Complete CSRF protection for state-changing operations
- Additional inactive restaurant checkout validation
- Automated unit and integration testing
- Production deployment and security improvements

## 📚 Learning Outcomes

Through this project, I gained practical experience in:

- Core Java and Object-Oriented Programming
- Full-stack web application development
- JDBC database operations
- Servlet and JSP integration
- DAO design pattern
- Layered application architecture
- Session management
- Role-based authentication and authorization
- Servlet filters
- MySQL relational database design
- Database transaction management
- Exception handling
- Password hashing and application security
- Responsive web design
- Apache Tomcat deployment
- Application debugging and manual testing
- Git and GitHub version control

## 👨‍💻 Developer

**Jeeva N**

Java Full Stack Developer | Computer Science and Design

Skills: Java, JDBC, Servlets, JSP, MySQL, HTML, CSS, JavaScript, Spring Boot, Git and GitHub.

## 📌 Project Status

FoodHub is an educational full-stack portfolio project demonstrating Java web development, relational database integration, customer workflows, and administrative management.

The Customer and Super Admin modules have been implemented and manually tested during development.

The application currently supports Cash on Delivery and status-based order tracking. Online payments and live GPS tracking are not implemented.

The project is not intended for production deployment without additional testing, security improvements, and deployment configuration.

Restaurant and menu information is used for demonstration purposes. FoodHub is not affiliated with the listed restaurants.

---

⭐ If you find this project useful, consider starring the repository.
