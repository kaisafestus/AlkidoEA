#ifndef __ALKIDO_TRADE_VALIDATOR_MQH__
#define __ALKIDO_TRADE_VALIDATOR_MQH__

enum TradeDirection
{
   TRADE_DIRECTION_NONE = 0,
   TRADE_DIRECTION_BUY,
   TRADE_DIRECTION_SELL
};

struct TradeValidation
{
   bool Valid;

   TradeDirection Direction;

   bool SessionValid;
   bool BiasValid;
   bool LiquidityValid;
   bool AMDValid;
   bool CHOCHValid;
   bool MSSValid;
   bool DisplacementValid;
   bool FVGValid;
   bool OrderBlockValid;
   bool PremiumDiscountValid;
   bool NewsValid;
   bool RiskValid;
   bool RRValid;

   double Entry;
   double StopLoss;
   double TakeProfit;
   double RiskDistance;
   double RewardDistance;
   double RR;

   string Reason;
};

class CTradeValidator
{
private:

   void Reset(
      TradeValidation &result)
   {
      result.Valid=false;

      result.Direction=
         TRADE_DIRECTION_NONE;

      result.SessionValid=false;
      result.BiasValid=false;
      result.LiquidityValid=false;
      result.AMDValid=false;
      result.CHOCHValid=false;
      result.MSSValid=false;
      result.DisplacementValid=false;
      result.FVGValid=false;
      result.OrderBlockValid=false;
      result.PremiumDiscountValid=false;
      result.NewsValid=false;
      result.RiskValid=false;
      result.RRValid=false;

      result.Entry=0.0;
      result.StopLoss=0.0;
      result.TakeProfit=0.0;
      result.RiskDistance=0.0;
      result.RewardDistance=0.0;
      result.RR=0.0;

      result.Reason="";
   }

   bool ValidateRR(
      double entry,
      double stopLoss,
      double takeProfit,
      double minimumRR,
      double &rr)
   {
      rr=0.0;

      double risk=
         MathAbs(entry-stopLoss);

      double reward=
         MathAbs(takeProfit-entry);

      if(risk<=0.0 || reward<=0.0)
         return false;

      rr=reward/risk;

      return(rr>=minimumRR);
   }

public:

   TradeValidation Validate(
      TradeDirection direction,
      bool sessionValid,
      bool biasValid,
      bool liquidityValid,
      bool amdValid,
      bool chochValid,
      bool mssValid,
      bool displacementValid,
      bool fvgValid,
      bool orderBlockValid,
      bool premiumDiscountValid,
      bool newsValid,
      bool riskValid,
      double entry,
      double stopLoss,
      double takeProfit,
      double minimumRR=3.0)
   {
      TradeValidation result;

      Reset(result);

      result.Direction=direction;

      result.SessionValid=
         sessionValid;

      result.BiasValid=
         biasValid;

      result.LiquidityValid=
         liquidityValid;

      result.AMDValid=
         amdValid;

      result.CHOCHValid=
         chochValid;

      result.MSSValid=
         mssValid;

      result.DisplacementValid=
         displacementValid;

      result.FVGValid=
         fvgValid;

      result.OrderBlockValid=
         orderBlockValid;

      result.PremiumDiscountValid=
         premiumDiscountValid;

      result.NewsValid=
         newsValid;

      result.RiskValid=
         riskValid;

      result.Entry=entry;
      result.StopLoss=stopLoss;
      result.TakeProfit=takeProfit;

      if(direction==TRADE_DIRECTION_NONE)
      {
         result.Reason=
            "No trade direction";

         return result;
      }

      if(!sessionValid)
      {
         result.Reason=
            "Trading session invalid";

         return result;
      }

      if(!biasValid)
      {
         result.Reason=
            "Higher timeframe bias invalid";

         return result;
      }

      if(!liquidityValid)
      {
         result.Reason=
            "Liquidity condition invalid";

         return result;
      }

      if(!amdValid)
      {
         result.Reason=
            "AMD condition invalid";

         return result;
      }

      if(!chochValid)
      {
         result.Reason=
            "CHOCH confirmation missing";

         return result;
      }

      if(!mssValid)
      {
         result.Reason=
            "MSS confirmation missing";

         return result;
      }

      if(!displacementValid)
      {
         result.Reason=
            "Displacement confirmation missing";

         return result;
      }

      if(!fvgValid)
      {
         result.Reason=
            "FVG confirmation missing";

         return result;
      }

      if(!orderBlockValid)
      {
         result.Reason=
            "Order Block confirmation missing";

         return result;
      }

      if(!premiumDiscountValid)
      {
         result.Reason=
            "Premium/Discount condition invalid";

         return result;
      }

      if(!newsValid)
      {
         result.Reason=
            "News filter blocked trade";

         return result;
      }

      if(!riskValid)
      {
         result.Reason=
            "Risk manager rejected trade";

         return result;
      }

      if(entry<=0.0)
      {
         result.Reason=
            "Invalid entry";

         return result;
      }

      if(stopLoss<=0.0)
      {
         result.Reason=
            "Invalid stop loss";

         return result;
      }

      if(takeProfit<=0.0)
      {
         result.Reason=
            "Invalid take profit";

         return result;
      }

      result.RiskDistance=
         MathAbs(entry-stopLoss);

      result.RewardDistance=
         MathAbs(takeProfit-entry);

      if(!ValidateRR(
         entry,
         stopLoss,
         takeProfit,
         minimumRR,
         result.RR))
      {
         result.Reason=
            "Risk-to-reward below minimum 1:3";

         return result;
      }

      result.RRValid=true;

      /*
         Every mandatory condition has now passed.
      */

      result.Valid=true;

      result.Reason=
         "ALL TRADE VALIDATION CONDITIONS PASSED";

      return result;
   }

   bool IsValid(
      TradeValidation &validation)
   {
      return validation.Valid;
   }

   string DirectionToString(
      TradeDirection direction)
   {
      if(direction==TRADE_DIRECTION_BUY)
         return "BUY";

      if(direction==TRADE_DIRECTION_SELL)
         return "SELL";

      return "NONE";
   }
};

#endif
