from __future__ import annotations

import datetime
from collections.abc import Mapping
from typing import TYPE_CHECKING, Any, TypeVar

from attrs import define as _attrs_define
from attrs import field as _attrs_field

if TYPE_CHECKING:
    from ..models.exchange_rate import ExchangeRate
    from ..models.money import Money
    from ..models.portfolio_asset_summary import PortfolioAssetSummary


T = TypeVar("T", bound="PortfolioSummary")


@_attrs_define
class PortfolioSummary:
    """
    Attributes:
        as_of (datetime.datetime):
        total_value (Money):
        asset_count (int):
        exchange_rates (list[ExchangeRate]):
        assets (list[PortfolioAssetSummary]):
    """

    as_of: datetime.datetime
    total_value: Money
    asset_count: int
    exchange_rates: list[ExchangeRate]
    assets: list[PortfolioAssetSummary]
    additional_properties: dict[str, Any] = _attrs_field(init=False, factory=dict)

    def to_dict(self) -> dict[str, Any]:
        as_of = self.as_of.isoformat()

        total_value = self.total_value.to_dict()

        asset_count = self.asset_count

        exchange_rates = []
        for exchange_rates_item_data in self.exchange_rates:
            exchange_rates_item = exchange_rates_item_data.to_dict()
            exchange_rates.append(exchange_rates_item)

        assets = []
        for assets_item_data in self.assets:
            assets_item = assets_item_data.to_dict()
            assets.append(assets_item)

        field_dict: dict[str, Any] = {}
        field_dict.update(self.additional_properties)
        field_dict.update(
            {
                "asOf": as_of,
                "totalValue": total_value,
                "assetCount": asset_count,
                "exchangeRates": exchange_rates,
                "assets": assets,
            }
        )

        return field_dict

    @classmethod
    def from_dict(cls: type[T], src_dict: Mapping[str, Any]) -> T:
        from ..models.exchange_rate import ExchangeRate  # noqa: PLC0415
        from ..models.money import Money  # noqa: PLC0415
        from ..models.portfolio_asset_summary import PortfolioAssetSummary  # noqa: PLC0415

        d = dict(src_dict)
        as_of = datetime.datetime.fromisoformat(d.pop("asOf"))

        total_value = Money.from_dict(d.pop("totalValue"))

        asset_count = d.pop("assetCount")

        exchange_rates = []
        _exchange_rates = d.pop("exchangeRates")
        for exchange_rates_item_data in _exchange_rates:
            exchange_rates_item = ExchangeRate.from_dict(exchange_rates_item_data)

            exchange_rates.append(exchange_rates_item)

        assets = []
        _assets = d.pop("assets")
        for assets_item_data in _assets:
            assets_item = PortfolioAssetSummary.from_dict(assets_item_data)

            assets.append(assets_item)

        portfolio_summary = cls(
            as_of=as_of,
            total_value=total_value,
            asset_count=asset_count,
            exchange_rates=exchange_rates,
            assets=assets,
        )

        portfolio_summary.additional_properties = d
        return portfolio_summary

    @property
    def additional_keys(self) -> list[str]:
        return list(self.additional_properties.keys())

    def __getitem__(self, key: str) -> Any:
        return self.additional_properties[key]

    def __setitem__(self, key: str, value: Any) -> None:
        self.additional_properties[key] = value

    def __delitem__(self, key: str) -> None:
        del self.additional_properties[key]

    def __contains__(self, key: str) -> bool:
        return key in self.additional_properties
