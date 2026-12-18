#property strict
#property version "0.1.0"
#property description "PipScope bridge - demo-first, manual-approval MT5 connector"
input string InpApiBaseUrl="https://YOUR_PROJECT.supabase.co/functions/v1";
input string InpDeviceToken="";
input int InpPollSeconds=5;
input bool InpEnableDemoExecution=false;
input double InpMaxRiskPercent=0.50;
input double InpMaxDailyLossPercent=2.00;
input int InpMaxOpenPositions=3;
bool g_busy=false;
int OnInit(){if(StringLen(InpDeviceToken)<32||InpPollSeconds<3)return INIT_PARAMETERS_INCORRECT;EventSetTimer(InpPollSeconds);Print("PipScope bridge initialized. Order handler disabled in foundation.");return INIT_SUCCEEDED;}
void OnDeinit(const int reason){EventKillTimer();}
void OnTimer(){if(g_busy)return;g_busy=true;SyncHeartbeat();SyncSymbolCatalogue();SyncPositions();if(InpEnableDemoExecution&&AccountInfoInteger(ACCOUNT_TRADE_MODE)==ACCOUNT_TRADE_MODE_DEMO)Print("Demo execution requested; order handler remains disabled until secure protocol is complete.");g_busy=false;}
void SyncHeartbeat(){string payload="{\"terminal_connected\":true,\"trade_allowed\":true,\"account_login\":\""+(string)AccountInfoInteger(ACCOUNT_LOGIN)+"\",\"account_server\":\""+AccountInfoString(ACCOUNT_SERVER)+"\",\"account_currency\":\""+AccountInfoString(ACCOUNT_CURRENCY)+"\"}";PostJson("/bridge-heartbeat",payload);}
void SyncSymbolCatalogue(){int total=SymbolsTotal(true);for(int i=0;i<total;i++){string s=SymbolName(i,true);if(s=="")continue;double bid=SymbolInfoDouble(s,SYMBOL_BID),ask=SymbolInfoDouble(s,SYMBOL_ASK),tick=SymbolInfoDouble(s,SYMBOL_TRADE_TICK_SIZE),tv=SymbolInfoDouble(s,SYMBOL_TRADE_TICK_VALUE),vmin=SymbolInfoDouble(s,SYMBOL_VOLUME_MIN),vmax=SymbolInfoDouble(s,SYMBOL_VOLUME_MAX),step=SymbolInfoDouble(s,SYMBOL_VOLUME_STEP);PrintFormat("PipScope discovered %s bid=%g ask=%g tick=%g/%g volume=%g..%g step=%g",s,bid,ask,tick,tv,vmin,vmax,step);}}
void SyncPositions(){PrintFormat("PipScope read-only position count: %d",PositionsTotal());}
bool PostJson(const string route,const string body){if(StringFind(InpApiBaseUrl,"YOUR_PROJECT")>=0)return false;char data[],result[];string responseHeaders;StringToCharArray(body,data,0,WHOLE_ARRAY,CP_UTF8);string headers="Content-Type: application/json\r\nX-PipScope-Bridge: "+InpDeviceToken+"\r\n";ResetLastError();int code=WebRequest("POST",InpApiBaseUrl+route,headers,4000,data,result,responseHeaders);if(code==-1){PrintFormat("PipScope WebRequest error %d. Allow-list backend host in MT5.",GetLastError());return false;}if(code<200||code>=300){PrintFormat("PipScope API HTTP %d",code);return false;}return true;}
