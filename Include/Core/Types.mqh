#ifndef __TYPES_MQH__
#define __TYPES_MQH__

enum MarketBias
{
   BIAS_NEUTRAL = 0,
   BIAS_BULLISH = 1,
   BIAS_BEARISH = -1
};

enum SetupState
{
   WAITING_ACCUMULATION,
   WAITING_MANIPULATION,
   WAITING_CHOCH,
   WAITING_MSS,
   WAITING_FVG,
   WAITING_ENTRY,
   TRADE_ACTIVE,
   COOLDOWN
};

struct SessionData
{
   datetime StartTime;
   datetime EndTime;

   double High;
   double Low;
   double Midpoint;
   double Range;

   bool Valid;
};

struct TradeSetup
{
   bool Valid;

   double Entry;
   double StopLoss;
   double TakeProfit;
   double RiskReward;
};

#endif