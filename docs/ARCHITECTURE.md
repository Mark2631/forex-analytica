# PipScope architecture baseline

## Product boundary
PipScope is a market-analysis and trade-supervision application. The browser proposes and approves orders; only the authenticated MT5 desktop Expert Advisor can submit orders to the connected Deriv MT5 account.

## Runtime topology
- Web: React + TypeScript + Vite, deployed to Vercel.
- Backend: Supabase Auth + Postgres + Edge Functions.
- Execution: MQL5 Expert Advisor inside Deriv MT5 desktop on Windows.
- Initial bridge transport: HTTPS polling with short requests.
- Future runtime: Windows VPS running the same MT5 terminal and EA.

## Trust boundaries
1. Browser clients are untrusted. Never place broker credentials, service-role keys, or bridge secrets in browser code.
2. Supabase user functions use authenticated user JWT and RLS.
3. Bridge endpoints authenticate a per-installation random credential. Store only a hash server-side; support rotation and revocation.
4. Bridge registration binds a device to a user-owned account using an explicit pairing code and short expiry.
5. An approved order is immutable. Any edit creates a new proposal and requires a new approval.
6. EA execution is disabled by default and demo-only until the demo protocol is validated.
7. Live mode requires separate explicit enablement and is not part of this foundation.

## Execution protocol
- EA reports terminal/account identity, account currency, margin mode, permissions, server and heartbeat.
- EA enumerates symbols exposed by the terminal and sends normalized specifications while preserving exact broker symbols.
- Backend stores instrument metadata with observed_at; stale metadata cannot authorize execution.
- Browser creates a proposal with symbol, side, volume or risk budget, order type, SL, TP, expiry and max deviation.
- Backend validates ownership, manual approval, risk policy, proposal expiry and one-time idempotency key.
- EA claims approved proposal with a short lease.
- EA revalidates current quote, symbol trade mode, volume min/max/step, tick size/value, stops level, margin and market session.
- EA calls OrderCheck, then OrderSend, and reports server retcode, order/deal/position tickets and actual fill details.
- A timeout after OrderSend is UNKNOWN_REQUIRES_RECONCILIATION; never blindly retry.
- Backend reconciles positions and orders before releasing uncertain claims.

## Instrument scope
Dynamic discovery only. No hardcoded assumption that all instruments are FX. Support forex, metals, energies, indices, shares, crypto CFDs and Deriv-derived indices where available. Preserve broker-specific symbol suffixes. Exclude instruments from execution if required tick, volume, contract, margin or stop information is missing or contradictory.

## Risk calculation
Use MT5-side OrderCalcProfit for stop-distance monetary risk in deposit currency and OrderCalcMargin for estimated margin. Do not infer pip value from decimal digits. Apply max risk per trade, max daily loss, max open positions, max aggregate exposure, max spread, stale quote rejection and minimum free margin. All limits are checked server-side and again in the EA.

## Deployment
Keep Vercel as frontend host. Supabase stores state and serves authenticated functions. The Windows terminal must remain online for execution. VPS migration is a device replacement/re-pairing, not a change to the protocol.
