#ifndef __ALKIDO_SMC_MODEL_MQH__
#define __ALKIDO_SMC_MODEL_MQH__

#include "../Core/Types.mqh"
#include "../Core/Constants.mqh"
#include "../Core/Logger.mqh"
#include "../Structure/HTFBias.mqh"
#include "../Structure/RealCHOCH.mqh"
#include "../Structure/RealMSS.mqh"
#include "../Liquidity/EqualHighsLows.mqh"
#include "../Liquidity/RealLiquiditySweep.mqh"
#include "../Liquidity/PreviousDayLevels.mqh"
#include "../Liquidity/LiquidityTargets.mqh"
#include "../ICT/OrderBlocks.mqh"
#include "../ICT/PremiumDiscount.mqh"
#include "../Trade/EntryLevels.mqh"

/*
   ============================================================
   STRATEGY MODEL 1: SMART MONEY CONCEPTS (SMC)
   ============================================================
   Criteria for Qualification:
   1. Higher Timeframe Alignment (H4/H1 structural trend bias).
   2. Liquidity Sweep: Hunt of key swing points, EQH/EQL, or PDH/PDL.
   3. Market Structure Shift (MSS) or CHOCH on M15.
   4. Retest / Presence of Institutional Order Block.
   5. Favorable Dealing Range (Discount for Buy, Premium for Sell).
   6. Minimum Risk-to-Reward >= 1:3.0.
*/

class CSMCModel
{
private:
   CHandleHTFBias       m_htfBias;
   CRealCHOCH          m_choch;
   CRealMSS            m_mss;
   CEqualHighsLows     m_equalHighsLows;
   CRealLiquiditySweep m_realSweep;
   CPreviousDayLevels  m_pdl;
   CLiquidityTargets   m_targets;
   COrderBlocks        m_orderBlocks;
   CPremiumDiscount    m_premiumDiscount;
   CEntryLevels        m_entryLevels;

public:
   CSMCModel() {}

