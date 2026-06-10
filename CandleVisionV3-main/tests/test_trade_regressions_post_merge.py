from __future__ import annotations

from orderflow_accum.bybit_testnet_executor import BybitTestnetOrderExecutor, TestnetOrderConfig


class DummyStore:
    def get_testnet_order_by_signal(self, signal_key: str):
        return None

    def count_open_testnet_positions(self) -> int:
        return 0

    def count_testnet_orders_since(self, iso_since: str) -> int:
        return 0

    def get_latest_open_testnet_order(self, signal_key: str):
        return None

    def insert_testnet_order(self, order):
        return order


class DummyClient:
    def wallet_balance(self):
        return {
            "result": {
                "list": [
                    {
                        "coin": [
                            {"coin": "USDT", "walletBalance": "1000", "availableToWithdraw": "1000"}
                        ]
                    }
                ]
            }
        }

    def instruments_info(self, symbol: str, category: str = "linear"):
        return {
            "result": {
                "list": [
                    {
                        "lotSizeFilter": {"qtyStep": "0.1", "minOrderQty": "0.1", "maxOrderQty": "10000"},
                    }
                ]
            }
        }

    def create_order(self, payload):
        return {"result": {"orderId": "abc123"}}


def test_testnet_entry_order_preserves_sell_side() -> None:
    config = TestnetOrderConfig(
        bybit_testnet=True,
        api_key="key",
        api_secret="secret",
        trading_enabled=True,
        signals_only=False,
        kill_switch=False,
        allow_mainnet=False,
        order_notional_usdt=100,
        min_free_balance_usdt=20,
        max_open_positions=3,
        daily_max_orders=30,
        order_type="Market",
    )
    executor = BybitTestnetOrderExecutor(DummyStore(), config=config, client=DummyClient())

    result = executor.place_entry_order(
        signal_key="BTCUSDT|linear|5|CONFIRMED_SHORT|Sell",
        trade_key="trade-1",
        symbol="BTCUSDT",
        price=100.0,
        side="Sell",
    )

    assert result["ok"] is True
    assert result["side"] == "Sell"
