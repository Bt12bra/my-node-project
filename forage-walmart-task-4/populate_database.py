import pandas as pd
import sqlite3
import os

# Configuration
repo_dir = "forage-walmart-task-4"
db_name = f"{repo_dir}/shipping_data.db"
table_name = "shipments"

# Database schema
create_table_sql = """
CREATE TABLE IF NOT EXISTS shipments (
    shipment_identifier TEXT PRIMARY KEY,
    product TEXT,
    quantity INTEGER,
    origin TEXT,
    destination TEXT
)
"""

def read_spreadsheet(file_path):
    """Read an Excel spreadsheet into a pandas DataFrame."""
    return pd.read_excel(file_path)

def process_spreadsheet_0(df):
    """Process Spreadsheet 0: directly map to database schema."""
    df = df[["shipment_identifier", "product", "quantity", "origin", "destination"]]
    df["quantity"] = pd.to_numeric(df["quantity"], errors="coerce").fillna(0).astype(int)
    df = df.drop_duplicates(subset=["shipment_identifier"])
    return df

def process_spreadsheets_1_and_2(df1, df2):
    """Process Spreadsheets 1 and 2: combine by shipment_identifier and aggregate quantities."""
    df1_grouped = df1.groupby(["shipment_identifier", "product"])["quantity"].sum().reset_index()
    df_merged = pd.merge(
        df1_grouped,
        df2[["shipment_identifier", "origin", "destination"]],
        on="shipment_identifier",
        how="left"
    )
    df_merged["origin"].fillna("Unknown", inplace=True)
    df_merged["destination"].fillna("Unknown", inplace=True)
    df_merged["quantity"] = pd.to_numeric(df_merged["quantity"], errors="coerce").fillna(0).astype(int)
    df_merged = df.drop_duplicates(subset=["shipment_identifier"])
    return df_merged

def insert_into_database(df, db_name, table_name):
    """Insert data into SQLite database."""
    try:
        conn = sqlite3.connect(db_name)
        cursor = conn.cursor()
        cursor.execute(create_table_sql)
        df.to_sql(table_name, conn, if_exists="append", index=False)
        conn.commit()
        print(f"Inserted {len(df)} records into {table_name}.")
    except Exception as e:
        print(f"Database error: {str(e)}")
    finally:
        conn.close()

def main():
    try:
        spreadsheet_0_path = f"{repo_dir}/spreadsheet0.xlsx"
        spreadsheet_1_path = f"{repo_dir}/spreadsheet1.xlsx"
        spreadsheet_2_path = f"{repo_dir}/spreadsheet2.xlsx"
        
        if os.path.exists(spreadsheet_0_path):
            df0 = read_spreadsheet(spreadsheet_0_path)
            df0_formatted = process_spreadsheet_0(df0)
            insert_into_database(df0_formatted, db_name, table_name)
        else:
            print(f"Spreadsheet 0 not found at {spreadsheet_0_path}")
        
        if os.path.exists(spreadsheet_1_path) and os.path.exists(spreadsheet_2_path):
            df1 = read_spreadsheet(spreadsheet_1_path)
            df2 = read_spreadsheet(spreadsheet_2_path)
            df12_formatted = process_spreadsheets_1_and_2(df1, df2)
            insert_into_database(df12_formatted, db_name, table_name)
        else:
            print("Spreadsheet 1 or 2 not found.")
        
        conn = sqlite3.connect(db_name)
        query = f"SELECT * FROM {table_name} LIMIT 5"
        result = pd.read_sql(query, conn)
        print("Sample data from database:")
        print(result)
        conn.close()
        
    except Exception as e:
        print(f"Error: {str(e)}")

if __name__ == "__main__":
    main()
