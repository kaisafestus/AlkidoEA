#ifndef __ALKIDO_EXECUTION_SAFETY_MQH__
#define __ALKIDO_EXECUTION_SAFETY_MQH__

struct ExecutionSafetyResult
{
   bool Allowed;

   bool TerminalReady;
   bool AlgoTradingEnabled;
   bool SymbolTradeable;
   bool SpreadPassed;
   bool StopsPassed;
   bool VolumePassed;
   bool MarginPassed;
   bool PositionPassed;

   double SpreadPoints;
   double MinimumStopDistance;
   double RequiredMargin;

   string Reason;
};

class CExecutionSafety
{
private:

   void Reset(
      ExecutionSafetyResult &result)
   {
      result.Allowed=false;

      result.TerminalReady=false;
      result.AlgoTradingEnabled=false;
      result.SymbolTradeable=false;
      result.SpreadPassed=false;
      result.StopsPassed=false;
      result.VolumePassed=false;
      result.MarginPassed=false;
      result.PositionPassed=false;

      result.SpreadPoints=0.0;
      result.MinimumStopDistance=0.0;
      result.RequiredMargin=0.0;

      result.Reason="";
   }

   double Point()
   {
      double point=SymbolInfoDouble(
         _Symbol,
         SYMBOL_POINT
      );

      if(point<=0.0)
         point=_Point;

      return point;
   }

   bool IsTradeModeAllowed()
   {
      long mode=SymbolInfoInteger(
         _Symbol,
         SYMBOL_TRADE_MODE
      );

      return(
         mode==SYMBOL_TRADE_MODE_FULL ||
         mode==SYMBOL_TRADE_MODE_LONGONLY ||
         mode==SYMBOL_TRADE_MODE_SHORTONLY
      );
   }

   bool IsVolumeValid(
      double volume)
   {
      if(volume<=0.0)
         return false;

      double minVolume=SymbolInfoDouble(
         _Symbol,
         SYMBOL_VOLUME_MIN
      );

      double maxVolume=SymbolInfoDouble(
         _Symbol,
         SYMBOL_VOLUME_MAX
      );

      double step=SymbolInfoDouble(
         _Symbol,
         SYMBOL_VOLUME_STEP
      );

      if(minVolume<=0.0 ||
         maxVolume<=0.0 ||
         step<=0.0)
         return false;

      if(volume<minVolume)
         return false;

      if(volume>maxVolume)
         return false;

      double steps=MathRound(
         volume/step
      );

      double normalized=steps*step;

      return(
         MathAbs(normalized-volume)
         <=step*0.01
      );
   }

public:

   ExecutionSafetyResult Check(
      ENUM_ORDER_TYPE orderType,
      double volume,
      double entry,
      double stopLoss,
      double takeProfit,
      double maxSpreadPoints=50.0)
   {
      ExecutionSafetyResult result;

      Reset(result);

      /*
         Terminal connection/readiness.
      */

      result.TerminalReady=(
         TerminalInfoInteger(
            TERMINAL_CONNECTED
         )!=0
      );

      if(!result.TerminalReady)
      {
         result.Reason="Terminal is not connected";
         return result;
      }

      /*
         Algo trading permission.
      */

      result.AlgoTradingEnabled=(
         TerminalInfoInteger(
            TERMINAL_TRADE_ALLOWED
         )!=0
      );

      if(!result.AlgoTradingEnabled)
      {
         result.Reason="Algo trading is disabled";
         return result;
      }

      /*
         Symbol trading availability.
      */

      result.SymbolTradeable=IsTradeModeAllowed();

      if(!result.SymbolTradeable)
      {
         result.Reason="Symbol is not tradeable";
         return result;
      }

      /*
         Current bid/ask.
      */

      double bid=SymbolInfoDouble(
         _Symbol,
         SYMBOL_BID
      );

      double ask=SymbolInfoDouble(
         _Symbol,
         SYMBOL_ASK
      );

      double point=Point();

      if(bid<=0.0 ||
         ask<=0.0 ||
         point<=0.0)
      {
         result.Reason="Invalid market prices";
         return result;
      }

      /*
         Spread protection.
      */

      result.SpreadPoints=(
         (ask-bid)/point
      );

      result.SpreadPassed=(
         result.SpreadPoints<=maxSpreadPoints
      );

      if(!result.SpreadPassed)
      {
         result.Reason="Spread exceeds maximum";
         return result;
      }

      /*
         Broker minimum stop distance.
      */

      long stopsLevel=SymbolInfoInteger(
         _Symbol,
         SYMBOL_TRADE_STOPS_LEVEL
      );

      result.MinimumStopDistance=
         (double)stopsLevel*point;

      if(result.MinimumStopDistance<point)
         result.MinimumStopDistance=point;

      /*
         Validate price direction.
      */

      bool directionValid=false;

      if(orderType==ORDER_TYPE_BUY)
      {
         directionValid=(
            stopLoss<entry &&
            takeProfit>entry
         );
      }
      else if(orderType==ORDER_TYPE_SELL)
      {
         directionValid=(
            stopLoss>entry &&
            takeProfit<entry
         );
      }

      if(!directionValid)
      {
         result.Reason="Invalid SL/TP direction";
         return result;
      }

      /*
         Validate broker stop distances.
      */

      double stopDistance=MathAbs(
         entry-stopLoss
      );

      double targetDistance=MathAbs(
         takeProfit-entry
      );

      result.StopsPassed=(
         stopDistance>=result.MinimumStopDistance &&
         targetDistance>=result.MinimumStopDistance
      );

      if(!result.StopsPassed)
      {
         result.Reason="SL/TP violates broker stop distance";
         return result;
      }

      /*
         Validate volume.
      */

      result.VolumePassed=IsVolumeValid(volume);

      if(!result.VolumePassed)
      {
         result.Reason="Invalid trade volume";
         return result;
      }

      /*
         Margin check.
      */

      ENUM_ORDER_TYPE calcType=orderType;

      double price=entry;

      if(calcType==ORDER_TYPE_BUY)
         price=ask;

      if(calcType==ORDER_TYPE_SELL)
         price=bid;

      double margin=0.0;

      if(!OrderCalcMargin(
         calcType,
         _Symbol,
         volume,
         price,
         margin))
      {
         result.Reason="Unable to calculate margin";
         return result;
      }

      result.RequiredMargin=margin;

      double freeMargin=AccountInfoDouble(
         ACCOUNT_MARGIN_FREE
      );

      result.MarginPassed=(
         margin>0.0 &&
         freeMargin>=margin
      );

      if(!result.MarginPassed)
      {
         result.Reason="Insufficient free margin";
         return result;
      }

      /*
         Prevent duplicate positions for the
         same symbol.

         One-position-per-symbol is intentional
         for the first execution version.
      */

      result.PositionPassed=(
         PositionsTotal()==0
      );

      if(!result.PositionPassed)
      {
         result.Reason="Existing position detected";
         return result;
      }

      result.Allowed=true;
      result.Reason="Execution safety checks passed";

      return result;
   }
};

#endif
