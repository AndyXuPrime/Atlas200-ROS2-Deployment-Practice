#!/usr/bin/env python3
"""Quick check for the PC-side camera bridge API."""

from __future__ import annotations

import argparse
import json
import sys
import urllib.error
import urllib.parse
import urllib.request


def fetch_json(url: str, timeout: float) -> dict:
    with urllib.request.urlopen(url, timeout=timeout) as response:
        charset = response.headers.get_content_charset() or "utf-8"
        payload = response.read().decode(charset)
    return json.loads(payload)


def build_url(base_url: str, path: str, params: dict[str, str]) -> str:
    query = urllib.parse.urlencode(params)
    return f"{base_url.rstrip('/')}{path}?{query}"


def main() -> int:
    parser = argparse.ArgumentParser(description="Check camera bridge endpoints.")
    parser.add_argument(
        "--base-url",
        default="http://192.168.137.101:5000",
        help="Base URL of the camera bridge service.",
    )
    parser.add_argument("--index", default="1", help="Camera index.")
    parser.add_argument("--warmup", default="20", help="Warmup frame count.")
    parser.add_argument("--timeout", type=float, default=5.0, help="Request timeout in seconds.")
    args = parser.parse_args()

    endpoints = [
        ("/camera_status", {"index": args.index, "warmup": args.warmup}),
        ("/detect", {"index": args.index, "warmup": args.warmup}),
    ]

    exit_code = 0
    for path, params in endpoints:
        url = build_url(args.base_url, path, params)
        print(f"[CHECK] {url}")
        try:
            data = fetch_json(url, args.timeout)
        except urllib.error.HTTPError as exc:
            print(f"[FAIL] HTTP {exc.code}: {exc.reason}")
            exit_code = 1
            continue
        except urllib.error.URLError as exc:
            print(f"[FAIL] URL error: {exc.reason}")
            exit_code = 1
            continue
        except json.JSONDecodeError as exc:
            print(f"[FAIL] Invalid JSON: {exc}")
            exit_code = 1
            continue

        print("[OK] Response summary:")
        print(json.dumps(data, ensure_ascii=False, indent=2))

    return exit_code


if __name__ == "__main__":
    sys.exit(main())
