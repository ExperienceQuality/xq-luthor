#!/usr/bin/env python3
"""Mock-transport smoke tests for portfolio-service Python client (issue #58)."""
from __future__ import annotations

import asyncio
import sys
from datetime import UTC, datetime
from decimal import Decimal
from http import HTTPStatus
from typing import Any

import httpx2

from xq_portfolio_service_client.api.health import liveness as liveness_api
from xq_portfolio_service_client.api.health import readiness as readiness_api
from xq_portfolio_service_client.api.portfolio import get_portfolio_summary
from xq_portfolio_service_client.client import Client
from xq_portfolio_service_client.models.exchange_rate import ExchangeRate
from xq_portfolio_service_client.models.problem import Problem

DECIMAL_38 = "12345678901234567890.123456789012345678"
BASE = "https://portfolio.example"


def _problem_401() -> dict[str, Any]:
    return {
        "type": "about:blank",
        "title": "Unauthorized",
        "status": 401,
        "detail": "missing token",
        "code": "UNAUTHORIZED",
    }


def _summary_body() -> dict[str, Any]:
    return {
        "asOf": datetime(2026, 1, 1, tzinfo=UTC).isoformat(),
        "totalValue": {"amount": "100.00", "currency": "VND"},
        "assetCount": 1,
        "exchangeRates": [{"from": "USD", "to": "VND", "rate": "25000"}],
        "assets": [
            {
                "id": "00000000-0000-4000-8000-000000000001",
                "code": "TST",
                "name": "Test",
                "assetType": "equity",
                "units": DECIMAL_38,
                "unitPrice": {"amount": "1", "currency": "VND"},
                "value": {"amount": DECIMAL_38, "currency": "VND"},
                "convertedValue": {"amount": DECIMAL_38, "currency": "VND"},
            }
        ],
    }


def _client(transport: httpx2.MockTransport) -> Client:
    return (
        Client(base_url=BASE)
        .set_httpx_client(httpx2.Client(base_url=BASE, transport=transport))
        .set_async_httpx_client(httpx2.AsyncClient(base_url=BASE, transport=transport))
    )


def _health_transport() -> httpx2.MockTransport:
    def route(request: httpx2.Request) -> httpx2.Response:
        if request.url.path in ("/livez", "/readyz"):
            return httpx2.Response(HTTPStatus.OK)
        return httpx2.Response(HTTPStatus.NOT_FOUND)

    return httpx2.MockTransport(route)


def test_decimal_string() -> None:
    def route(request: httpx2.Request) -> httpx2.Response:
        if request.url.path == "/api/v1/portfolio/summary":
            return httpx2.Response(HTTPStatus.OK, json=_summary_body())
        return httpx2.Response(HTTPStatus.NOT_FOUND)

    summary = get_portfolio_summary.sync(client=_client(httpx2.MockTransport(route)))
    assert summary is not None
    units = summary.assets[0].units
    assert isinstance(units, str)
    assert Decimal(units) == Decimal(DECIMAL_38)


def test_currency_default() -> None:
    seen: dict[str, str] = {}

    def route(request: httpx2.Request) -> httpx2.Response:
        if request.url.path == "/api/v1/portfolio/summary":
            seen["currency"] = request.url.params.get("currency", "")
            return httpx2.Response(HTTPStatus.OK, json=_summary_body())
        return httpx2.Response(HTTPStatus.NOT_FOUND)

    get_portfolio_summary.sync(client=_client(httpx2.MockTransport(route)))
    assert seen.get("currency") == "VND"


def test_problem_401() -> None:
    def route(request: httpx2.Request) -> httpx2.Response:
        if request.url.path == "/api/v1/portfolio/summary":
            return httpx2.Response(
                HTTPStatus.UNAUTHORIZED,
                json=_problem_401(),
                headers={"content-type": "application/problem+json"},
            )
        return httpx2.Response(HTTPStatus.NOT_FOUND)

    parsed = get_portfolio_summary.sync(client=_client(httpx2.MockTransport(route)))
    assert isinstance(parsed, Problem)
    assert parsed.status == 401
    assert parsed.code == "UNAUTHORIZED"


def test_health_sync() -> None:
    c = _client(_health_transport())
    assert liveness_api.sync_detailed(client=c).status_code == HTTPStatus.OK
    assert readiness_api.sync_detailed(client=c).status_code == HTTPStatus.OK


async def test_health_async() -> None:
    c = _client(_health_transport())
    live = await liveness_api.asyncio_detailed(client=c)
    ready = await readiness_api.asyncio_detailed(client=c)
    assert live.status_code == HTTPStatus.OK
    assert ready.status_code == HTTPStatus.OK


def test_exchange_rate_from() -> None:
    rate = ExchangeRate(from_="USD", to="VND", rate="1.5")
    payload = rate.to_dict()
    assert payload["from"] == "USD"
    roundtrip = ExchangeRate.from_dict(payload)
    assert roundtrip.from_ == "USD"


def main() -> None:
    for test in (
        test_decimal_string,
        test_currency_default,
        test_problem_401,
        test_health_sync,
        test_exchange_rate_from,
    ):
        test()
    asyncio.run(test_health_async())
    print("portfolio Python smoke: ok")


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:  # noqa: BLE001 — smoke harness
        print(f"portfolio Python smoke failed: {exc}", file=sys.stderr)
        sys.exit(1)