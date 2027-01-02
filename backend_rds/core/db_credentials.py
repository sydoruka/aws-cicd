import json
import os
 
 
def get_db_credentials():
    """Return (username, password) for the Postgres connection.
 
    On AWS, DB_SECRET_ARN points to the RDS-managed secret in Secrets Manager,
    and the credentials are read from there using the instance/task IAM role.
    Locally (no DB_SECRET_ARN), fall back to DB_USER / DB_PASSWORD env vars.
    """
    secret_arn = os.environ.get("DB_SECRET_ARN")
    if not secret_arn:
        return os.environ.get("DB_USER"), os.environ.get("DB_PASSWORD")
 
    import boto3
 
    client = boto3.client("secretsmanager", region_name=os.environ.get("AWS_REGION"))
    secret = json.loads(client.get_secret_value(SecretId=secret_arn)["SecretString"])
    return secret["username"], secret["password"]