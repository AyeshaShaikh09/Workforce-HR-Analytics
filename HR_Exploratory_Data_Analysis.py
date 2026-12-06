import pandas as pd
from tkinter import Tk, filedialog

# Select cleaned dataset
root = Tk()
root.withdraw()

file_path = filedialog.askopenfilename(
    title="Select Cleaned HR Dataset",
    filetypes=[("CSV Files", "*.csv")]
)

df = pd.read_csv(r"C:\Users\Ayesha\Downloads\AI_Data_Analyst_Portfolio_Starter_Pack\AI_Data_Analyst_Portfolio_Starter_Pack\HR_Employees_Cleaned.csv")

# Convert date column
df["Joining_Date"] = pd.to_datetime(df["Joining_Date"])

print("\n===== HR DATASET OVERVIEW =====")
print("Total Employees:", len(df))
print("Departments:", df["Department"].nunique())
print("Business Units:", df["Business_Unit"].nunique())
print("Job Levels:", df["Job_Level"].nunique())

# 1. Department-wise employee count
print("\n===== EMPLOYEES BY DEPARTMENT =====")
print(df["Department"].value_counts())

# 2. Average salary by department
print("\n===== AVERAGE SALARY BY DEPARTMENT =====")
print(
    df.groupby("Department")["Monthly_Salary_INR"]
    .mean()
    .round(2)
    .sort_values(ascending=False)
)

# 3. Attrition rate by department
print("\n===== ATTRITION RATE BY DEPARTMENT =====")
print(
    (df.groupby("Department")["Attrition_Flag"]
    .mean() * 100).round(2).sort_values(ascending=False)
)

# 4. Average performance by job level
print("\n===== PERFORMANCE BY JOB LEVEL =====")
print(
    df.groupby("Job_Level")["Performance_Rating"]
    .mean().round(2).sort_values(ascending=False)
)

# 5. Average overtime by attrition status
print("\n===== OVERTIME AND ATTRITION =====")
print(
    df.groupby("Attrition_Flag")["Overtime_Hours_Month"]
    .mean().round(2)
)

# 6. Satisfaction by attrition status
print("\n===== SATISFACTION AND ATTRITION =====")
print(
    df.groupby("Attrition_Flag")["Satisfaction_Score"]
    .mean().round(2)
)

print("Loaded File:", df.shape)
print("Total Employees:", len(df))
print("Duplicate IDs:", df["Employee_ID"].duplicated().sum())

print("\n===== EDA COMPLETED =====")

import matplotlib.pyplot as plt
import os

# Create charts folder
output_folder = os.path.join(
    os.path.dirname(file_path),
    "Python_Charts"
)

os.makedirs(output_folder, exist_ok=True)

# CHART 1: Employee Distribution
employee_count = df["Department"].value_counts()

plt.figure(figsize=(9, 5))
employee_count.plot(kind="bar")
plt.title("Employee Distribution by Department")
plt.xlabel("Department")
plt.ylabel("Number of Employees")
plt.xticks(rotation=45)
plt.tight_layout()
plt.savefig(os.path.join(output_folder, "01_employee_distribution.png"))
plt.show()


# CHART 2: Average Salary
avg_salary = df.groupby("Department")[
    "Monthly_Salary_INR"
].mean().sort_values(ascending=False)

plt.figure(figsize=(9, 5))
avg_salary.plot(kind="bar")
plt.title("Average Monthly Salary by Department")
plt.xlabel("Department")
plt.ylabel("Average Salary (INR)")
plt.xticks(rotation=45)
plt.tight_layout()
plt.savefig(os.path.join(output_folder, "02_average_salary.png"))
plt.show()


# CHART 3: Attrition Rate
attrition_rate = (
    df.groupby("Department")["Attrition_Flag"].mean() * 100
).sort_values(ascending=False)

plt.figure(figsize=(9, 5))
attrition_rate.plot(kind="bar")
plt.title("Employee Attrition Rate by Department")
plt.xlabel("Department")
plt.ylabel("Attrition Rate (%)")
plt.xticks(rotation=45)
plt.tight_layout()
plt.savefig(os.path.join(output_folder, "03_attrition_rate.png"))
plt.show()


# CHART 4: Overtime Comparison
overtime = df.groupby("Attrition_Flag")[
    "Overtime_Hours_Month"
].mean()

overtime.index = ["Stayed", "Left"]

plt.figure(figsize=(7, 5))
overtime.plot(kind="bar")
plt.title("Average Overtime: Stayed vs Left")
plt.xlabel("Employee Status")
plt.ylabel("Average Overtime Hours")
plt.xticks(rotation=0)
plt.tight_layout()
plt.savefig(os.path.join(output_folder, "04_overtime_comparison.png"))
plt.show()


# CHART 5: Satisfaction Comparison
satisfaction = df.groupby("Attrition_Flag")[
    "Satisfaction_Score"
].mean()

satisfaction.index = ["Stayed", "Left"]

plt.figure(figsize=(7, 5))
satisfaction.plot(kind="bar")
plt.title("Average Satisfaction: Stayed vs Left")
plt.xlabel("Employee Status")
plt.ylabel("Average Satisfaction Score")
plt.xticks(rotation=0)
plt.tight_layout()
plt.savefig(os.path.join(output_folder, "05_satisfaction_comparison.png"))
plt.show()


print("All 5 charts created successfully!")
print("Charts saved at:", output_folder)

