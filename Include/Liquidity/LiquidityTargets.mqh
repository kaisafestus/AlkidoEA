#ifndef __ALKIDO_LIQUIDITY_TARGETS_MQH__
#define __ALKIDO_LIQUIDITY_TARGETS_MQH__

enum ALKIDOLiquidityTargetType
{
   ALKIDO_TARGET_NONE = 0,
   ALKIDO_TARGET_PDH,
   ALKIDO_TARGET_PDL,
   ALKIDO_TARGET_WEEKLY_HIGH,
   ALKIDO_TARGET_WEEKLY_LOW,
   ALKIDO_TARGET_ASIAN_HIGH,
   ALKIDO_TARGET_ASIAN_LOW,
   ALKIDO_TARGET_LONDON_HIGH,
   ALKIDO_TARGET_LONDON_LOW,
   ALKIDO_TARGET_EQUAL_HIGH,
   ALKIDO_TARGET_EQUAL_LOW,
   ALKIDO_TARGET_SWING_HIGH,
   ALKIDO_TARGET_SWING_LOW
};

struct ALKIDOLiquidityTarget
{
   bool Valid;

   ALKIDOLiquidityTargetType Type;

   double Price;
   double Distance;

   string Name;
};

class CLiquidityTargets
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

   void ResetTarget(
      ALKIDOLiquidityTarget &target)
   {
      target.Valid=false;
      target.Type=ALKIDO_TARGET_NONE;
      target.Price=0.0;
      target.Distance=0.0;
      target.Name="";
   }

   bool IsValidPrice(double price)
   {
      return(price>0.0);
   }

   void ConsiderBuyTarget(
      ALKIDOLiquidityTarget &best,
      ALKIDOLiquidityTargetType type,
      string name,
      double price,
      double entry)
   {
      if(!IsValidPrice(price))
         return;

      if(price<=entry)
         return;

      double distance=price-entry;

      if(!best.Valid || distance<best.Distance)
      {
         best.Valid=true;
         best.Type=type;
         best.Price=NormalizePrice(price);
         best.Distance=distance;
         best.Name=name;
      }
   }

   void ConsiderSellTarget(
      ALKIDOLiquidityTarget &best,
      ALKIDOLiquidityTargetType type,
      string name,
      double price,
      double entry)
   {
      if(!IsValidPrice(price))
         return;

      if(price>=entry)
         return;

      double distance=entry-price;

      if(!best.Valid || distance<best.Distance)
      {
         best.Valid=true;
         best.Type=type;
         best.Price=NormalizePrice(price);
         best.Distance=distance;
         best.Name=name;
      }
   }

public:

   ALKIDOLiquidityTarget FindBuyTarget(
      double entry,
      double pdh,
      double weeklyHigh,
      double asianHigh,
      double londonHigh,
      double equalHigh,
      double swingHigh)
   {
      ALKIDOLiquidityTarget best;

      ResetTarget(best);

      if(entry<=0.0)
         return best;

      ConsiderBuyTarget(
         best,
         ALKIDO_TARGET_PDH,
         "Previous Day High",
         pdh,
         entry
      );

      ConsiderBuyTarget(
         best,
         ALKIDO_TARGET_WEEKLY_HIGH,
         "Weekly High",
         weeklyHigh,
         entry
      );

      ConsiderBuyTarget(
         best,
         ALKIDO_TARGET_ASIAN_HIGH,
         "Asian High",
         asianHigh,
         entry
      );

      ConsiderBuyTarget(
         best,
         ALKIDO_TARGET_LONDON_HIGH,
         "London High",
         londonHigh,
         entry
      );

      ConsiderBuyTarget(
         best,
         ALKIDO_TARGET_EQUAL_HIGH,
         "Equal High",
         equalHigh,
         entry
      );

      ConsiderBuyTarget(
         best,
         ALKIDO_TARGET_SWING_HIGH,
         "Swing High",
         swingHigh,
         entry
      );

      return best;
   }

   ALKIDOLiquidityTarget FindSellTarget(
      double entry,
      double pdl,
      double weeklyLow,
      double asianLow,
      double londonLow,
      double equalLow,
      double swingLow)
   {
      ALKIDOLiquidityTarget best;

      ResetTarget(best);

      if(entry<=0.0)
         return best;

      ConsiderSellTarget(
         best,
         ALKIDO_TARGET_PDL,
         "Previous Day Low",
         pdl,
         entry
      );

      ConsiderSellTarget(
         best,
         ALKIDO_TARGET_WEEKLY_LOW,
         "Weekly Low",
         weeklyLow,
         entry
      );

      ConsiderSellTarget(
         best,
         ALKIDO_TARGET_ASIAN_LOW,
         "Asian Low",
         asianLow,
         entry
      );

      ConsiderSellTarget(
         best,
         ALKIDO_TARGET_LONDON_LOW,
         "London Low",
         londonLow,
         entry
      );

      ConsiderSellTarget(
         best,
         ALKIDO_TARGET_EQUAL_LOW,
         "Equal Low",
         equalLow,
         entry
      );

      ConsiderSellTarget(
         best,
         ALKIDO_TARGET_SWING_LOW,
         "Swing Low",
         swingLow,
         entry
      );

      return best;
   }

   bool MeetsMinimumRR(
      double entry,
      double stopLoss,
      double target,
      double minimumRR=3.0)
   {
      double risk=MathAbs(
         entry-stopLoss
      );

      double reward=MathAbs(
         target-entry
      );

      if(risk<=0.0)
         return false;

      return(
         reward/risk>=minimumRR
      );
   }
};

#endif
