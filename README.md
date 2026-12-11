# 🚆 Railway Data Analysis Project

## 📌 Project Overview
This project focuses on analyzing railway transportation data to gain insights into ticket sales, revenue performance, journey status, delays, cancellations, and customer refund requests.

The project combines **Python, SQL, and Power BI** to perform data cleaning, data analysis, database management, and business intelligence reporting.

## 🎯 Project Objectives
- Analyze railway ticket sales and revenue.
- Monitor journey performance and punctuality.
- Identify the main reasons behind train delays.
- Analyze cancelled journeys and refund requests.
- Explore popular routes and departure stations.
- Understand customer purchasing behavior.
- Identify trends in ticket prices and booking patterns.

## 🛠️ Tools & Technologies

| Tool | Purpose |
|---|---|
| Python | Data cleaning and Exploratory Data Analysis |
| Pandas & NumPy | Data manipulation and processing |
| Matplotlib & Seaborn | Data visualization |
| PostgreSQL | Database design, data transformation, and SQL analysis |
| Power BI | Interactive dashboards and business intelligence |
| Jupyter Notebook | Data analysis environment |

## 📂 Project Files

- `python.ipynb` – Data cleaning, preprocessing, feature engineering, and exploratory data analysis.
- `sql.sql` – Database creation, staging tables, stored procedures, analytical views, indexes, and SQL queries.
- `Power bi .pbix` – Power BI dashboard for interactive data visualization.
- `railway.csv` – Source dataset required to run the Python notebook and load the SQL staging table.

## 🧹 Data Cleaning & Preparation

Using Python, the project includes:

- Inspecting dataset structure and data types.
- Identifying missing values and duplicate records.
- Standardizing column names.
- Converting date and time columns into appropriate formats.
- Handling missing values.
- Cleaning and validating ticket prices.
- Creating additional analytical features.
- Calculating journey delay duration.
- Exporting the cleaned dataset.

## 🗄️ SQL Analysis

PostgreSQL was used to build a structured database with staging and relational tables.

Key implementations include:
- Database schema design.
- Data loading using a stored procedure.
- Primary keys and foreign key constraints.
- Data validation and quality checks.
- Indexing for query performance.
- Creating analytical views.

### Key Analytical Areas
- Overall business KPIs.
- Monthly ticket sales and revenue.
- Sales by payment method and purchase channel.
- Ticket class and ticket type analysis.
- Railway route performance.
- Journey punctuality and delays.
- Delay reasons analysis.
- Refund requests analysis.
- Booking lead-time analysis.
- Journey trends by weekday and departure hour.

## 📊 Key Performance Indicators (KPIs)

The project analyzes the following metrics:

- Total Transactions
- Total Ticket Revenue
- Average Ticket Price
- On-Time Journey Percentage
- Delayed Journey Percentage
- Cancelled Journey Percentage
- Total Refund Requests
- Average Delay Duration

## 📈 Exploratory Data Analysis

The Python analysis explores:

- Journey status distribution.
- Daily and monthly transaction trends.
- Monthly ticket revenue.
- Top departure stations.
- Most popular railway routes.
- Ticket class and ticket type performance.
- Payment methods and purchase channels.
- Delay reasons and refund requests.
- Transactions by weekday and departure hour.
- Ticket price distribution and outliers.
- Delay duration distribution.
- Monthly journey status trends.

## 💡 Business Value

This project helps transform raw railway transaction data into meaningful business insights that can support:

- Improving railway service reliability.
- Understanding operational performance.
- Monitoring revenue and ticket sales.
- Identifying common causes of delays.
- Understanding refund patterns.
- Supporting data-driven business decisions.

## ⚙️ How to Run the Project

### 1. Clone the Repository

```bash
git clone https://github.com/Khaledtarek2004/Railway.git```

### 2. Install Python Libraries

```bash
pip install pandas numpy matplotlib seaborn jupyter
```

### 3. Run the Python Notebook

Open `python.ipynb` using Jupyter Notebook and make sure `railway.csv` is in the appropriate working directory.

### 4. Run the SQL Script

- Create a PostgreSQL database.
- Execute `sql.sql`.
- Import `railway.csv` into the staging table `railway.stg_railway_csv`.
- Run the stored procedure and analytical queries.

### 5. Open the Power BI Dashboard

Open the `.pbix` file using Microsoft Power BI Desktop.

## 👨‍💻 Author

**Khaledtarek2004**

Data Analyst | Python | SQL | Power BI

---

⭐ If you find this project interesting, feel free to star the repository!
