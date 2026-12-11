# 🛍️ Online Retail Customer Segmentation (RFM): Who Are the Best Customers?

![Excel](https://img.shields.io/badge/Excel-Data%20Cleaning%20%26%20Pivots-217346?logo=microsoftexcel&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-SQLite%20%7C%20RFM%20Scoring-003B57?logo=sqlite&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Customer%20Dashboard-F2C811?logo=powerbi&logoColor=black)
![Dataset](https://img.shields.io/badge/Data-UCI%20Online%20Retail-1E9E8F)

A combined **Excel + SQL + Power BI** project that answers one business question: **who are the best customers of an online gift shop, and who is about to be lost?** Every customer is scored on **Recency, Frequency and Monetary** value (RFM) and placed into one of six segments.

![Dashboard](powerbi/Online_Retail_RFM_Dashboard.png)

---

## 🎯 Business Question

A UK-based online retailer sells giftware, mostly to wholesalers, across 37 countries. With 4,337 identifiable customers, marketing cannot treat everyone the same. This project finds:

- 👑 Which customers bring most of the revenue
- 🔁 How often and how recently each customer buys
- ⚠️ Which valuable customers have gone quiet and should be won back

---

## 🔑 Key Findings

| # | Finding | Evidence |
|---|---|---|
| 1 | **Champions drive the business** | 25.8% of customers (1,121) bring **67.7%** of revenue (£5.86M) |
| 2 | **Revenue is highly concentrated** | The top 20% of customers by spend bring **73.9%** of revenue |
| 3 | **A Champion is worth 3.5 Loyal Customers** | Average spend £5,231 against £1,498 |
| 4 | **Champions are active** | They last ordered about 12 days before the data ends and placed 10 orders on average |
| 5 | **£822K is at risk** | 659 At Risk customers (15.2%) have not ordered for about 150 days |
| 6 | **The UK dominates** | 81.5% of revenue; Netherlands, EIRE, Germany and France follow |
| 7 | **Sales peak before Christmas** | November 2011 was the best month at £1.16M (December 2011 is a partial month) |

**Recommendation:** reward Champions, run a win-back campaign for the 659 At Risk customers, and give New Customers a second-order incentive.

---

## 🧰 Tools and Workflow

The three tools are used in sequence, and the numbers match at every stage.

| Stage | Tool | What was done |
|---|---|---|
| 1️⃣ Clean and explore | **Microsoft Excel** | Power Query import, Revenue and Status columns, cleaning check, five PivotTables and a PivotChart |
| 2️⃣ Score and segment | **SQL (SQLite, DB Browser)** | 12 queries: Recency, Frequency, Monetary, `NTILE` scores, `CASE WHEN` segments |
| 3️⃣ Visualise | **Power BI Desktop** | One-page dashboard with KPIs, segment charts, RFM score map and top customers |

---

## 📦 Dataset

- **Source:** [Online Retail, UCI Machine Learning Repository](https://doi.org/10.24432/C5BW33)
- **Licence:** CC BY 4.0
- **Creator:** Daqing Chen, London South Bank University
- **Size:** 541,909 rows and 8 columns (`InvoiceNo, StockCode, Description, Quantity, InvoiceDate, UnitPrice, CustomerID, Country`)
- **Period:** 1 December 2010 to 9 December 2011, amounts in **GBP (£)**

> Chen, D. (2015). *Online Retail* [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5BW33

The raw file is not stored in this repository because of its size. Download it from the link above or from [Kaggle](https://www.kaggle.com/datasets/vijayuv/onlineretail).

---

## 🧹 Data Cleaning

Cleaning was first done in Excel (a `Status` column marks each row `Keep` or `Remove`) and then repeated in SQL with the same rules. Both give identical totals.

A row is **kept** only if:

1. `CustomerID` is present (135,080 rows removed, because RFM needs a customer)
2. `Quantity > 0` and `UnitPrice > 0` (returns, adjustments and bad debt removed)
3. `InvoiceNo` does not start with `C` (cancellation rows removed)
4. It is not one of two **fully cancelled giant orders** (invoice `541431` for 74,215 items and invoice `581483` for 80,995 items, each cancelled within minutes). Their cancellation rows were removed by rule 3, but the original orders would have stayed and added £245,653 of revenue that never happened, making two customers look like top buyers.

| | Rows | Revenue |
|---|---|---|
| Raw data | 541,909 | £9,747,747.93 |
| Removed | 144,027 | £1,081,993.23 |
| **Clean data** | **397,882** | **£8,665,754.70** |

Clean data covers **4,337 customers, 18,530 invoices and 37 countries**.

Notes:
- Exact duplicate rows were not removed, because identical lines can be genuine repeat items on one invoice.
- `POSTAGE` and `Manual` are service lines, not products. They stay in revenue but are not read as product demand.
- Dates were converted to ISO format (`YYYY-MM-DD HH:MM:SS`) for SQL.

---

## 📊 Stage 1: Excel

File: [`excel/Online_Retail_RFM.xlsb`](excel/Online_Retail_RFM.xlsb)

| Sheet | Purpose |
|---|---|
| `OnlineRetail` | Table with added `Revenue = Quantity x UnitPrice` and `Status` columns |
| `Cleaning_Check` | PivotTable proving Keep and Remove revenue add up to the raw total |
| `Monthly_Trend` | Monthly revenue with a PivotChart (Dec 2010 to Dec 2011) |
| `Country_Revenue` | Revenue by country, UK first |
| `Top_Customers` | Top 10 customers by revenue |
| `Top_Products` | Top 10 products by revenue |

```excel
Revenue: =D2*F2
Status:  =IF(AND(G2<>"",D2>0,F2>0,LEFT(A2,1)<>"C",A2<>"541431",A2<>"581483"),"Keep","Remove")
```

---

## 🗄️ Stage 2: SQL

Files: [`sql/queries.sql`](sql/queries.sql), [`sql/Query_Results.pdf`](sql/Query_Results.pdf) and screenshots in [`sql/images/`](sql/images/)

The cleaned data sits in one table, `sales`. Recency is measured from a snapshot date of **2011-12-10**, the day after the last order.

| # | Query | What it answers |
|---|---|---|
| 1 | Data overview | Rows, customers, invoices, countries, revenue |
| 2 | Monthly revenue trend | When does the shop sell most? |
| 3 | Top 10 countries | Where does revenue come from? |
| 4 | Top 10 customers | Who spends most? |
| 5 | Raw R, F, M per customer | Days since last order, number of orders, total spend |
| 6 | R, F, M scores 1 to 5 | `NTILE(5)` window functions |
| 7 | Customer segments | `CASE WHEN` on R and F scores |
| 8 | Segment summary | Customers, revenue and average spend per segment |
| 9 | Segment profile | Average recency, orders and spend |
| 10 | Revenue by spend fifth | How concentrated is revenue? |
| 11 | Segments in the top 3 countries | UK, Germany and France compared |
| 12 | Final table for Power BI | One row per customer, exported to `data/customer_segments.csv` |

### 🏷️ Segment rules

| Segment | R score | F score | Meaning |
|---|---|---|---|
| 👑 Champions | 4 to 5 | 4 to 5 | Buy often, recently, and spend most |
| 💚 Loyal Customers | 3 to 5 | 3 to 5 | Regular, good spenders |
| 🌱 New Customers | 4 to 5 | 1 to 2 | Recent but few orders |
| 🌤️ Potential Loyalists | 3 | 1 to 2 | Recent enough to grow |
| ⚠️ At Risk | 1 to 2 | 3 to 5 | Used to buy often, now quiet |
| 💤 Lost | 1 to 2 | 1 to 2 | Long gone, low activity |

(Rules are applied top to bottom. Scores are quintiles, so they are relative to this customer base. Ties are broken by `customer_id` to keep results repeatable.)

### 📈 Segment results

| Segment | Customers | % customers | Revenue | % revenue | Avg spend |
|---|---|---|---|---|---|
| Champions | 1,121 | 25.8% | £5,863,423 | 67.7% | £5,231 |
| Loyal Customers | 821 | 18.9% | £1,229,575 | 14.2% | £1,498 |
| At Risk | 659 | 15.2% | £822,090 | 9.5% | £1,247 |
| Lost | 1,077 | 24.8% | £448,721 | 5.2% | £417 |
| Potential Loyalists | 350 | 8.1% | £164,381 | 1.9% | £470 |
| New Customers | 309 | 7.1% | £137,565 | 1.6% | £445 |

```sql
SELECT customer_id,
       CAST(JULIANDAY('2011-12-10') - JULIANDAY(MAX(invoice_date)) AS INTEGER) AS recency_days,
       COUNT(DISTINCT invoice_no) AS frequency,
       ROUND(SUM(revenue), 2) AS monetary
FROM sales GROUP BY customer_id;
```

---

## 📉 Stage 3: Power BI

Files: [`powerbi/Online_Retail_RFM.pbix`](powerbi/Online_Retail_RFM.pbix), [`powerbi/Online_Retail_RFM.pdf`](powerbi/Online_Retail_RFM.pdf) and [`powerbi/Online_Retail_RFM_Dashboard.png`](powerbi/Online_Retail_RFM_Dashboard.png)

A one-page dashboard built on [`data/customer_segments.csv`](data/customer_segments.csv) (4,337 customers):

- **7 KPI cards:** customers, revenue, average spend, average orders, Champions, At Risk and average recency
- **Customers by segment** (donut) and **revenue by segment** (bar)
- **RFM score map:** a Recency by Frequency matrix, with the best customers in gold
- **Revenue share by spend score** and **top countries**
- **Top 8 customers** table
- **Slicers:** country, segment and recency score

### 🧮 DAX measures

```dax
Customers = DISTINCTCOUNT(customer_segments[customer_id])
Total Revenue = SUM(customer_segments[monetary])
Avg Spend = DIVIDE([Total Revenue], [Customers])
Avg Orders = AVERAGE(customer_segments[frequency])
Avg Recency = AVERAGE(customer_segments[recency_days])
Champions = CALCULATE([Customers], customer_segments[segment] = "Champions")
At Risk = CALCULATE([Customers], customer_segments[segment] = "At Risk")
Revenue % = DIVIDE([Total Revenue], CALCULATE([Total Revenue], ALL(customer_segments)))
```

---

## 🗂️ Repository Structure

```
excel-sql-powerbi-online-retail-rfm/
├── README.md
├── excel/
│   └── Online_Retail_RFM.xlsb
├── sql/
│   ├── queries.sql
│   ├── Query_Results.pdf
│   └── images/            (12 query screenshots)
├── data/
│   └── customer_segments.csv
└── powerbi/
    ├── Online_Retail_RFM.pbix
    ├── Online_Retail_RFM_Dashboard.pdf
    └── Online_Retail_RFM_Dashboard.png
```

## ▶️ How to Reproduce

1. Download the raw data from the UCI link above.
2. **Excel:** import with Data, From Text/CSV (File Origin 1252), add the `Revenue` and `Status` columns, keep `Status = Keep`.
3. **SQL:** load the kept rows into a `sales` table (`invoice_no, stock_code, description, quantity, invoice_date, unit_price, customer_id, country, revenue`) in SQLite, then run `sql/queries.sql` in order.
4. **Power BI:** open the `.pbix`, or load `data/customer_segments.csv` and add the measures above.

---

## ⚠️ Limitations

- The data covers one year, and December 2011 is a partial month (to 9 December).
- 135,080 rows (24.9%) have no `CustomerID` and could not be segmented.
- Many buyers are wholesalers, so spend per customer is higher than a typical shop's.
- There is no cost or margin data, so "best" means highest revenue, not highest profit.
- RFM scores are relative quintiles. They rank customers against each other and are not absolute targets.

---

## 👩‍💻 Author

**Imanathul Reyyan**
BSc Applied Data Analytics, University of Colombo

🔗 [LinkedIn](https://www.linkedin.com/in/imanathul-reyyan) · 🌐 [Portfolio](https://imanathulreyyan.github.io)

*Project 15 of 19 in my data analytics portfolio (Excel → SQL → Power BI → combined projects).*
