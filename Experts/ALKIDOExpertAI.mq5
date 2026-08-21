#property strict

#include "../Include/Core/Types.mqh"
#include "../Include/Core/Constants.mqh"
#include "../Include/Core/Logger.mqh"
#include "../Include/Config/Settings.mqh"
#include "../Include/Sessions/AsianSession.mqh"
#include "../Include/Sessions/LondonSession.mqh"
#include "../Include/Sessions/NewYorkSession.mqh"
#include "../Include/Structure/MarketStructure.mqh"
#include "../Include/Structure/BOS.mqh"
#include "../Include/Structure/CHOCH.mqh"
#include "../Include/Structure/MSS.mqh"
#include "../Include/Structure/SwingDetector.mqh"
#include "../Include/Structure/TrendStructure.mqh"
#include "../Include/Structure/StructureBreak.mqh"
#include "../Include/Structure/SwingHistory.mqh"
#include "../Include/Structure/RealCHOCH.mqh"
#include "../Include/Structure/RealMSS.mqh"
#include "../Include/Structure/HTFBias.mqh"
#include "../Include/Liquidity/PreviousDayLevels.mqh"
#include "../Include/Liquidity/WeeklyLevels.mqh"
#include "../Include/Liquidity/EqualHighsLows.mqh"
#include "../Include/Liquidity/LiquidityPools.mqh"
#include "../Include/Liquidity/LiquiditySweep.mqh"
#include "../Include/Liquidity/RealLiquiditySweep.mqh"
#include "../Include/Liquidity/LiquidityTargets.mqh"
#include "../Include/ICT/Displacement.mqh"
#include "../Include/ICT/FVG.mqh"
#include "../Include/ICT/PremiumDiscount.mqh"
#include "../Include/ICT/OrderBlocks.mqh"
#include "../Include/AMD/Accumulation.mqh"
#include "../Include/AMD/Manipulation.mqh"
#include "../Include/AMD/Distribution.mqh"
#include "../Include/Core/SetupState.mqh"
#include "../Include/Trade/TradeValidator.mqh"
#include "../Include/Trade/StrategyEngine.mqh"
#include "../Include/Trade/EntryLevels.mqh"
#include "../Include/Trade/ExecutionSafety.mqh"
#include "../Include/Trade/ConfluenceEngine.mqh"
#include "../Include/Trade/SetupQualification.mqh"
#include "../Include/Risk/PositionSizing.mqh"
#include "../Include/Risk/RiskManager.mqh"
#include "../Include/Trade/TradeIdentity.mqh"
#include "../Include/Trade/Execution.mqh"
#include "../Include/Trade/TradeTransaction.mqh"


CAsianSession AsianSession;
CLondonSession LondonSession;
CNewYorkSession NewYorkSession;
CMarketStructure Structure;
CBOS BOS;
CCHOCH CHOCH;
CMSS MSS;
CSwingDetector SwingDetector;
CTrendStructure TrendStructure;
CStructureBreak StructureBreak;
CSwingHistory SwingHistory;
CRealCHOCH RealCHOCH;
CRealMSS RealMSS;
CHTFBias HTFBias;
CPreviousDayLevels PreviousDayLevels;
CWeeklyLevels WeeklyLevelsEngine;
CEqualHighsLows EqualHighsLows;
CLiquidityPools LiquidityPools;
CLiquiditySweep LiquiditySweep;
CRealLiquiditySweep RealLiquiditySweep;
CLiquidityTargets LiquidityTargets;
CDisplacement Displacement;
CFVG FVG;
CPremiumDiscount PremiumDiscount;
COrderBlocks OrderBlocks;
CAccumulation Accumulation;
CManipulation Manipulation;
CDistribution Distribution;
CSetupStateMachine SetupMachine;
CTradeValidator TradeValidator;
CStrategyEngine StrategyEngine;
CEntryLevels EntryLevelsEngine;
CExecutionSafety ExecutionSafety;
CConfluenceEngine ConfluenceEngine;
CSetupQualification SetupQualification;
CPositionSizing PositionSizingEngine;
CRiskManager RiskManager;
CTradeTransaction TradeTransactionEngine;
CTradeIdentity TradeIdentity;
CExecution ExecutionEngine;



int OnInit()
{
   if(!RiskManager.Initialize())
   {
      LogInfo("Risk Manager initialization failed");
      return(INIT_FAILED);
   }


   SetupMachine.Reset();
   LogInfo(EA_NAME + " Initialized");
   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason)
{
   LogInfo("EA Shutdown");
}

