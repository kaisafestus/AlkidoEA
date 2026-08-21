#ifndef __ALKIDO_STRATEGY_ENGINE_MQH__
#define __ALKIDO_STRATEGY_ENGINE_MQH__

/*
   ALKIDOExpertAI
   Phase 28 - Strategy Aggregation Engine

   Purpose:

   Combine AMD + ICT + SMC + Liquidity + Structure
   into one directional setup.

   IMPORTANT:
   This module DOES NOT place orders.

   It produces a validated strategy candidate which
   is subsequently passed to CTradeValidator.
*/

struct StrategySignal
{
   bool Valid;

   TradeDirection Direction;

   bool H4Bullish;
   bool H4Bearish;

   bool H1Bullish;
   bool H1Bearish;

   bool LiquiditySweepBullish;
   bool LiquiditySweepBearish;

   bool AMDBullish;
   bool AMDBearish;

   bool CHOCHBullish;
   bool CHOCHBearish;

   bool MSSBullish;
   bool MSSBearish;

   bool DisplacementBullish;
   bool DisplacementBearish;

   bool FVGBullish;
   bool FVGBearish;

   bool OrderBlockBullish;
   bool OrderBlockBearish;

   bool PremiumSell;
   bool DiscountBullish;

   double Entry;
   double StopLoss;
   double TakeProfit;

   double RR;

   int ConfirmationScore;

   string Reason;
};

class CStrategyEngine
{
private:

   void Reset(
      StrategySignal &signal)
   {
      signal.Valid=false;

      signal.Direction=
         TRADE_DIRECTION_NONE;

      signal.H4Bullish=false;
      signal.H4Bearish=false;

      signal.H1Bullish=false;
      signal.H1Bearish=false;

      signal.LiquiditySweepBullish=false;
      signal.LiquiditySweepBearish=false;

      signal.AMDBullish=false;
      signal.AMDBearish=false;

      signal.CHOCHBullish=false;
      signal.CHOCHBearish=false;

      signal.MSSBullish=false;
      signal.MSSBearish=false;

      signal.DisplacementBullish=false;
      signal.DisplacementBearish=false;

      signal.FVGBullish=false;
      signal.FVGBearish=false;

      signal.OrderBlockBullish=false;
      signal.OrderBlockBearish=false;

      signal.PremiumSell=false;
      signal.DiscountBullish=false;

      signal.Entry=0.0;
      signal.StopLoss=0.0;
      signal.TakeProfit=0.0;

      signal.RR=0.0;

      signal.ConfirmationScore=0;

      signal.Reason="";
   }

   bool BuildBuySignal(
      StrategySignal &signal)
   {
      /*
         Directional alignment.
      */

      if(!signal.H4Bullish)
         return false;

      if(!signal.H1Bullish)
         return false;

      /*
         AMD + liquidity.
      */

      if(!signal.LiquiditySweepBullish)
         return false;

      if(!signal.AMDBullish)
         return false;

      /*
         Structural confirmation.
      */

      if(!signal.CHOCHBullish)
         return false;

      if(!signal.MSSBullish)
         return false;

      /*
         Displacement and ICT confirmation.
      */

      if(!signal.DisplacementBullish)
         return false;

      if(!signal.FVGBullish)
         return false;

      if(!signal.OrderBlockBullish)
         return false;

      /*
         Long setups should preferably originate
         from discount.
      */

      if(!signal.DiscountBullish)
         return false;

      signal.Direction=
         TRADE_DIRECTION_BUY;

      return true;
   }

   bool BuildSellSignal(
      StrategySignal &signal)
   {
      if(!signal.H4Bearish)
         return false;

      if(!signal.H1Bearish)
         return false;

      if(!signal.LiquiditySweepBearish)
         return false;

      if(!signal.AMDBearish)
         return false;

      if(!signal.CHOCHBearish)
         return false;

      if(!signal.MSSBearish)
         return false;

      if(!signal.DisplacementBearish)
         return false;

      if(!signal.FVGBearish)
         return false;

      if(!signal.OrderBlockBearish)
         return false;

      /*
         Short setups should preferably originate
         from premium.
      */

      if(!signal.PremiumSell)
         return false;

      signal.Direction=
         TRADE_DIRECTION_SELL;

      return true;
   }

