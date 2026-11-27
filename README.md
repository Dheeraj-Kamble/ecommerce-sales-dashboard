# India E-Commerce Sales Dashboard

**SQL Server · T-SQL · Power BI · DAX**

An end-to-end analysis of Indian e-commerce sales and targets using the [Kaggle E-Commerce Data](https://www.kaggle.com/datasets/benroshan/ecommerce-data) sample. Clean the source in SQL, explore performance across four connected report pages, and use the findings to guide a focused margin review.

![Dashboard preview](LinkedIn_Dashboard_Preview.png)

## At a glance

| Sales | Profit | Profit margin | Target attainment | Target hits |
|---:|---:|---:|---:|---:|
| ₹431,502 | ₹23,955 | 5.55% | 98.99% | 16 / 36 category-months |

## The report

Open [India_Ecommerce_Sales_Dashboard.pbix](India_Ecommerce_Sales_Dashboard.pbix) in Power BI Desktop. The muted teal **Frontier** theme and report page tabs connect the four views.

| Page | What it answers |
|---|---|
| **Executive Overview** | How are sales and profit trending, and which categories contribute most? |
| **Target Tracker** | Which category-month targets are being met? |
| **Profitability** | Which sub-categories are losing money? |
| **Customer Orders** | How do recorded order values and units vary by customer name? |

## Business recommendation

Start a margin-recovery review with **Tables** (−₹4,011 profit), then **Electronic Games** (−₹1,236). Check pricing, promotions, and fulfillment economics; run a limited test and track profit alongside units before making broad price changes.

These results identify where to investigate. The source does not include unit costs or discounts, so it cannot establish why those items lost money. Customer names are not unique IDs, so the customer page is descriptive rather than a reliable repeat-customer analysis.

## How it was built

1. Land the three source CSVs in SQL Server raw tables.
2. Clean order headers and dates, standardize text fields, preserve valid negative profit, and validate row counts and joins in T-SQL.
3. Use the cleaned model and CSVs to build the Power BI report and measures.
4. Compare sales with monthly category targets and turn the findings into a testable recommendation.

## Explore the files

- [Power BI report](India_Ecommerce_Sales_Dashboard.pbix)
- [SQL Server cleaning and analysis](sql/01_build_clean_model.sql)
- [DAX measures and model tables](powerbi/02_measures.dax)
- [Full findings and limitations](analysis_summary.md)
- [Cleaned Power BI tables](data/powerbi_import/)
- [Original source files](data/source_files/)
- [Kaggle source archive](data/kaggle_ecommerce_data.zip)
- [LinkedIn preview image](LinkedIn_Dashboard_Preview.png)
- [LinkedIn post draft](LinkedIn_Post_Draft.md)

## Reproduce the SQL analysis

1. In SQL Server Management Studio, create or select a practice database, such as `IndiaEcommerceSales`.
2. Run [`sql/01_build_clean_model.sql`](sql/01_build_clean_model.sql) once to create the raw landing tables.
3. Import the three CSV files from `data/source_files/` into `dbo.RawOrders`, `dbo.RawOrderDetails`, and `dbo.RawSalesTarget`. Keep the raw values as text where needed; the views handle parsing.
4. Run the SQL script again to build the cleaned views and run the validation and analysis queries.
5. Open the PBIX in Power BI Desktop to explore the finished four-page report.

## Data notes

The Kaggle dataset is an educational/sample extract, not audited company data. It contains 500 usable order headers, 1,500 order-detail rows, and 36 monthly category targets. The project preserves the raw files so the cleaning steps are reproducible.

---

**Recommendation in one line:** investigate Tables first, then test a narrow margin-recovery change while monitoring both profit and units.