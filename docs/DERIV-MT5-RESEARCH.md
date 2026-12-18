# Deriv MT5 integration research

Research baseline: 18 December 2026.

## Confirmed from Deriv
- Deriv MT5 APIs manage account settings, account lists, password operations, deposits and withdrawals; they do not execute MT5 trades.
- Trading on MT5 is performed in the Deriv MT5 application.
- Deriv supports third-party MQL5 Expert Advisors in the desktop terminal. EAs do not run in MT5 mobile or web terminals.
- Deriv MT5 provides CFDs across forex, stocks, cryptocurrencies, commodities and indices; Deriv also offers derived indices on eligible accounts.
- The terminal's Market Watch and symbol specifications are authoritative for what the connected account can trade.

## Confirmed from MQL5
- WebRequest is available to EAs and scripts, requires the destination host to be allow-listed in terminal settings, and is synchronous.
- OrderCalcProfit estimates P/L in account deposit currency for the specified instrument, side, volume and prices.
- OrderCalcMargin estimates required margin.
- OrderCheck validates a trade request and returns check details; it does not guarantee execution.
- OrderSend returning true is not proof that a trade has executed. Inspect the trade-server retcode and subsequent account state.

## Engineering implications
- Use an MQL5 EA bridge; do not attempt to execute MT5 trades through Deriv's account-management API.
- Poll a small HTTPS API on a timer. Do not make HTTP requests on every tick.
- Treat all instruments generically. Discover actual broker symbol names and properties from MT5.
- Never assume decimal digits equal pip size or that contract specifications are identical across categories.
- Use idempotent order IDs, leases, expiry, and reconciliation after timeouts to prevent duplicate trades.
- Start with demo-only execution. Manual approval remains mandatory in every environment.

## Primary references
- https://deriv.com/terms-and-conditions/trading-terms
- https://deriv.com/trading-platforms/deriv-mt5
- https://deriv.com/trading-platforms/mt5/mt5-indicator-and-tools
- https://legacy-docs.deriv.com/docs/mt5
- https://www.mql5.com/en/docs/network/webrequest
- https://www.mql5.com/en/docs/trading/ordercalcprofit
- https://www.mql5.com/en/docs/trading/ordercalcmargin
- https://www.mql5.com/en/docs/trading/ordercheck
- https://www.mql5.com/en/docs/trading/ordersend
