# PipScope product research

Research checked: 18 December 2026.

## Product patterns

**FxPro:** FxPro's platform materials describe a configurable trading workspace, widgets, chart tools, technical indicators and multiple timeframes. Its signal product exposes directional outlooks with time horizons, targets and support/resistance context. The trader dashboard concept brings movers, currency trends, sentiment and an economic calendar together. PipScope adopts the pair-centric workspace, technical confluence, clear directional summary, levels and analysis centre without copying FxPro branding or trade execution.

Sources: https://www.fxpro.com/trading-platforms/fxpro-trading-platform ; https://www.fxpro.com/trading-tools/trading-signals ; https://www.fxpro.com/trading-tools/traders-dashboard

**OKX:** OKX help material describes configurable chart layouts and placing/managing price alerts from charting and trading settings. PipScope borrows the compact terminal hierarchy, chart-led instrument detail, watchlist, clear market states and alert workflow. It does not use OKX logos, proprietary assets or exchange-specific order flows.

Sources: https://www.okx.com/en-us/help/how-do-i-use-the-chart-trading-layout ; https://www.okx.com/en-sg/help/trading-settings-faq

## Signal methodology in this demo

The signal engine calculates a transparent, deterministic five-factor confluence score:
1. Price relative to EMA(20).
2. EMA(20) relative to EMA(50).
3. RSI(14) directional momentum bands.
4. MACD(12,26,9) directional comparison.
5. Price location against a recent candle range.

The factors are mapped to BUY, SELL or WAIT and a 0–100 confluence score. This number is not a calibrated probability, win rate or confidence interval. Illustrative invalidation and target references use a recent candle-range proxy and a fixed reward/risk multiple. The model has not been backtested or validated out of sample.

Before real use: specify exact formulas (including Wilder RSI/ATR if required), handle incomplete candles and gaps, account for spread, slippage, rollover and event risk, test multiple market regimes, use walk-forward validation, paper trade, and publish measured performance including drawdown and uncertainty.

## Data options

**TradingView:** The Advanced Chart widget can embed a configurable interactive market chart. It is a visual embed, not a general API to read its underlying OHLC data into a browser-based signal engine. Documentation: https://www.tradingview.com/widget-docs/widgets/charts/advanced-chart/

**Twelve Data:** The provider offers FX coverage and historical/intraday data products. Its pricing distinguishes personal/internal usage from redistributing data to public end users. A public product needs a suitable business/commercial data licence. Never expose a shared API key in a static frontend bundle. Sources: https://twelvedata.com/forex ; https://twelvedata.com/pricing

## Notification architecture

The browser Notifications API requires a secure context and user-granted permission. The Push API can deliver messages to a service worker while an app is not foregrounded, but remote push still requires a push subscription and a server-side sender. This static build only evaluates locally stored alert conditions while the page is open.

Sources: https://developer.mozilla.org/en-US/docs/Web/API/Notifications_API ; https://developer.mozilla.org/en-US/docs/Web/API/Push_API ; https://developer.mozilla.org/en-US/docs/Web/API/Notification/requestPermission_static

## Production path

- Licensed market-data adapter on a backend; never expose provider secrets in the browser.
- Normalised quote and candle schema, with timestamps and feed provenance.
- Versioned analysis engine with documented formulas, replay and backtesting.
- Database-backed user settings, watchlists and alert rules.
- Background alert monitor with duplicate suppression and audit trail.
- Service-worker subscriptions and VAPID-based Web Push.
- Risk controls, market-data licence review and independent strategy validation.
