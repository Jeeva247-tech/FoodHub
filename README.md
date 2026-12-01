# 🍔 FoodHub – Multi-Restaurant Food Ordering System

FoodHub is a full-stack web application that allows customers to explore restaurants, browse food menus, manage shopping carts, place orders and track their order status.

The application is developed using Core Java, JDBC, Jakarta Servlets, JSP and MySQL, following the DAO design pattern without Maven.

## 🚀 Features

### User Management
- User registration and login
- BCrypt password hashing
- Session-based authentication
- Secure logout
- View and edit customer profile

### Restaurant and Menu
- Browse 10 restaurants
- Explore 100 food items
- Search food items
- Filter food by category
- Restaurant-specific menus

### Shopping Cart
- Add food items to cart
- Add items from multiple restaurants
- Increase and decrease quantity
- Remove cart items
- Automatic price calculation

### Order Management
- Checkout with delivery details
- Cash on Delivery
- Automatic order total calculation
- Separate orders for each restaurant
- Order confirmation
- Order history
- Order details
- Order status tracking
- Cancel eligible orders

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Core Java 17 | Backend programming |
| JDBC | Database connectivity |
| Jakarta Servlets | Request and response handling |
| JSP | Dynamic web pages |
| HTML5 | Web page structure |
| CSS3 | Styling and responsive design |
| JavaScript | Frontend interactions |
| MySQL | Database management |
| Apache Tomcat 10.1 | Application server |
| BCrypt | Password hashing |
| Git and GitHub | Version control |
| VS Code | Development environment |

## 🏗️ Application Architecture

The project follows a layered architecture using the DAO design pattern.

```text
Customer Browser
       ↓
HTML / CSS / JavaScript / JSP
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

## 📁 Project Structure

```text
FoodHub/
├── src/
│   ├── db/
│   ├── model/
│   ├── dao/
│   ├── daoImpl/
│   ├── servlet/
│   └── util/
├── WebContent/
│   ├── css/
│   ├── js/
│   ├── images/
│   ├── WEB-INF/
│   │   └── lib/
│   └── JSP pages
├── lib/
├── database/
│   ├── foodhub_db.sql
│   └── sample_data.sql
├── .gitignore
└── README.md
```

## 🗄️ Database Design

Database name: `foodhub_db`

| Table | Description |
|---|---|
| users | Customer account information |
| restaurants | Restaurant information |
| menu | Food items and prices |
| cart | Customer shopping carts |
| cart_items | Items added to carts |
| orders | Customer order information |
| order_items | Individual ordered items |

## 🔐 Security Features

- BCrypt password hashing
- PreparedStatement for parameterized SQL queries
- Session-based authentication
- Session timeout
- Session regeneration after login
- CSRF protection for logout and profile editing
- Server-side input validation
- External database credential configuration
- Customer-specific order access validation

## ⚙️ Installation and Setup

### Prerequisites

- Java JDK 17
- MySQL Server 8
- Apache Tomcat 10.1
- VS Code
- MySQL Connector/J
- jBCrypt library
- Jakarta Servlet API

### Step 1: Download the project

Clone or download this GitHub repository and open the FoodHub folder in VS Code.

### Step 2: Configure MySQL

Create the database:

```sql
CREATE DATABASE IF NOT EXISTS foodhub_db;
USE foodhub_db;
```

Import the following SQL files in order:

1. `database/foodhub_db.sql`
2. `database/sample_data.sql`

### Step 3: Configure database credentials

Create a file named `db.properties` in your operating system user home directory.

```properties
db.url=jdbc:mysql://localhost:3306/foodhub_db
db.user=YOUR_MYSQL_USERNAME
db.password=YOUR_MYSQL_PASSWORD
```

Replace the placeholder values with your local MySQL credentials.

Do not commit this file to GitHub.

### Step 4: Configure dependencies

Place the required MySQL Connector/J and jBCrypt JAR files inside:

```text
WebContent/WEB-INF/lib/
```

Place the Jakarta Servlet API JAR inside:

```text
lib/servlet-api.jar
```

### Step 5: Compile Java files

Create the `WebContent/WEB-INF/classes` directory if it does not exist.

Run the following command from the project root using Windows PowerShell:

```powershell
javac -cp "lib/servlet-api.jar;WebContent/WEB-INF/lib/*" -d "WebContent/WEB-INF/classes" src/db/*.java src/model/*.java src/dao/*.java src/daoImpl/*.java src/util/*.java src/servlet/*.java
```

### Step 6: Run the application

- Configure Apache Tomcat 10.1 in VS Code.
- Add the WebContent folder as an exploded deployment.
- Publish the application.
- Start the Tomcat server.

Open the application:

```text
http://localhost:8080/WebContent/login.jsp
```

## 📸 Project Screenshots

Application screenshots will be added to demonstrate:

- Login and Registration
- Restaurant Homepage
- Food Menu
- Shopping Cart
- Checkout
- Order Confirmation
- My Orders
- Order Tracking
- Customer Profile

## 🔮 Future Enhancements

- Restaurant Admin Dashboard
- Online payment integration
- Live GPS delivery tracking
- Change password and forgot password
- Restaurant ratings and reviews
- CSRF protection for all state-changing operations
- Additional automated testing and security improvements

## 📚 Learning Outcomes

Through this project, I gained practical experience in:

- Core Java and Object-Oriented Programming
- Full-stack web application development
- JDBC database operations
- Servlet and JSP integration
- DAO design pattern
- Session management
- MySQL relational database design
- Database transaction management
- Authentication and application security
- Git and GitHub version control

## 👨‍💻 Developer

**Jeeva N**

Java Full Stack Developer | Computer Science and Design

## 📌 Project Status

FoodHub is an educational full-stack portfolio project demonstrating Java web development and database integration. It is not intended for production deployment without additional testing and security improvements.

Restaurant and menu information is used for demonstration purposes. FoodHub is not affiliated with the listed restaurants.

⭐ If you find this project useful, consider starring the repository.


## 📸 Project Screenshots

### 1. Login Page
![Login Page](screenshots/login.png)

### 2. Registration Page
![Registration Page](screenshots/register.png)

### 3. Restaurant Homepage
![Restaurant Homepage](screenshots/home.png)

### 4. Food Menu
![Food Menu](screenshots/menu.png)

### 5. Shopping Cart
![Shopping Cart](screenshots/cart.png)

### 6. Checkout Page
![Checkout Page](screenshots/checkout.png)

### 7. Order Confirmation
![Order Confirmation](screenshots/order-success.png)

### 8. My Orders
![My Orders](screenshots/my-orders.png)

### 9. Order Details
![Order Details](screenshots/order-details.png)

### 10. Order Tracking
![Order Tracking](screenshots/tracking.png)

### 11. Customer Profile
![Customer Profile](screenshots/profile.png)
