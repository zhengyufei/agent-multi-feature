"""直接查询 VPN 测试环境 public.ledger_log 的只读辅助脚本。"""

import argparse
import asyncio
import json
import os
import sys
from datetime import date, datetime
from decimal import Decimal
from typing import Any

import asyncpg


DEFAULT_HOST = "192.168.1.201"
DEFAULT_PORT = 5432
DEFAULT_DATABASE = "vul"
DEFAULT_USER = "postgres"
DEFAULT_PASSWORD = "xX23*#!345Add"

# 接口 5/6、7/8、15、24、29/30/31/32 对应的主业务表；ledger_log 是接口 31 的时间修复落表。
TIME_SAMPLE_TABLES = (
    "ledger_log",
    "work_order",
    "task",
    "policy_negotiation",
    "platform_event",
    "device_status",
    "file_transfer_record",
    "report_file_record",
    "test_data_interaction",
    "platform_registration",
    "warning_asset",
)


def json_default(value: Any) -> str:
    if isinstance(value, datetime):
        return value.isoformat(sep=" ")
    if isinstance(value, date):
        return value.isoformat()
    if isinstance(value, Decimal):
        return str(value)
    return str(value)


def display_value(value: Any) -> str:
    rendered = json.dumps(value, ensure_ascii=False, default=json_default)
    return rendered if len(rendered) <= 800 else f"{rendered[:800]}... <truncated>"


def quote_identifier(identifier: str) -> str:
    return '"' + identifier.replace('"', '""') + '"'


async def print_time_samples(connection: asyncpg.Connection, limit: int) -> None:
    columns = await connection.fetch(
        """
        SELECT table_name, column_name, data_type, column_default
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = ANY($1::text[])
          AND data_type IN ('timestamp without time zone', 'timestamp with time zone', 'date')
        ORDER BY table_name, ordinal_position
        """,
        list(TIME_SAMPLE_TABLES),
    )
    columns_by_table: dict[str, list[asyncpg.Record]] = {}
    for column in columns:
        columns_by_table.setdefault(column["table_name"], []).append(column)

    for table_name in TIME_SAMPLE_TABLES:
        table_columns = columns_by_table.get(table_name, [])
        print(f"\n=== public.{table_name} ===")
        if not table_columns:
            print("No timestamp/date columns, or table does not exist.")
            continue

        type_summary = ", ".join(
            f"{column['column_name']} ({column['data_type']}; default={column['column_default'] or 'NONE'})"
            for column in table_columns
        )
        print(f"Time columns: {type_summary}")
        quoted_columns = ", ".join(quote_identifier(column["column_name"]) for column in table_columns)
        order_column = quote_identifier(table_columns[0]["column_name"])
        rows = await connection.fetch(
            f"SELECT ctid::text AS row_locator, {quoted_columns} "
            f"FROM public.{quote_identifier(table_name)} "
            f"ORDER BY {order_column} DESC NULLS LAST LIMIT $1",
            limit,
        )
        print(f"Rows: {len(rows)}")
        for row in rows:
            print({column: display_value(value) for column, value in dict(row).items()})


async def main() -> None:
    parser = argparse.ArgumentParser(description="查询测试环境 public.ledger_log")
    parser.add_argument("--host", default=DEFAULT_HOST)
    parser.add_argument("--port", type=int, default=DEFAULT_PORT)
    parser.add_argument("--database", default=DEFAULT_DATABASE)
    parser.add_argument("--user", default=DEFAULT_USER)
    parser.add_argument("--limit", type=int, default=20)
    parser.add_argument("--order-id", help="仅查询指定 order_id")
    parser.add_argument(
        "--time-samples",
        action="store_true",
        help="查询接口相关 11 张表的时间字段，每表最多返回 --limit 条",
    )
    parser.add_argument(
        "--ssl",
        choices=("disable", "require"),
        default="disable",
        help="测试环境默认不启用 SSL；仅在服务端明确要求时传 --ssl require",
    )
    args = parser.parse_args()

    password = os.getenv("PG_PASSWORD", DEFAULT_PASSWORD)
    try:
        connection = await asyncpg.connect(
            host=args.host,
            port=args.port,
            user=args.user,
            password=password,
            database=args.database,
            ssl=args.ssl == "require",
            timeout=15,
        )
    except TimeoutError:
        print(
            "FAIL: PostgreSQL protocol connection timed out before authentication. "
            "TCP reachability alone is insufficient; check the VPN route/firewall for database traffic."
        )
        sys.exit(2)
    except asyncpg.InvalidPasswordError:
        print("FAIL: PostgreSQL rejected the password.")
        sys.exit(3)
    except asyncpg.InvalidCatalogNameError:
        print(f"FAIL: Database does not exist: {args.database}")
        sys.exit(4)
    except OSError as error:
        print(f"FAIL: PostgreSQL connection error: {error}")
        sys.exit(5)
    try:
        server = await connection.fetchrow(
            "SELECT current_database() AS database, current_user AS username, "
            "inet_server_addr()::text AS server_address, inet_server_port() AS server_port, "
            "current_setting('TimeZone') AS timezone"
        )
        print("Connected:", dict(server))

        if args.time_samples:
            await print_time_samples(connection, args.limit)
            return

        if args.order_id:
            rows = await connection.fetch(
                "SELECT * FROM public.ledger_log WHERE order_id = $1 ORDER BY id DESC LIMIT $2",
                args.order_id,
                args.limit,
            )
        else:
            rows = await connection.fetch(
                "SELECT * FROM public.ledger_log ORDER BY id DESC LIMIT $1", args.limit
            )

        print(f"Rows: {len(rows)}")
        for index, row in enumerate(rows, start=1):
            print(f"\n--- row {index} ---")
            for column, value in dict(row).items():
                print(f"{column}: {display_value(value)}")
    finally:
        await connection.close()


if __name__ == "__main__":
    asyncio.run(main())