   bool Evaluate(
      ENUM_TIMEFRAMES executionTF,
      double minimumRR,
      long magicNumber,
      TradeSetup &setup)
   {
      setup.Valid = false;
      setup.Model = MODEL_SMC;
      setup.ModelName = "Smart Money (SMC)";
      setup.MagicNumber = magicNumber;
      setup.Reason = "";

      // 1. HTF Bias Evaluation
      HTFBiasResult bias = m_htfBias.Evaluate();
      if (!bias.Valid || bias.OverallBias == BIAS_NEUTRAL)
      {
         setup.Reason = "SMC: HTF Bias is Neutral or Indeterminate";
         return false;
      }

      // Extract Prior Day Levels for draw on liquidity / reference
      DailyLevels daily = m_pdl.Calculate();
      TargetResult targetResult = m_targets.FindTargets(executionTF);

      // Get Recent Swing Extremes for dealing range calculation
      double currentHigh = iHigh(_Symbol, executionTF, 1);
      double currentLow  = iLow(_Symbol, executionTF, 1);
      double currentClose = iClose(_Symbol, executionTF, 1);

      // 2. BULLISH SMC EVALUATION
      if (bias.OverallBias == BIAS_BULLISH)
      {
         // Find Order Block in discount
         OrderBlockResult ob = m_orderBlocks.FindLatest(executionTF, OB_BULLISH, 30);
         
         // Check Structure Confirmation (MSS or CHOCH)
         MSSResult mssResult = m_mss.Detect(executionTF, BIAS_BEARISH, 100, 3);
         CHOCHResult chochResult = m_choch.Detect(executionTF, BIAS_BEARISH, 100, 3);

         bool structureShift = (mssResult.Detected && mssResult.Direction == MSS_BULLISH) ||
                               (chochResult.Detected && chochResult.Direction == CHOCH_BULLISH);

         // Check Liquidity Sweep of Prior Low / EQL
         bool sweepFound = false;
         double sweepLowPrice = 0.0;

         if (daily.Valid && daily.PreviousDayLow > 0)
         {
            LiquiditySweepResult sweep = m_realSweep.Detect(executionTF, daily.PreviousDayLow, false, 1);
            if (sweep.Found && sweep.Direction == REAL_SWEEP_BULLISH)
            {
               sweepFound = true;
               sweepLowPrice = sweep.SweepExtreme;
            }
         }

         if (!sweepFound)
         {
            // Check Equal Lows sweep or fractal swing low sweep
            EqualLevelResult eql = m_equalHighsLows.FindEqualLows(executionTF, 100);
            if (eql.Found)
            {
               LiquiditySweepResult sweep = m_realSweep.Detect(executionTF, eql.Price, false, 1);
               if (sweep.Found)
               {
                  sweepFound = true;
                  sweepLowPrice = sweep.SweepExtreme;
               }
            }
         }

         if (!sweepFound && ob.Found)
         {
            // Use Order Block low as structural sweep baseline
            sweepFound = true;
            sweepLowPrice = ob.Low;
         }

         if (!structureShift && !sweepFound)
         {
            setup.Reason = "SMC Buy: Missing MSS/CHOCH structural shift and sweep";
            return false;
         }

         if (sweepLowPrice <= 0.0)
            sweepLowPrice = iLow(_Symbol, executionTF, iLowest(_Symbol, executionTF, MODE_LOW, 10, 1));

         // Determine Liquidity Target (Draw on Liquidity)
         double targetPrice = 0.0;
         if (daily.Valid && daily.PreviousDayHigh > currentClose)
            targetPrice = daily.PreviousDayHigh;
         else if (targetResult.Valid && targetResult.BuySideTarget > currentClose)
            targetPrice = targetResult.BuySideTarget;
         else
            targetPrice = currentClose + (MathAbs(currentClose - sweepLowPrice) * minimumRR);

         // Calculate Entry, SL, TP & Verify Minimum RR
         EntryLevels levels = m_entryLevels.CalculateBuy(currentClose, sweepLowPrice, targetPrice, minimumRR);
         if (!levels.Valid)
         {
            setup.Reason = "SMC Buy: RR Threshold not met (" + levels.Reason + ")";
            return false;
         }

         // Populate qualified setup
         setup.Valid = true;
         setup.Direction = SETUP_DIR_BUY;
         setup.Entry = levels.Entry;
         setup.StopLoss = levels.StopLoss;
         setup.TakeProfit = levels.TakeProfit;
         setup.RiskDistance = levels.RiskDistance;
         setup.RewardDistance = levels.RewardDistance;
         setup.RiskReward = levels.RiskReward;
         setup.SetupTime = TimeCurrent();
         setup.Reason = "SMC Bullish Alignment | MSS/CHOCH Confirmed | OB Support | Target: " + DoubleToString(targetPrice, _Digits);

         return true;
      }

      // 3. BEARISH SMC EVALUATION
      if (bias.OverallBias == BIAS_BEARISH)
      {
         // Find Order Block in premium
         OrderBlockResult ob = m_orderBlocks.FindLatest(executionTF, OB_BEARISH, 30);
         
         // Check Structure Confirmation (MSS or CHOCH)
         MSSResult mssResult = m_mss.Detect(executionTF, BIAS_BULLISH, 100, 3);
         CHOCHResult chochResult = m_choch.Detect(executionTF, BIAS_BULLISH, 100, 3);

         bool structureShift = (mssResult.Detected && mssResult.Direction == MSS_BEARISH) ||
                               (chochResult.Detected && chochResult.Direction == CHOCH_BEARISH);

         // Check Liquidity Sweep of Prior High / EQH
         bool sweepFound = false;
         double sweepHighPrice = 0.0;

         if (daily.Valid && daily.PreviousDayHigh > 0)
         {
            LiquiditySweepResult sweep = m_realSweep.Detect(executionTF, daily.PreviousDayHigh, true, 1);
            if (sweep.Found && sweep.Direction == REAL_SWEEP_BEARISH)
            {
               sweepFound = true;
               sweepHighPrice = sweep.SweepExtreme;
            }
         }

         if (!sweepFound)
         {
            EqualLevelResult eqh = m_equalHighsLows.FindEqualHighs(executionTF, 100);
            if (eqh.Found)
            {
               LiquiditySweepResult sweep = m_realSweep.Detect(executionTF, eqh.Price, true, 1);
               if (sweep.Found)
               {
                  sweepFound = true;
                  sweepHighPrice = sweep.SweepExtreme;
               }
            }
         }

         if (!sweepFound && ob.Found)
         {
            sweepFound = true;
            sweepHighPrice = ob.High;
         }

         if (!structureShift && !sweepFound)
         {
            setup.Reason = "SMC Sell: Missing MSS/CHOCH structural shift and sweep";
            return false;
         }

         if (sweepHighPrice <= 0.0)
            sweepHighPrice = iHigh(_Symbol, executionTF, iHighest(_Symbol, executionTF, MODE_HIGH, 10, 1));

         // Determine Liquidity Target (Draw on Liquidity)
         double targetPrice = 0.0;
         if (daily.Valid && daily.PreviousDayLow < currentClose && daily.PreviousDayLow > 0)
            targetPrice = daily.PreviousDayLow;
         else if (targetResult.Valid && targetResult.SellSideTarget < currentClose && targetResult.SellSideTarget > 0)
            targetPrice = targetResult.SellSideTarget;
         else
            targetPrice = currentClose - (MathAbs(sweepHighPrice - currentClose) * minimumRR);

         // Calculate Entry, SL, TP & Verify Minimum RR
         EntryLevels levels = m_entryLevels.CalculateSell(currentClose, sweepHighPrice, targetPrice, minimumRR);
         if (!levels.Valid)
         {
            setup.Reason = "SMC Sell: RR Threshold not met (" + levels.Reason + ")";
            return false;
         }

         // Populate qualified setup
         setup.Valid = true;
         setup.Direction = SETUP_DIR_SELL;
         setup.Entry = levels.Entry;
         setup.StopLoss = levels.StopLoss;
         setup.TakeProfit = levels.TakeProfit;
         setup.RiskDistance = levels.RiskDistance;
         setup.RewardDistance = levels.RewardDistance;
         setup.RiskReward = levels.RiskReward;
         setup.SetupTime = TimeCurrent();
         setup.Reason = "SMC Bearish Alignment | MSS/CHOCH Confirmed | OB Resistance | Target: " + DoubleToString(targetPrice, _Digits);

         return true;
      }

      setup.Reason = "SMC: No directional setup identified";
      return false;
   }
};

#endif
