#property strict
#property version "1.00"
#property description "XAUUSD trend pullback Expert Advisor for MetaTrader 4"

input ENUM_TIMEFRAMES Timeframe = PERIOD_H1;
input int EmaFastPeriod = 50;
input int EmaSlowPeriod = 200;
input int RsiPeriod = 14;
input int AtrPeriod = 14;
input double AtrStopMultiplier = 2.0;
input double TakeProfitR = 2.0;
input double RiskPercent = 0.5;
input int MaxSpreadPoints = 100;
input int SlippagePoints = 50;
input int MagicNumber = 20260214;
input bool AllowLong = true;
input bool AllowShort = true;

datetime lastBarTime = 0;

int OnInit()
{
   if(EmaFastPeriod <= 0 || EmaSlowPeriod <= EmaFastPeriod || RsiPeriod <= 0 || AtrPeriod <= 0)
      return INIT_PARAMETERS_INCORRECT;
   if(AtrStopMultiplier <= 0.0 || TakeProfitR <= 0.0 || RiskPercent <= 0.0)
      return INIT_PARAMETERS_INCORRECT;
   if(MaxSpreadPoints < 0 || SlippagePoints < 0)
      return INIT_PARAMETERS_INCORRECT;

   lastBarTime = iTime(Symbol(), Timeframe, 0);
   return INIT_SUCCEEDED;
}

void OnTick()
{
   datetime currentBarTime = iTime(Symbol(), Timeframe, 0);
   if(currentBarTime == 0 || currentBarTime == lastBarTime)
      return;
   lastBarTime = currentBarTime;

   if(iBars(Symbol(), Timeframe) < 250 || IsTradeContextBusy() || HasOpenPosition())
      return;

   RefreshRates();

   double point = MarketInfo(Symbol(), MODE_POINT);
   double ask = MarketInfo(Symbol(), MODE_ASK);
   double bid = MarketInfo(Symbol(), MODE_BID);
   if(point <= 0.0 || ask <= 0.0 || bid <= 0.0)
      return;
   if((ask - bid) / point > MaxSpreadPoints)
      return;

   double emaFast = iMA(Symbol(), Timeframe, EmaFastPeriod, 0, MODE_EMA, PRICE_CLOSE, 1);
   double emaSlow = iMA(Symbol(), Timeframe, EmaSlowPeriod, 0, MODE_EMA, PRICE_CLOSE, 1);
   double rsi = iRSI(Symbol(), Timeframe, RsiPeriod, PRICE_CLOSE, 1);
   double atr = iATR(Symbol(), Timeframe, AtrPeriod, 1);
   double signalLow = iLow(Symbol(), Timeframe, 1);
   double signalHigh = iHigh(Symbol(), Timeframe, 1);
   double signalClose = iClose(Symbol(), Timeframe, 1);

   if(emaFast <= 0.0 || emaSlow <= 0.0 || atr <= 0.0)
      return;

   bool longSignal = AllowLong && emaFast > emaSlow && signalLow <= emaFast && signalClose > emaFast && rsi > 50.0;
   bool shortSignal = AllowShort && emaFast < emaSlow && signalHigh >= emaFast && signalClose < emaFast && rsi < 50.0;

   if(!longSignal && !shortSignal)
      return;

   double stopDistance = atr * AtrStopMultiplier;
   double stopLevelDistance = MarketInfo(Symbol(), MODE_STOPLEVEL) * point;
   if(stopDistance < stopLevelDistance)
      stopDistance = stopLevelDistance;
   if(stopDistance <= point)
      return;

   if(longSignal)
      OpenPosition(OP_BUY, ask, stopDistance);
   else if(shortSignal)
      OpenPosition(OP_SELL, bid, stopDistance);
}

bool HasOpenPosition()
{
   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
         continue;
      if(OrderSymbol() == Symbol() && OrderMagicNumber() == MagicNumber &&
         (OrderType() == OP_BUY || OrderType() == OP_SELL))
         return true;
   }
   return false;
}

int LotDigits(double lotStep)
{
   if(lotStep >= 1.0)
      return 0;
   if(lotStep >= 0.1)
      return 1;
   return 2;
}

void OpenPosition(int orderType, double entryPrice, double stopDistance)
{
   int digits = (int)MarketInfo(Symbol(), MODE_DIGITS);
   double point = MarketInfo(Symbol(), MODE_POINT);
   double tickSize = MarketInfo(Symbol(), MODE_TICKSIZE);
   if(tickSize <= 0.0)
      tickSize = point;

   double stopPrice;
   double takeProfit;
   if(orderType == OP_BUY)
   {
      stopPrice = NormalizeDouble(entryPrice - stopDistance, digits);
      takeProfit = NormalizeDouble(entryPrice + stopDistance * TakeProfitR, digits);
   }
   else
   {
      stopPrice = NormalizeDouble(entryPrice + stopDistance, digits);
      takeProfit = NormalizeDouble(entryPrice - stopDistance * TakeProfitR, digits);
   }

   double riskMoney = AccountEquity() * RiskPercent / 100.0;
   double tickValue = MarketInfo(Symbol(), MODE_TICKVALUE);
   if(riskMoney <= 0.0 || tickValue <= 0.0 || tickSize <= 0.0)
      return;

   double lossPerLot = tickValue * stopDistance / tickSize;
   if(lossPerLot <= 0.0)
      return;

   double minLot = MarketInfo(Symbol(), MODE_MINLOT);
   double maxLot = MarketInfo(Symbol(), MODE_MAXLOT);
   double lotStep = MarketInfo(Symbol(), MODE_LOTSTEP);
   if(lotStep <= 0.0)
      lotStep = 0.01;

   double lots = MathFloor((riskMoney / lossPerLot) / lotStep) * lotStep;
   lots = NormalizeDouble(lots, LotDigits(lotStep));
   if(lots > maxLot)
      lots = maxLot;
   if(lots < minLot)
   {
      Print("XAUUSD Trend Pullback: risk is below the minimum lot size");
      return;
   }

   color orderColor = orderType == OP_BUY ? clrBlue : clrRed;
   int ticket = OrderSend(Symbol(), orderType, lots, entryPrice, SlippagePoints,
                          stopPrice, takeProfit, "XAUUSD Trend Pullback", MagicNumber, 0, orderColor);
   if(ticket < 0)
      Print("XAUUSD Trend Pullback: OrderSend error ", GetLastError());
}
