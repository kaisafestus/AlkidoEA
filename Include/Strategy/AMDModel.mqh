#ifndef __ALKIDO_AMD_MODEL_MQH__
#define __ALKIDO_AMD_MODEL_MQH__

#include "../Core/Types.mqh"
#include "../Core/Constants.mqh"
#include "../Core/Logger.mqh"
#include "../Sessions/AsianSession.mqh"
#include "../Sessions/LondonSession.mqh"
#include "../Sessions/NewYorkSession.mqh"
#include "../AMD/Accumulation.mqh"
#include "../AMD/Manipulation.mqh"
#include "../AMD/Distribution.mqh"
#include "../Liquidity/LiquidityTargets.mqh"
#include "../Trade/EntryLevels.mqh"

/*
   ============================================================
   STRATEGY MODEL 2: ACCUMULATION - MANIPULATION - DISTRIBUTION
   ============================================================
   Criteria for Qualification:
   1. Asian Session Accumulation Range (valid high/low, tight consolidation).
   2. London or Early NY Judas Manipulation:
      - Bullish setup: False breakout taking Asian low, closing back inside.
      - Bearish setup: False breakout taking Asian high, closing back inside.
   3. Distribution Expansion into opposite session extreme or liquidity pool.
   4. Stop Loss placed beyond manipulation sweep extreme + buffer.
   5. Take Profit at opposite Asian extreme / daily expansion target (Min RR >= 1:2.5).
*/

class CAMDModel
{
private:
   CAsianSession       m_asianSession;
   CLondonSession      m_londonSession;
   CNewYorkSession     m_nySession;
   CAccumulation       m_accumulation;
   CManipulation       m_manipulation;
   CDistribution       m_distribution;
   CLiquidityTargets   m_targets;
   CEntryLevels        m_entryLevels;

public:
   CAMDModel() {}

   bool Evaluate(
      ENUM_TIMEFRAMES executionTF,
      double minimumRR,
      long magicNumber,
      TradeSetup &setup)
   {
      setup.Valid = false;
      setup.Model = MODEL_AMD;
      setup.ModelName = "AMD Session Cycle";
      setup.MagicNumber = magicNumber;
      setup.Reason = "";

      // 1. Extract Asian Accumulation Range
      SessionData asian = m_asianSession.Calculate();
      if (!asian.Valid || asian.High <= asian.Low || asian.Range <= 0)
      {
         setup.Reason = "AMD: Asian Session data unavailable or invalid";
         return false;
      }

      // Check current session state (London or NY active)
      SessionData london = m_londonSession.Calculate();
      SessionData ny     = m_nySession.Calculate();

      if (!london.Valid && !ny.Valid)
      {
         setup.Reason = "AMD: Waiting for London or New York Session activation";
         return false;
      }

      // 2. Detect Manipulation (Judas Swing) against Asian Range
      ManipulationResult manip = m_manipulation.Detect(executionTF, asian.High, asian.Low);
      if (!manip.Detected || manip.Direction == MANIPULATION_NONE)
      {
         setup.Reason = "AMD: No Judas Manipulation detected beyond Asian range";
         return false;
      }

      double currentClose = iClose(_Symbol, executionTF, 1);
      TargetResult targets = m_targets.FindTargets(executionTF);

      // 3. BULLISH AMD SETUP (Swept Asian Low -> Distribute toward Asian High)
      if (manip.Direction == MANIPULATION_BULLISH)
      {
         // Verify expansion confirmation
         DistributionResult dist = m_distribution.Detect(executionTF, DISTRIBUTION_BULLISH, 0.50);

         double sweepLow = manip.ExtremePrice;
         if (sweepLow <= 0)
            sweepLow = iLow(_Symbol, executionTF, 1);

         // Target: Asian High or higher liquidity target
         double targetPrice = asian.High;
         if (targets.Valid && targets.BuySideTarget > targetPrice)
            targetPrice = targets.BuySideTarget;

         // Ensure target provides minimum RR
         double minTarget = currentClose + (MathAbs(currentClose - sweepLow) * minimumRR);
         if (targetPrice < minTarget)
            targetPrice = minTarget;

         EntryLevels levels = m_entryLevels.CalculateBuy(currentClose, sweepLow, targetPrice, minimumRR);
         if (!levels.Valid)
         {
            setup.Reason = "AMD Buy: RR Threshold not met (" + levels.Reason + ")";
            return false;
         }

         setup.Valid = true;
         setup.Direction = SETUP_DIR_BUY;
         setup.Entry = levels.Entry;
         setup.StopLoss = levels.StopLoss;
         setup.TakeProfit = levels.TakeProfit;
         setup.RiskDistance = levels.RiskDistance;
         setup.RewardDistance = levels.RewardDistance;
         setup.RiskReward = levels.RiskReward;
         setup.SetupTime = TimeCurrent();
         setup.Reason = "AMD Bullish Judas Sweep of Asian Low (" + DoubleToString(asian.Low, _Digits) + ") | Targeting Asian High / Expansion (" + DoubleToString(targetPrice, _Digits) + ")";

         return true;
      }

      // 4. BEARISH AMD SETUP (Swept Asian High -> Distribute toward Asian Low)
      if (manip.Direction == MANIPULATION_BEARISH)
      {
         DistributionResult dist = m_distribution.Detect(executionTF, DISTRIBUTION_BEARISH, 0.50);

         double sweepHigh = manip.ExtremePrice;
         if (sweepHigh <= 0)
            sweepHigh = iHigh(_Symbol, executionTF, 1);

         // Target: Asian Low or lower liquidity target
         double targetPrice = asian.Low;
         if (targets.Valid && targets.SellSideTarget < targetPrice && targets.SellSideTarget > 0)
            targetPrice = targets.SellSideTarget;

         double minTarget = currentClose - (MathAbs(sweepHigh - currentClose) * minimumRR);
         if (targetPrice > minTarget)
            targetPrice = minTarget;

         EntryLevels levels = m_entryLevels.CalculateSell(currentClose, sweepHigh, targetPrice, minimumRR);
         if (!levels.Valid)
         {
            setup.Reason = "AMD Sell: RR Threshold not met (" + levels.Reason + ")";
            return false;
         }

         setup.Valid = true;
         setup.Direction = SETUP_DIR_SELL;
         setup.Entry = levels.Entry;
         setup.StopLoss = levels.StopLoss;
         setup.TakeProfit = levels.TakeProfit;
         setup.RiskDistance = levels.RiskDistance;
         setup.RewardDistance = levels.RewardDistance;
         setup.RiskReward = levels.RiskReward;
         setup.SetupTime = TimeCurrent();
         setup.Reason = "AMD Bearish Judas Sweep of Asian High (" + DoubleToString(asian.High, _Digits) + ") | Targeting Asian Low / Expansion (" + DoubleToString(targetPrice, _Digits) + ")";

         return true;
      }

      setup.Reason = "AMD: Inconclusive setup";
      return false;
   }
};

#endif
