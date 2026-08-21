#ifndef __ALKIDO_POSITION_SIZING_MQH__
#define __ALKIDO_POSITION_SIZING_MQH__

struct PositionSizeResult
{
   bool Valid;

   double Equity;
   double RiskPercent;
   double RiskMoney;

   double Entry;
   double StopLoss;
   double StopDistance;

   double TickSize;
   double TickValue;

   double RawVolume;
   double Volume;

   double EstimatedLoss;

   string Reason;
};

class CPositionSizing
{
private:

   void Reset(
      PositionSizeResult &result)
   {
      result.Valid=false;

      result.Equity=0.0;
      result.RiskPercent=0.0;
      result.RiskMoney=0.0;

      result.Entry=0.0;
      result.StopLoss=0.0;
      result.StopDistance=0.0;

      result.TickSize=0.0;
      result.TickValue=0.0;

      result.RawVolume=0.0;
      result.Volume=0.0;

      result.EstimatedLoss=0.0;

      result.Reason="";
   }

   double NormalizeVolume(
      double volume)
   {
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

      if(step<=0.0)
         return 0.0;

      /*
         Always round DOWN so the calculated risk
         never exceeds the requested risk merely
         because of broker volume increments.
      */

      double normalized=
         MathFloor(volume/step)*step;

      /*
         Never increase a calculated position to the broker
         minimum if doing so would exceed the requested risk.

         The caller must reject the setup when the safe
         volume is below the broker minimum.
      */

      if(normalized<minVolume)
         return 0.0;

      if(normalized>maxVolume)
         normalized=maxVolume;

      int digits=0;

      if(step<1.0)
      {
         double value=step;

         while(value<1.0 && digits<8)
         {
            value*=10.0;
            digits++;
         }
      }

      return NormalizeDouble(
         normalized,
         digits
      );
   }

public:

   PositionSizeResult Calculate(
      double entry,
      double stopLoss,
      double riskPercent=0.5)
   {
      PositionSizeResult result;

      Reset(result);

      if(entry<=0.0)
      {
         result.Reason="Invalid entry price";
         return result;
      }

      if(stopLoss<=0.0)
      {
         result.Reason="Invalid stop loss";
         return result;
      }

      if(riskPercent<=0.0)
      {
         result.Reason="Invalid risk percentage";
         return result;
      }

      result.Entry=entry;
      result.StopLoss=stopLoss;

      result.StopDistance=MathAbs(
         entry-stopLoss
      );

      if(result.StopDistance<=0.0)
      {
         result.Reason="Stop distance is zero";
         return result;
      }

      result.Equity=AccountInfoDouble(
         ACCOUNT_EQUITY
      );

      if(result.Equity<=0.0)
      {
         result.Reason="Invalid account equity";
         return result;
      }

      result.RiskPercent=riskPercent;

      result.RiskMoney=
         result.Equity*
         riskPercent/
         100.0;

      if(result.RiskMoney<=0.0)
      {
         result.Reason="Invalid risk amount";
         return result;
      }

      result.TickSize=SymbolInfoDouble(
         _Symbol,
         SYMBOL_TRADE_TICK_SIZE
      );

      result.TickValue=SymbolInfoDouble(
         _Symbol,
         SYMBOL_TRADE_TICK_VALUE_LOSS
      );

      /*
         Some brokers may not provide the loss tick
         value correctly. Fall back to the general
         tick value.
      */

      if(result.TickValue<=0.0)
      {
         result.TickValue=SymbolInfoDouble(
            _Symbol,
            SYMBOL_TRADE_TICK_VALUE
         );
      }

      if(
         result.TickSize<=0.0 ||
         result.TickValue<=0.0
      )
      {
         result.Reason="Invalid symbol tick information";
         return result;
      }

      /*
         Loss per one lot if SL is reached.
      */

      double lossPerLot=
         (result.StopDistance/
          result.TickSize)*
         result.TickValue;

      if(lossPerLot<=0.0)
      {
         result.Reason="Unable to calculate SL loss";
         return result;
      }

      result.RawVolume=
         result.RiskMoney/
         lossPerLot;

      if(result.RawVolume<=0.0)
      {
         result.Reason="Calculated volume is zero";
         return result;
      }

      result.Volume=NormalizeVolume(
         result.RawVolume
      );

      if(result.Volume<=0.0)
      {
         result.Reason="Broker volume normalization failed";
         return result;
      }

      result.EstimatedLoss=
         lossPerLot*
         result.Volume;

      /*
         Never allow normalization to create a position
         whose estimated loss exceeds the requested
         risk amount.
      */

      if(result.EstimatedLoss>result.RiskMoney)
      {
         double step=SymbolInfoDouble(
            _Symbol,
            SYMBOL_VOLUME_STEP
         );

         if(step>0.0)
         {
            result.Volume=
               NormalizeVolume(
                  result.Volume-step
               );

            result.EstimatedLoss=
               lossPerLot*
               result.Volume;
         }
      }

      if(result.Volume<=0.0)
      {
         result.Reason="Safe volume is below broker minimum";
         return result;
      }

      result.Valid=true;
      result.Reason="Position size calculated";

      return result;
   }
};

#endif
