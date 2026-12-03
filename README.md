# HR Analytics: SQL Server, Python, Power BI

End-to-end analysis of an HR dataset: cleaning in SQL Server, exploratory analysis in Python, and an interactive two-page Power BI dashboard.

## Data
Source: [poorvisingh724-rgb/HR-analytics](https://github.com/poorvisingh724-rgb/HR-analytics) on GitHub, a modified version of the IBM HR Analytics dataset from Kaggle.

I used the raw file `Messy_HR_Dataset_Detailed.csv` (3,150 rows) and did the cleaning, analysis, and dashboard myself.

## What I did

### 1. SQL Server: data cleaning (`sql/hr_cleaning.sql`)
- Removed 150 duplicate records using `ROW_NUMBER` (3,150 to 3,000 rows)
- Fixed status conflicts: employees marked active but with an exit date and termination reason. I cleaned them and added a `StatusConflict` column to verify the result
- Converted the 'Unk' value to NULL so it is not counted as a termination type

### 2. Python: exploratory analysis (`python/HR_Datta.ipynb`)
- 387 employees left the company (12.9%)
- Highest attrition: Software Engineering (17.4%) and Production (15.9%)
- Production accounts for 322 of the 387 leavers (83%)
- Highest attrition by performance rating: PIP (19.4%)
- Survey scores (satisfaction, engagement, work-life balance) are similar for leavers and stayers

### 3. Power BI: dashboard (`powerbi/HR_Dashboard.pbix`)
- **Overview page:** hiring by year, attrition by department, average years of service, hire-year filter
- **Employee Profile page:** select an employee and compare them with their department and the company: scores, training cost, and work-life balance
- Comparisons use DAX that ignores the page filter to calculate department and company averages

## Dashboard
![Overview](images/overview.jpg)
![Employee Profile](images/profile.jpg)

## SQL and Python
![SQL](images/sql.png)
![Python](images/python.jpg)

## Tools
SQL Server, Python (pandas), Power BI, DAX

## Repository structure
```
sql/       cleaning script
python/    exploratory analysis notebook
powerbi/   dashboard file
data/      cleaned dataset
images/    screenshots
```
