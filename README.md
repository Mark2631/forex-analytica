# PipScope — FX Market Intelligence

PipScope is a frontend-only foreign-exchange market analysis terminal and alerting demo built inside the `forex-analytica` repository.

## Run

This is a static web app. Open `index.html` locally or deploy the repository to Vercel. No build step or backend is required.

## Demo features

- Responsive, chart-led market workspace inspired by professional FX terminal patterns.
- Eight major FX pairs, searchable market list and local watchlist.
- Illustrative candlestick charts with 15m, 1H, 4H and 1D display intervals.
- Transparent rule-based confluence score using EMA 20/50, RSI(14), MACD direction, recent range structure and a candle-range risk illustration.
- Signal board and illustrative entry, invalidation and target levels.
- User-created price alerts, local persistence, and browser notifications when permission is granted and the app is open.
- Installable app shell and basic offline caching.

## Data boundary

**This MVP does not connect to a live broker, exchange or FX data API.** Quotes, spreads, candles, price movement and signals are synthetic demo data. A five-second local stream animates the experience. The TradingView link opens an external market chart but does not feed data into PipScope's signal engine.

For public live-data display, select a provider and licence that permit redistribution to end users. Twelve Data documents FX coverage, but its personal/basic offering is not sufficient for public multi-user data display. Do not embed shared API credentials in browser code; a server-side data adapter and suitable commercial licence are required.

## Notification boundary

Price alert rules are stored in localStorage and evaluated while this page is open. The browser Notifications API needs HTTPS and user permission. Alerts are not delivered when the app is closed. True background Web Push requires subscription handling, a service-worker push handler, VAPID credentials and a server-side push sender.

## Model and risk

The displayed score is indicator confluence, **not a probability of profit or a validated price forecast**. This prototype has not been backtested. The example stop and target levels are illustrative. The app does not place trades, connect to accounts or provide investment advice.

## Research links

- FxPro platform and analysis concepts: https://www.fxpro.com/trading-platforms/fxpro-trading-platform
- FxPro trading signals: https://www.fxpro.com/trading-tools/trading-signals
- FxPro trader dashboard: https://www.fxpro.com/trading-tools/traders-dashboard
- OKX chart trading layout: https://www.okx.com/en-us/help/how-do-i-use-the-chart-trading-layout
- OKX trading settings and alerts: https://www.okx.com/en-sg/help/trading-settings-faq
- TradingView Advanced Chart widget: https://www.tradingview.com/widget-docs/widgets/charts/advanced-chart/
- Twelve Data FX coverage and pricing: https://twelvedata.com/forex and https://twelvedata.com/pricing
- MDN Notifications API: https://developer.mozilla.org/en-US/docs/Web/API/Notifications_API
- MDN Push API: https://developer.mozilla.org/en-US/docs/Web/API/Push_API

## Future production architecture

Use a licensed quote provider behind a server-side normalisation API; calculate and version signal rules server-side or in a deterministic shared library; persist watchlists and alerts in a database; monitor rules centrally; then deliver Web Push through VAPID. Before trading use, define exact indicator formulas, incorporate spread/slippage/rollover/news events, backtest across regimes, walk-forward validate, paper trade, and publish measured performance and drawdown.
