#ifndef __CONFLUENCE_ENGINE_MQH__
#define __CONFLUENCE_ENGINE_MQH__

/*
   ALKIDOExpertAI
   Phase 33 - Confluence Engine

   Purpose:

   Combine the major ICT/SMC conditions into one
   directional setup decision.

   This module DOES NOT place trades.

   BUY:
      H4 bullish
      H1 bullish
      bullish liquidity sweep
      bullish FVG
      bullish Order Block
      discount

   SELL:
      H4 bearish
      H1 bearish
      bearish liquidity sweep
      bearish FVG
      bearish Order Block
      premium
*/

enum ConfluenceDirection
{
   CONFLUENCE_NONE = 0,
   CONFLUENCE_BUY  = 1,
   CONFLUENCE_SELL = -1
};

struct ConfluenceResult
{
   bool Valid;

   ConfluenceDirection Direction;

   bool HTFAligned;

   bool SweepFound;
   bool SweepBullish;
   bool SweepBearish;

   bool FVGFound;
   bool FVGBullish;
   bool FVGBearish;

   bool OrderBlockFound;
   bool OrderBlockBullish;
   bool OrderBlockBearish;

   bool PremiumDiscountValid;
   bool DiscountBuy;
   bool PremiumSell;

   int Score;

   string Reason;
};

class CConfluenceEngine
{
private:

   void Reset(
      ConfluenceResult &result)
   {
      result.Valid=false;

      result.Direction=
         CONFLUENCE_NONE;

      result.HTFAligned=false;

      result.SweepFound=false;
      result.SweepBullish=false;
      result.SweepBearish=false;

      result.FVGFound=false;
      result.FVGBullish=false;
      result.FVGBearish=false;

      result.OrderBlockFound=false;
      result.OrderBlockBullish=false;
      result.OrderBlockBearish=false;

      result.PremiumDiscountValid=false;
      result.DiscountBuy=false;
      result.PremiumSell=false;

      result.Score=0;

      result.Reason="";
   }

public:

   /*
      Phase 33 directional evaluation.
   */

   ConfluenceResult Evaluate(
      bool h4Bullish,
      bool h4Bearish,

      bool h1Bullish,
      bool h1Bearish,

      bool sweepBullish,
      bool sweepBearish,

      bool fvgBullish,
      bool fvgBearish,

      bool orderBlockBullish,
      bool orderBlockBearish,

      bool discountBuy,
      bool premiumSell)
   {
      ConfluenceResult result;

      Reset(result);

      /*
         ---------------------------------------------------------
         HTF ALIGNMENT
         ---------------------------------------------------------
      */

      if(
         h4Bullish &&
         h1Bullish
      )
      {
         result.HTFAligned=true;
      }
      else if(
         h4Bearish &&
         h1Bearish
      )
      {
         result.HTFAligned=true;
      }
      else
      {
         result.Reason=
            "HTF bias not aligned";

         return result;
      }

      /*
         ---------------------------------------------------------
         LIQUIDITY
         ---------------------------------------------------------
      */

      result.SweepBullish=sweepBullish;
      result.SweepBearish=sweepBearish;

      result.SweepFound=
         sweepBullish ||
         sweepBearish;

      /*
         ---------------------------------------------------------
         FVG
         ---------------------------------------------------------
      */

      result.FVGBullish=fvgBullish;
      result.FVGBearish=fvgBearish;

      result.FVGFound=
         fvgBullish ||
         fvgBearish;

      /*
         ---------------------------------------------------------
         ORDER BLOCK
         ---------------------------------------------------------
      */

      result.OrderBlockBullish=
         orderBlockBullish;

      result.OrderBlockBearish=
         orderBlockBearish;

      result.OrderBlockFound=
         orderBlockBullish ||
         orderBlockBearish;

      /*
         ---------------------------------------------------------
         PREMIUM / DISCOUNT
         ---------------------------------------------------------
      */

      result.DiscountBuy=discountBuy;
      result.PremiumSell=premiumSell;

      result.PremiumDiscountValid=
         discountBuy ||
         premiumSell;

      /*
         ---------------------------------------------------------
         DIRECTIONAL VALIDATION
         ---------------------------------------------------------
      */

      bool buy=
         h4Bullish &&
         h1Bullish &&
         sweepBullish &&
         fvgBullish &&
         orderBlockBullish &&
         discountBuy;

      bool sell=
         h4Bearish &&
         h1Bearish &&
         sweepBearish &&
         fvgBearish &&
         orderBlockBearish &&
         premiumSell;

      /*
         Never allow conflicting directions.
      */

      if(buy && sell)
      {
         result.Direction=
            CONFLUENCE_NONE;

         result.Reason=
            "Conflicting BUY and SELL confluence";

         return result;
      }

      /*
         ---------------------------------------------------------
         SCORE
         ---------------------------------------------------------
      */

      if(result.HTFAligned)
         result.Score++;

      if(result.SweepFound)
         result.Score++;

      if(result.FVGFound)
         result.Score++;

      if(result.OrderBlockFound)
         result.Score++;

      if(result.PremiumDiscountValid)
         result.Score++;

      /*
         ---------------------------------------------------------
         FINAL RESULT
         ---------------------------------------------------------
      */

      if(buy)
      {
         result.Valid=true;

         result.Direction=
            CONFLUENCE_BUY;

         result.Reason=
            "BUY confluence confirmed";

         return result;
      }

      if(sell)
      {
         result.Valid=true;

         result.Direction=
            CONFLUENCE_SELL;

         result.Reason=
            "SELL confluence confirmed";

         return result;
      }

      result.Direction=
         CONFLUENCE_NONE;

      if(!result.SweepFound)
      {
         result.Reason=
            "Liquidity sweep missing";

         return result;
      }

      if(!result.FVGFound)
      {
         result.Reason=
            "FVG missing";

         return result;
      }

      if(!result.OrderBlockFound)
      {
         result.Reason=
            "Order Block missing";

         return result;
      }

      if(!result.PremiumDiscountValid)
      {
         result.Reason=
            "Premium/Discount condition missing";

         return result;
      }

      result.Reason=
         "Confluence conditions incomplete";

      return result;
   }

   /*
      Legacy compatibility overload.

      Existing code using the original four-condition
      interface will continue to compile.
   */

   ConfluenceResult Evaluate(
      bool htfAligned,
      bool sweepFound,
      bool fvgFound,
      bool orderBlockFound)
   {
      ConfluenceResult result;

      Reset(result);

      result.HTFAligned=
         htfAligned;

      result.SweepFound=
         sweepFound;

      result.FVGFound=
         fvgFound;

      result.OrderBlockFound=
         orderBlockFound;

      if(!htfAligned)
      {
         result.Reason=
            "HTF bias not aligned";

         return result;
      }

      if(!sweepFound)
      {
         result.Reason=
            "Liquidity sweep missing";

         return result;
      }

      if(!fvgFound)
      {
         result.Reason=
            "FVG missing";

         return result;
      }

      if(!orderBlockFound)
      {
         result.Reason=
            "Order block missing";

         return result;
      }

      result.Valid=true;

      result.Direction=
         CONFLUENCE_NONE;

      result.Score=4;

      result.Reason=
         "Basic confluence confirmed";

      return result;
   }
};

#endif
