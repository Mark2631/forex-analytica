# PipScope — Market Intelligence

PipScope is evolving from a frontend-only market-analysis demo into a market intelligence and trade-supervision platform for Deriv MT5.

## Development branch
feat/mt5-bridge-foundation

## Frontend
React + TypeScript + Vite. Run npm install, then npm run dev. Validate with npm run build.

## Product status
- Foundation UI includes Overview, Markets, Analysis, Trade desk, Positions, Alerts and Settings.
- Current market values and analysis are illustrative placeholders, not live quotes or validated forecasts.
- Trade approval controls are disabled until a real MT5 bridge, account binding, instrument specifications and backend policy checks exist.
- The MQL5 bridge scaffold is read-only. It does not submit orders.
- Deriv MT5 execution must happen through an Expert Advisor in the desktop terminal; Deriv's account-management APIs do not place MT5 trades.

## Research and architecture
See docs/DERIV-MT5-RESEARCH.md, docs/ARCHITECTURE.md and supabase/migrations.

## Safety
Demo-first. Manual approval is mandatory. Never commit account passwords, bridge tokens, API secrets or Supabase service-role keys.
