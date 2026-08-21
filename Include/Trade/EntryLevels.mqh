#ifndef __ALKIDO_ENTRY_LEVELS_MQH__
#define __ALKIDO_ENTRY_LEVELS_MQH__

enum EntryDirection
{
   ENTRY_NONE = 0,
   ENTRY_BUY = 1,
   ENTRY_SELL = -1
};

struct EntryLevels
{
   bool Valid;

   EntryDirection Direction;

   double Entry;
   double StopLoss;
   double TakeProfit;

   double RiskDistance;
   double RewardDistance;
   double RiskReward;

   double LiquidityTarget;

   string Reason;
};

class CEntryLevels
{
private:

   double NormalizePrice(double price)
   {
      return NormalizeDouble(
         price,
         (int)SymbolInfoInteger(
            _Symbol,
            SYMBOL_DIGITS
         )
      );
   }

public:

   EntryLevels CalculateBuy(
      double entry,
      double sweepLow,
      double targetLiquidity,
      double minimumRR=3.0)
   {
      EntryLevels result;

      result.Valid=false;
      result.Direction=ENTRY_BUY;

      result.Entry=0.0;
      result.StopLoss=0.0;
      result.TakeProfit=0.0;

      result.RiskDistance=0.0;
      result.RewardDistance=0.0;
      result.RiskReward=0.0;

      result.LiquidityTarget=targetLiquidity;
      result.Reason="";

      if(entry<=0.0)
      {
         result.Reason="Invalid BUY entry";
         return result;
      }

      if(sweepLow<=0.0)
      {
         result.Reason="Invalid BUY liquidity sweep";
         return result;
      }

      if(targetLiquidity<=entry)
      {
         result.Reason="BUY target is not above entry";
         return result;
      }

      /*
         BUY SL is placed beyond the liquidity sweep.

         A small price buffer is added using the
         symbol's minimum tick size rather than an
         indicator-derived value.
      */

      double point=SymbolInfoDouble(
         _Symbol,
         SYMBOL_POINT
      );

      if(point<=0.0)
         point=0.00001;

      double buffer=point*2.0;

      double stopLoss=sweepLow-buffer;

      double risk=MathAbs(
         entry-stopLoss
      );

      double reward=MathAbs(
         targetLiquidity-entry
      );

      if(risk<=0.0)
      {
         result.Reason="Invalid BUY risk distance";
         return result;
      }

      double rr=reward/risk;

      result.Entry=NormalizePrice(entry);
      result.StopLoss=NormalizePrice(stopLoss);
      result.TakeProfit=NormalizePrice(targetLiquidity);

      result.RiskDistance=risk;
      result.RewardDistance=reward;
      result.RiskReward=rr;

      if(rr<minimumRR)
      {
         result.Reason="BUY RR below minimum";
         return result;
      }

      result.Valid=true;
      result.Reason="Valid BUY levels";

      return result;
   }

   EntryLevels CalculateSell(
      double entry,
      double sweepHigh,
      double targetLiquidity,
      double minimumRR=3.0)
   {
      EntryLevels result;

      result.Valid=false;
      result.Direction=ENTRY_SELL;

      result.Entry=0.0;
      result.StopLoss=0.0;
      result.TakeProfit=0.0;

      result.RiskDistance=0.0;
      result.RewardDistance=0.0;
      result.RiskReward=0.0;

      result.LiquidityTarget=targetLiquidity;
      result.Reason="";

      if(entry<=0.0)
      {
         result.Reason="Invalid SELL entry";
         return result;
      }

      if(sweepHigh<=0.0)
      {
         result.Reason="Invalid SELL liquidity sweep";
         return result;
      }

      if(targetLiquidity>=entry)
      {
         result.Reason="SELL target is not below entry";
         return result;
      }

      double point=SymbolInfoDouble(
         _Symbol,
         SYMBOL_POINT
      );

      if(point<=0.0)
         point=0.00001;

      double buffer=point*2.0;

      double stopLoss=sweepHigh+buffer;

      double risk=MathAbs(
         stopLoss-entry
      );

      double reward=MathAbs(
         entry-targetLiquidity
      );

      if(risk<=0.0)
      {
         result.Reason="Invalid SELL risk distance";
         return result;
      }

      double rr=reward/risk;

      result.Entry=NormalizePrice(entry);
      result.StopLoss=NormalizePrice(stopLoss);
      result.TakeProfit=NormalizePrice(targetLiquidity);

      result.RiskDistance=risk;
      result.RewardDistance=reward;
      result.RiskReward=rr;

      if(rr<minimumRR)
      {
         result.Reason="SELL RR below minimum";
         return result;
      }

      result.Valid=true;
      result.Reason="Valid SELL levels";

      return result;
   }
};

#endif