   int CalculateScore(
      StrategySignal &signal)
   {
      int score=0;

      if(signal.H4Bullish || signal.H4Bearish)
         score++;

      if(signal.H1Bullish || signal.H1Bearish)
         score++;

      if(
         signal.LiquiditySweepBullish ||
         signal.LiquiditySweepBearish
      )
         score++;

      if(
         signal.AMDBullish ||
         signal.AMDBearish
      )
         score++;

      if(
         signal.CHOCHBullish ||
         signal.CHOCHBearish
      )
         score++;

      if(
         signal.MSSBullish ||
         signal.MSSBearish
      )
         score++;

      if(
         signal.DisplacementBullish ||
         signal.DisplacementBearish
      )
         score++;

      if(
         signal.FVGBullish ||
         signal.FVGBearish
      )
         score++;

      if(
         signal.OrderBlockBullish ||
         signal.OrderBlockBearish
      )
         score++;

      if(
         signal.PremiumSell ||
         signal.DiscountBullish
      )
         score++;

      return score;
   }

public:

   CStrategyEngine()
   {
   }

   StrategySignal Evaluate(
      bool h4Bullish,
      bool h4Bearish,
      bool h1Bullish,
      bool h1Bearish,

      bool liquiditySweepBullish,
      bool liquiditySweepBearish,

      bool amdBullish,
      bool amdBearish,

      bool chochBullish,
      bool chochBearish,

      bool mssBullish,
      bool mssBearish,

      bool displacementBullish,
      bool displacementBearish,

      bool fvgBullish,
      bool fvgBearish,

      bool orderBlockBullish,
      bool orderBlockBearish,

      bool premiumSell,
      bool discountBuy,

      double entry,
      double stopLoss,
      double takeProfit)
   {
      StrategySignal signal;

      Reset(signal);

      signal.H4Bullish=h4Bullish;
      signal.H4Bearish=h4Bearish;

      signal.H1Bullish=h1Bullish;
      signal.H1Bearish=h1Bearish;

      signal.LiquiditySweepBullish=
         liquiditySweepBullish;

      signal.LiquiditySweepBearish=
         liquiditySweepBearish;

      signal.AMDBullish=amdBullish;
      signal.AMDBearish=amdBearish;

      signal.CHOCHBullish=chochBullish;
      signal.CHOCHBearish=chochBearish;

      signal.MSSBullish=mssBullish;
      signal.MSSBearish=mssBearish;

      signal.DisplacementBullish=
         displacementBullish;

      signal.DisplacementBearish=
         displacementBearish;

      signal.FVGBullish=fvgBullish;
      signal.FVGBearish=fvgBearish;

      signal.OrderBlockBullish=
         orderBlockBullish;

      signal.OrderBlockBearish=
         orderBlockBearish;

      signal.PremiumSell=
         premiumSell;

      signal.DiscountBullish=
         discountBuy;

      signal.Entry=entry;
      signal.StopLoss=stopLoss;
      signal.TakeProfit=takeProfit;

      signal.ConfirmationScore=
         CalculateScore(signal);

      /*
         Reject conflicting higher-timeframe bias.
      */

      if(
         h4Bullish &&
         h4Bearish
      )
      {
         signal.Reason=
            "Conflicting H4 bias";

         return signal;
      }

      if(
         h1Bullish &&
         h1Bearish
      )
      {
         signal.Reason=
            "Conflicting H1 bias";

         return signal;
      }

      bool buy=
         BuildBuySignal(signal);

      bool sell=
         BuildSellSignal(signal);

      /*
         Never permit simultaneous directions.
      */

      if(buy && sell)
      {
         signal.Direction=
            TRADE_DIRECTION_NONE;

         signal.Reason=
            "Conflicting BUY and SELL setup";

         return signal;
      }

      if(!buy && !sell)
      {
         signal.Direction=
            TRADE_DIRECTION_NONE;

         signal.Reason=
            "Strategy conditions incomplete";

         return signal;
      }

      if(
         entry<=0.0 ||
         stopLoss<=0.0 ||
         takeProfit<=0.0
      )
      {
         signal.Direction=
            TRADE_DIRECTION_NONE;

         signal.Reason=
            "Invalid trade levels";

         return signal;
      }

      double risk=
         MathAbs(entry-stopLoss);

      double reward=
         MathAbs(takeProfit-entry);

      if(
         risk<=0.0 ||
         reward<=0.0
      )
      {
         signal.Direction=
            TRADE_DIRECTION_NONE;

         signal.Reason=
            "Invalid risk/reward geometry";

         return signal;
      }

      signal.RR=
         reward/risk;

      if(signal.RR<3.0)
      {
         signal.Direction=
            TRADE_DIRECTION_NONE;

         signal.Reason=
            "RR below mandatory 1:3";

         return signal;
      }

      signal.Valid=true;

      signal.Reason=
         "Complete AMD + ICT + SMC setup";

      return signal;
   }

   bool IsValid(
      StrategySignal &signal)
   {
      return signal.Valid;
   }
};

#endif