void OnTick()
{
   SessionData asian = AsianSession.Calculate();
   SessionData london = LondonSession.Calculate();

   static datetime lastLog = 0;

   if(TimeCurrent() - lastLog > 60)
   {
      LogInfo(
         "Asian High=" + DoubleToString(asian.High,_Digits) +
         " Low=" + DoubleToString(asian.Low,_Digits)
      );

      LogInfo(
         "London High=" + DoubleToString(london.High,_Digits) +
         " Low=" + DoubleToString(london.Low,_Digits)
      );

      lastLog = TimeCurrent();
   }
double currentHigh = iHigh(_Symbol, PERIOD_H1, 0);
double previousHigh = iHigh(_Symbol, PERIOD_H1, 1);

if(Structure.IsHigherHigh(currentHigh, previousHigh))
{
   LogInfo("Higher High Detected");
}
SwingResult high=
   SwingDetector.FindSwingHigh(PERIOD_H1);

SwingResult low=
   SwingDetector.FindSwingLow(PERIOD_H1);

if(high.Found)
{
   LogInfo(
      "Swing High: "
      + DoubleToString(high.Price,_Digits)
   );
}

if(low.Found)
{
   LogInfo(
      "Swing Low: "
      + DoubleToString(low.Price,_Digits)
   );
}
SwingResult swingHigh1 =
   SwingDetector.FindSwingHigh(PERIOD_H1,100,3);

SwingResult swingHigh2 =
   SwingDetector.FindSwingHigh(PERIOD_H1,200,3);

if(swingHigh1.Found && swingHigh2.Found)
{
   StructureType highType =
      TrendStructure.ClassifyHigh(
         swingHigh1.Price,
         swingHigh2.Price
      );

   LogInfo(
      "High Structure: "
      + TrendStructure.ToString(highType)
   );
}
double h1Close =
   iClose(_Symbol,PERIOD_H1,1);

SwingResult swingHigh =
   SwingDetector.FindSwingHigh(PERIOD_H1);

if(swingHigh.Found)
{
   if(
      StructureBreak.BullishBOS(
         h1Close,
         swingHigh.Price
      )
   )
   {
      LogInfo("Bullish BOS");
   }
}
SwingPair highs =
   SwingHistory.GetRecentHighs(PERIOD_H1);

if(highs.Latest.Found &&
   highs.Previous.Found)
{
   LogInfo(
      "Latest High="
      + DoubleToString(highs.Latest.Price,_Digits)
   );

   LogInfo(
      "Previous High="
      + DoubleToString(highs.Previous.Price,_Digits)
   );
}




   /*
      ============================================================
      PHASE 29
      REAL H4/H1 PRICE-ACTION BIAS
      ============================================================

      No indicators are used.

      H4 establishes the primary directional structure.
      H1 confirms or rejects the H4 directional context.

      The result is observational at this stage.
      It does NOT execute trades.
   */

   HTFBiasResult h4Bias =
      HTFBias.Analyze(PERIOD_H4);

   HTFBiasResult h1Bias =
      HTFBias.Analyze(PERIOD_H1);

   static datetime lastBiasLog = 0;

   if(TimeCurrent() - lastBiasLog >= 300)
   {
      LogInfo(
         "PHASE29 H4 BIAS="
         + HTFBias.BiasToString(h4Bias.Bias)
         + " | "
         + h4Bias.Reason
      );

      LogInfo(
         "PHASE29 H1 BIAS="
         + HTFBias.BiasToString(h1Bias.Bias)
         + " | "
         + h1Bias.Reason
      );

      /*
         H4/H1 alignment is deliberately logged only.
         Phase 30 will connect this to the strategy engine.
      */

      if(
         h4Bias.Valid &&
         h1Bias.Valid &&
         h4Bias.Bias == h1Bias.Bias
      )
      {
         LogInfo(
            "PHASE29 HTF ALIGNMENT="
            + HTFBias.BiasToString(h4Bias.Bias)
         );
      }
      else
      {
         LogInfo(
            "PHASE29 HTF ALIGNMENT=NONE"
         );
      }

      lastBiasLog = TimeCurrent();
   }

   /*
      ============================================================
      PHASE 29
      REAL LIQUIDITY SWEEP MONITORING
      ============================================================

      Bullish:
         price trades below liquidity
         and closes back above it.

      Bearish:
         price trades above liquidity
         and closes back below it.

      A sweep alone is NOT an entry signal.
   */

   static datetime lastSweepLog = 0;

   if(TimeCurrent() - lastSweepLog >= 300)
   {
      /*
         Asian session liquidity.
      */

      if(asian.Low > 0.0)
      {
         LiquiditySweepResult bullishAsianSweep =
            RealLiquiditySweep.Detect(
               PERIOD_M15,
               asian.Low,
               false,
               1
            );

         if(bullishAsianSweep.Found)
         {
            LogInfo(
               "PHASE29 BULLISH ASIAN LOW SWEEP | Level="
               + DoubleToString(
                  bullishAsianSweep.LiquidityLevel,
                  _Digits
               )
               + " | Extreme="
               + DoubleToString(
                  bullishAsianSweep.SweepExtreme,
                  _Digits
               )
            );
         }
      }

      if(asian.High > 0.0)
      {
         LiquiditySweepResult bearishAsianSweep =
            RealLiquiditySweep.Detect(
               PERIOD_M15,
               asian.High,
               true,
               1
            );

         if(bearishAsianSweep.Found)
         {
            LogInfo(
               "PHASE29 BEARISH ASIAN HIGH SWEEP | Level="
               + DoubleToString(
                  bearishAsianSweep.LiquidityLevel,
                  _Digits
               )
               + " | Extreme="
               + DoubleToString(
                  bearishAsianSweep.SweepExtreme,
                  _Digits
               )
            );
         }
      }

      lastSweepLog = TimeCurrent();
   }


   static datetime lastFVGLog=0;

   if(TimeCurrent()-lastFVGLog>60)
   {
      FVGResult fvg=
         FVG.DetectLatest(PERIOD_M15,1,50,5);

      if(fvg.Found)
      {
         string dir=
            fvg.Direction==FVG_BULLISH
            ? "BULLISH"
            : "BEARISH";

         LogInfo(
            "PHASE30 FVG "
            + dir
            + " Size="
            + DoubleToString(
                 fvg.Size,
                 _Digits
              )
         );
      }

      lastFVGLog=TimeCurrent();
   }

   /*
      ============================================================
      PHASE 30
      ORDER BLOCK DETECTION
      ============================================================
   */

   static datetime lastOBLog=0;

   if(TimeCurrent()-lastOBLog>60)
   {
      OrderBlockResult bullishOB=
         OrderBlocks.FindLatest(
            PERIOD_M15,
            OB_BULLISH
         );

      if(bullishOB.Found)
      {
         LogInfo(
            "PHASE30 BULLISH OB | High="
            + DoubleToString(bullishOB.High,_Digits)
            + " Low="
            + DoubleToString(bullishOB.Low,_Digits)
         );
      }

      OrderBlockResult bearishOB=
         OrderBlocks.FindLatest(
            PERIOD_M15,
            OB_BEARISH
         );

      if(bearishOB.Found)
      {
         LogInfo(
            "PHASE30 BEARISH OB | High="
            + DoubleToString(bearishOB.High,_Digits)
            + " Low="
            + DoubleToString(bearishOB.Low,_Digits)
         );
      }

      lastOBLog=TimeCurrent();
   }


   /*
      ============================================================
      PHASE 33
      PREMIUM / DISCOUNT + CONFLUENCE ENGINE
      ============================================================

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

      This phase DOES NOT execute trades.
      It produces a directional confluence result.
   */

   static datetime lastConfluenceLog=0;

   if(TimeCurrent()-lastConfluenceLog>=60)
   {
      /*
         ---------------------------------------------------------
         HTF ALIGNMENT
         ---------------------------------------------------------
      */

      bool h4Bullish=
         h4Bias.Valid &&
         h4Bias.Bias==HTF_BIAS_BULLISH;

      bool h4Bearish=
         h4Bias.Valid &&
         h4Bias.Bias==HTF_BIAS_BEARISH;

      bool h1Bullish=
         h1Bias.Valid &&
         h1Bias.Bias==HTF_BIAS_BULLISH;

      bool h1Bearish=
         h1Bias.Valid &&
         h1Bias.Bias==HTF_BIAS_BEARISH;


      /*
         ---------------------------------------------------------
         LIQUIDITY SWEEP
         ---------------------------------------------------------
      */

      bool bullishSweep=false;
      bool bearishSweep=false;

      if(asian.Low>0.0)
      {
         LiquiditySweepResult sweep=
            RealLiquiditySweep.Detect(
               PERIOD_M15,
               asian.Low,
               false,
               1
            );

         bullishSweep=sweep.Found;
      }

      if(asian.High>0.0)
      {
         LiquiditySweepResult sweep=
            RealLiquiditySweep.Detect(
               PERIOD_M15,
               asian.High,
               true,
               1
            );

         bearishSweep=sweep.Found;
      }


      /*
         ---------------------------------------------------------
         FVG
         ---------------------------------------------------------
      */

      bool bullishFVG=false;
      bool bearishFVG=false;

      FVGResult latestFVG=
         FVG.DetectLatest(
            PERIOD_M15,
            1,
            50,
            5
         );

      if(latestFVG.Found)
      {
         if(latestFVG.Direction==FVG_BULLISH)
            bullishFVG=true;

         if(latestFVG.Direction==FVG_BEARISH)
            bearishFVG=true;
      }


      /*
         ---------------------------------------------------------
         ORDER BLOCK
         ---------------------------------------------------------
      */

      bool bullishOB=false;
      bool bearishOB=false;

      OrderBlockResult latestBullishOB=
         OrderBlocks.FindLatest(
            PERIOD_M15,
            OB_BULLISH
         );

      OrderBlockResult latestBearishOB=
         OrderBlocks.FindLatest(
            PERIOD_M15,
            OB_BEARISH
         );

      bullishOB=
         latestBullishOB.Found;

      bearishOB=
         latestBearishOB.Found;


      /*
         ---------------------------------------------------------
         PREMIUM / DISCOUNT
         ---------------------------------------------------------

         Asian session range is used as the current dealing
         range for this phase.

         Discount:
            BUY-side environment.

         Premium:
            SELL-side environment.
      */

      bool discountBuy=false;
      bool premiumSell=false;

      if(
         asian.Valid &&
         asian.High>asian.Low
      )
      {
         DealingRange dealingRange=
            PremiumDiscount.Calculate(
               asian.High,
               asian.Low
            );

         if(dealingRange.Valid)
         {
            discountBuy=
               dealingRange.Zone==ZONE_DISCOUNT;

            premiumSell=
               dealingRange.Zone==ZONE_PREMIUM;

            string zone="EQUILIBRIUM";

            if(
               dealingRange.Zone==
               ZONE_DISCOUNT
            )
            {
               zone="DISCOUNT";
            }
            else if(
               dealingRange.Zone==
               ZONE_PREMIUM
            )
            {
               zone="PREMIUM";
            }

            LogInfo(
               "PHASE33 DEALING RANGE="
               + zone
               + " | High="
               + DoubleToString(
                    dealingRange.High,
                    _Digits
                 )
               + " | Low="
               + DoubleToString(
                    dealingRange.Low,
                    _Digits
                 )
               + " | EQ="
               + DoubleToString(
                    dealingRange.Equilibrium,
                    _Digits
                 )
               + " | Price="
               + DoubleToString(
                    dealingRange.CurrentPrice,
                    _Digits
                 )
            );
         }
      }


      /*
         ---------------------------------------------------------
         CONFLUENCE
         ---------------------------------------------------------
      */

      ConfluenceResult confluence=
         ConfluenceEngine.Evaluate(
            h4Bullish,
            h4Bearish,

            h1Bullish,
            h1Bearish,

            bullishSweep,
            bearishSweep,

            bullishFVG,
            bearishFVG,

            bullishOB,
            bearishOB,

            discountBuy,
            premiumSell
         );


      /*
         ---------------------------------------------------------
         SETUP QUALIFICATION
         ---------------------------------------------------------
      */

      SetupQualificationResult qualification=
         SetupQualification.Evaluate(
            confluence
         );


      /*
         ---------------------------------------------------------
         LOG RESULT
         ---------------------------------------------------------
      */

      string direction="NONE";

      if(
         confluence.Direction==
         CONFLUENCE_BUY
      )
      {
         direction="BUY";
      }
      else if(
         confluence.Direction==
         CONFLUENCE_SELL
      )
      {
         direction="SELL";
      }

      LogInfo(
         "PHASE33 CONFLUENCE="
         + direction
         + " | Valid="
         + (confluence.Valid ? "YES" : "NO")
         + " | Score="
         + IntegerToString(
              confluence.Score
           )
         + " | Reason="
         + confluence.Reason
      );

      LogInfo(
         "PHASE33 QUALIFICATION="
         + (qualification.Qualified ? "QUALIFIED" : "REJECTED")
         + " | Reason="
         + qualification.Reason
      );

      lastConfluenceLog=
         TimeCurrent();
   }


}

/*
   ============================================================
   PHASE 24
   MT5 TRADE TRANSACTION HANDLER
   ============================================================

   This handler is intentionally passive.

   It observes completed trade transactions and forwards
   recognized results to the central Risk Manager.

   It does NOT place or modify orders.
*/



void OnTradeTransaction(
   const MqlTradeTransaction &trans,
   const MqlTradeRequest &request,
   const MqlTradeResult &result)
{
   TradeTransactionEngine.Process(
      trans,
      request,
      result,
      RiskManager,
      TradeIdentity
   );

}
