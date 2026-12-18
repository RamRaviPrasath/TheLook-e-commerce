import os
import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, text
from datetime import datetime, timezone
import pyarrow as pa
import pyarrow.parquet as pq
import boto3
from botocore.exceptions import ClientError
import json

load_dotenv()
db_user = os.getenv("DB_USER")
db_password = os.getenv("DB_PASSWORD")
db_host = os.getenv("DB_HOST")
db_port = os.getenv("DB_PORT")
db_name = os.getenv("DB_NAME")
bucket = os.getenv("BUCKET")
TABLE_CONFIG = {
    "orders": "created_at",
    "order_items": "created_at",
    "users": "created_at",
    "inventory_items": "created_at",
    "products": None,               
    "distribution_centers": None,
}

conn_str = f"postgresql+psycopg2://{db_user}:{db_password}@{db_host}:{db_port}/{db_name}"
engine = create_engine(conn_str)

def load_to_s3():
    watermarks = get_watermark()
    now = datetime.now(timezone.utc)
    load_date = now.strftime('%Y-%m-%d')
    run_ts = now.strftime("%H%M%S")
    
    for table_name, wm_col in TABLE_CONFIG.items():
        last_wm = watermarks.get(table_name)

        if last_wm == "Done":
            continue

        if last_wm and wm_col:
            query = text(f"SELECT * FROM {table_name} WHERE {wm_col} > :last_wm ORDER BY {wm_col} ASC")
            params = {"last_wm": last_wm}
        else:
            query = text(f"SELECT * FROM {table_name}")
            params = {}

        if wm_col is None:
            s3_path = f"s3://{bucket}/raw/{table_name}/load_date={load_date}/{table_name}.parquet"
        else:
            s3_path = f"s3://{bucket}/raw/{table_name}/load_date={load_date}/{table_name}_{run_ts}.parquet"

        writer = None
        target_schema = None
        max_wm_in_run = last_wm
        total_rows = 0

        for chunk in pd.read_sql(query, engine, params= params, chunksize=50000):
            if chunk.empty:
                continue

            total_rows += len(chunk)

            if wm_col:
                chunk_max = str(chunk[wm_col].max())
                if max_wm_in_run is None or chunk_max > max_wm_in_run:
                    max_wm_in_run = chunk_max

            if writer is None:
                table = pa.Table.from_pandas(chunk, preserve_index=False)
                target_schema = table.schema
                writer = pq.ParquetWriter(s3_path, table.schema, compression="snappy")
            else:
                table = pa.Table.from_pandas(chunk, schema=target_schema, preserve_index=False)

            writer.write_table(table)

        if writer:
            writer.close()

            parquet_file = pq.ParquetFile(s3_path)
            s3_rows = parquet_file.metadata.num_rows

            if total_rows != s3_rows:
                raise ValueError(f"Row count mismatch in {table_name}")

            set_watermark(max_wm_in_run, table_name)

            print(f"{table_name}: Validation PASSED")

def get_watermark():
    s3_client = boto3.client("s3")
    try:
        response = s3_client.get_object(Bucket = bucket, Key = "metadata/watermark.json")
        return json.loads(response["Body"].read().decode("utf-8"))
    except ClientError as e:
        if e.response["Error"]["Code"] == "NoSuchKey":
            return{}
        raise

def set_watermark(ts, table_name):
    s3_client = boto3.client("s3")
    try:
        response = s3_client.get_object(Bucket = bucket, Key = "metadata/watermark.json")
        data = json.loads(response["Body"].read().decode("utf-8"))
    except ClientError as e:
        if e.response["Error"]["Code"] == "NoSuchKey":
            data = {}
        else:
            raise

    data[table_name] = "Done" if ts is None else ts
    s3_client.put_object(
        Bucket = bucket, Key = "metadata/watermark.json",
        Body = json.dumps(data, indent=2),
        ContentType="application/json",
    )

load_to_s3()


