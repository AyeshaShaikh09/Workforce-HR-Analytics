import pandas as pd
from tkinter import Tk, filedialog

# STEP 1: Select raw dataset
root = Tk()
root.withdraw()

file_path = filedialog.askopenfilename(
    title="Select HR Raw Dataset",
    filetypes=[("CSV Files", "*.csv")]
)

df = pd.read_csv(r"C:\Users\Ayesha\Downloads\AI_Data_Analyst_Portfolio_Starter_Pack\AI_Data_Analyst_Portfolio_Starter_Pack\project1_hr_employees_raw.csv")

print("Original Dataset:", df.shape)

# STEP 2: Remove duplicate employee records
df = df.drop_duplicates(subset="Employee_ID", keep="first")

print("After Removing Duplicates:", df.shape)

# STEP 3: Convert invalid values into missing values
df.loc[df["Performance_Rating"] > 5, "Performance_Rating"] = pd.NA

df.loc[
    (df["Attendance_Rate_Pct"] < 0) |
    (df["Attendance_Rate_Pct"] > 100),
    "Attendance_Rate_Pct"
] = pd.NA

# STEP 4: Fill missing salary using department median
df["Monthly_Salary_INR"] = df.groupby("Department")[
    "Monthly_Salary_INR"
].transform(lambda x: x.fillna(x.median()))

# STEP 5: Fill missing attendance using median
df["Attendance_Rate_Pct"] = df["Attendance_Rate_Pct"].fillna(
    df["Attendance_Rate_Pct"].median()
)

# STEP 6: Fill missing satisfaction score using median
df["Satisfaction_Score"] = df["Satisfaction_Score"].fillna(
    df["Satisfaction_Score"].median()
)

# STEP 6.1: Fill missing performance ratings
df["Performance_Rating"] = df.groupby("Department")[
    "Performance_Rating"
].transform(lambda x: x.fillna(x.median()))

# STEP 7: Convert dates into datetime format
df["Joining_Date"] = pd.to_datetime(df["Joining_Date"])

df["Exit_Date"] = pd.to_datetime(
    df["Exit_Date"], errors="coerce"
)

# STEP 8: Save cleaned dataset
save_path = filedialog.asksaveasfilename(
    title="Save Cleaned HR Dataset",
    defaultextension=".csv",
    initialfile="HR_Employees_Cleaned.csv",
    filetypes=[("CSV Files", "*.csv")]
)

if save_path:
    df.to_csv(save_path, index=False)

    print("\n===== CLEANING REPORT =====")
    print("Final Rows:", df.shape[0])
    print("Final Columns:", df.shape[1])
    print("\nMissing Values:")
    print(df.isnull().sum())
    print("\nDuplicate Employee IDs:",
          df["Employee_ID"].duplicated().sum())
    print("\nInvalid Performance Ratings:",
          (df["Performance_Rating"] > 5).sum())
    print("\nInvalid Attendance:",
          ((df["Attendance_Rate_Pct"] < 0) |
           (df["Attendance_Rate_Pct"] > 100)).sum())

    print("\nCleaned dataset saved successfully!")
else:
    print("Save cancelled.")
