# India E-Commerce Sales Dashboard (SQL Server + Power BI)

A complete project built on the full Kaggle **E-Commerce Data** dataset for an Indian online retailer. The downloaded source files and original ZIP are included in `data/` so the work is reproducible offline.

## Source data

[Kaggle: E-Commerce Data](https://www.kaggle.com/datasets/benroshan/ecommerce-data) describes the data as sales from an Indian e-commerce website. Its original author is unknown; treat the files as educational/sample data, not audited company records.

Included files in `data/source_files/`:

- `List of Orders.csv` — 560 raw rows, including blank rows; 500 usable unique order headers after cleanup.
- `Order Details.csv` — all 1,500 order-detail rows.
- `Sales target.csv` — all 36 month/category targets.
- `kaggle_ecommerce_data.zip` — original Kaggle download.

Fields:

- **List of Orders:** `Order ID`, `Order Date`, `CustomerName`, `State`, `City`
- **Order Details:** `Order ID`, `Amount`, `Profit`, `Quantity`, `Category`, `Sub-Category`
- **Sales target:** `Month of Order Date`, `Category`, `Target`

## SQL Server / SSMS

1. Open SSMS and create/select a practice database, for example `IndiaEcommerceSales`.
2. Open [`sql/01_build_clean_model.sql`](sql/01_build_clean_model.sql) and run it once to create the raw landing tables.
3. In Object Explorer, right-click the database and choose **Tasks → Import Flat File** (or **Import Data**) for each CSV under `data/source_files/`.
4. Load the columns into `dbo.RawOrders`, `dbo.RawOrderDetails`, and `dbo.RawSalesTarget`. Map the similarly named fields and retain the raw text values; the SQL views handle parsing. Do not import the ZIP itself.
5. Run the SQL file again to build the clean views and execute the quality checks and analysis queries.

The raw tables stay unchanged for audit. `vw_SalesPerformance` is at order-detail grain and joins to cleaned order headers. `vw_SalesTargets` is at month/category grain. Dates are parsed from the source's `dd-mm-yyyy` order-date format and `Apr-18` target-month format. The cleaning step standardizes whitespace/case and common city/state labels, drops blank/invalid headers, and preserves negative profits as valid business outcomes.

## Power BI Desktop

1. Choose **Get data → SQL Server**, select your SQL Server instance/database, and load `dbo.vw_SalesPerformance` and `dbo.vw_SalesTargets` in Import mode.
2. In Power Query, rename the imported tables `vw_SalesPerformance` to `SalesPerformance` and `vw_SalesTargets` to `SalesTargets`. Create the calculated tables `DimCategory`, `DimMonth`, and `Calendar` from [`powerbi/02_measures.dax`](powerbi/02_measures.dax). Add the measures there as well.
3. Create single-direction, one-to-many relationships:
   - `DimCategory[Category]` → `SalesPerformance[Category]`
   - `DimCategory[Category]` → `SalesTargets[Category]`
   - `DimMonth[MonthStart]` → `SalesPerformance[OrderMonth]`
   - `DimMonth[MonthStart]` → `SalesTargets[TargetMonth]`
   - `Calendar[Date]` → `SalesPerformance[OrderDate]`
4. Use **DimMonth** for monthly target charts and matrices. Use **Calendar** for daily date filtering and detail. Create no direct Calendar-to-target relationship.
5. Format sales/profit/target as INR (₹), margins and target attainment as percentages, and orders/units as whole numbers.

## Dashboard included

`India_Ecommerce_Sales_Dashboard.pbix` is the four-page Power BI report built from the cleaned import tables in `data/powerbi_import/`. The report uses the muted teal **Frontier** theme, opens on Executive Overview, and has report tabs connecting all pages:

- **Executive Overview** — monthly profit trend, category sales comparison, category slicer, total sales and total profit KPI cards.
- **Target Tracker** — monthly target trend, target totals by category, and a total target KPI card.
- **Profitability** — profit by sub-category, with loss-making sub-categories visible below zero.
- **Customer Orders** — customer-level sales, profit, and units table. Customer names are not unique IDs, so this page is directional rather than a reliable repeat-customer analysis.

## Findings and recommendation

The full source files reconcile to **₹431,502 sales**, **₹23,955 profit** (5.6% margin), **5,615 units**, **500 usable orders**, and **₹435,900 total targets**. Overall sales reached **99.0% of target**, but only **16 of 36 category-month targets** were met. Furniture produced ₹127,181 sales at a 1.8% margin. The Tables sub-category lost ₹4,011 on ₹22,614 sales; Electronic Games lost ₹1,236 on ₹39,168 sales.

**Recommendation:** Run a focused margin-recovery review on Tables first, then Electronic Games. Check pricing, promotional decisions, and fulfillment economics before changing broad category prices. Track profit and units together in a small test, while using the monthly target matrix to re-pace category goals. These files contain no cost or discount fields, so they show where profit is weak but cannot establish why.

## Project files

- [`sql/01_build_clean_model.sql`](sql/01_build_clean_model.sql) — SQL Server raw tables, cleaning views, validation counts, and analysis queries.
- [`powerbi/02_measures.dax`](powerbi/02_measures.dax) — DAX measures and model tables.
- [`India_Ecommerce_Sales_Dashboard.pbix`](India_Ecommerce_Sales_Dashboard.pbix) — interactive Power BI report.
- `data/powerbi_import/` — cleaned CSV tables loaded into the report.
- `data/source_files/` — extracted full source CSV files.
- `data/kaggle_ecommerce_data.zip` — original download.

