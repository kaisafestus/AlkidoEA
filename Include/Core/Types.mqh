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

enum StrategyModelType
{
   MODEL_NONE = 0,
   MODEL_SMC  = 1,
   MODEL_AMD  = 2,
   MODEL_ICT  = 3
};

enum SetupTradeDirection
{
   SETUP_DIR_NONE = 0,
   SETUP_DIR_BUY  = 1,
   SETUP_DIR_SELL = -1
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
   StrategyModelType Model;
   SetupTradeDirection Direction;

   double Entry;
   double StopLoss;
   double TakeProfit;
   double RiskDistance;
   double RewardDistance;
   double RiskReward;

   long MagicNumber;
   string ModelName;
   string Reason;
   datetime SetupTime;
};

#endif
