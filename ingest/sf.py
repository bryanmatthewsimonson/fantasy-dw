"""Shared Snowflake connection using the fantasy_etl service user's key."""
import os
import snowflake.connector
from dotenv import load_dotenv

load_dotenv()


def connect():
    return snowflake.connector.connect(
        account=os.environ["SNOWFLAKE_ACCOUNT"],
        user=os.environ["SNOWFLAKE_USER"],
        private_key_file=os.environ["SNOWFLAKE_PRIVATE_KEY_PATH"],
        role="FANTASY_ENGINEER",
        warehouse="FANTASY_WH",
        database="FANTASY",
        schema="RAW",
    )
