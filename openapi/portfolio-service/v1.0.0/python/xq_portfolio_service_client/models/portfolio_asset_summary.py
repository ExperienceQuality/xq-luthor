from __future__ import annotations

from collections.abc import Mapping
from typing import TYPE_CHECKING, Any, TypeVar
from uuid import UUID

from attrs import define as _attrs_define
from attrs import field as _attrs_field

if TYPE_CHECKING:
    from ..models.money import Money


T = TypeVar("T", bound="PortfolioAssetSummary")


@_attrs_define
class PortfolioAssetSummary:
    """
    Attributes:
        id (UUID):
        code (str):
        name (str):
        asset_type (str):
        units (str):
        unit_price (Money):
        value (Money):
        converted_value (Money):
    """

    id: UUID
    code: str
    name: str
    asset_type: str
    units: str
    unit_price: Money
    value: Money
    converted_value: Money
    additional_properties: dict[str, Any] = _attrs_field(init=False, factory=dict)

    def to_dict(self) -> dict[str, Any]:
        id = str(self.id)

        code = self.code

        name = self.name

        asset_type = self.asset_type

        units = self.units

        unit_price = self.unit_price.to_dict()

        value = self.value.to_dict()

        converted_value = self.converted_value.to_dict()

        field_dict: dict[str, Any] = {}
        field_dict.update(self.additional_properties)
        field_dict.update(
            {
                "id": id,
                "code": code,
                "name": name,
                "assetType": asset_type,
                "units": units,
                "unitPrice": unit_price,
                "value": value,
                "convertedValue": converted_value,
            }
        )

        return field_dict

    @classmethod
    def from_dict(cls: type[T], src_dict: Mapping[str, Any]) -> T:
        from ..models.money import Money  # noqa: PLC0415

        d = dict(src_dict)
        id = UUID(d.pop("id"))

        code = d.pop("code")

        name = d.pop("name")

        asset_type = d.pop("assetType")

        units = d.pop("units")

        unit_price = Money.from_dict(d.pop("unitPrice"))

        value = Money.from_dict(d.pop("value"))

        converted_value = Money.from_dict(d.pop("convertedValue"))

        portfolio_asset_summary = cls(
            id=id,
            code=code,
            name=name,
            asset_type=asset_type,
            units=units,
            unit_price=unit_price,
            value=value,
            converted_value=converted_value,
        )

        portfolio_asset_summary.additional_properties = d
        return portfolio_asset_summary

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
