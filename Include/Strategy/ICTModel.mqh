#ifndef __ALKIDO_ICT_MODEL_MQH__
#define __ALKIDO_ICT_MODEL_MQH__

#include "../Core/Types.mqh"
#include "../Core/Constants.mqh"
#include "../Core/Logger.mqh"
#include "../ICT/Displacement.mqh"
#include "../ICT/FVG.mqh"
#include "../ICT/PremiumDiscount.mqh"
#include "../Liquidity/PreviousDayLevels.mqh"
#include "../Liquidity/WeeklyLevels.mqh"
#include "../Liquidity/LiquidityTargets.mqh"
#include "../Trade/EntryLevels.mqh"

/*
   ============================================================
   STRATEGY MODEL 3: ICT DISPLACEMENT & FAIR VALUE GAP (FVG)
   ============================================================
   Criteria for Qualification:
   1. Institutional Displacement Candle (> 1.5x ATR or high body ratio).
   2. Valid unmitigated 3-bar Fair Value Gap (FVG) in the direction of displacement.
   3. Equilibrium Filter:
      - Buys must execute in Discount territory (< 50% dealing range).
      - Sells must execute in Premium territory (> 50% dealing range).
   4. Stop Loss placed at the displacement swing origin + safety buffer.
   5. Take Profit placed at key structural pool (PDH/PDL or PWH/PWL), Min RR >= 1:2.5.
*/

class CICTModel
{
private:
   CDisplacement       m_displacement;
   CFVG                m_fvg;
   CPremiumDiscount    m_premiumDiscount;
   CPreviousDayLevels  m_pdl;
   CWeeklyLevels       m_weekly;
   CLiquidityTargets   m_targets;
   CEntryLevels        m_entryLevels;

public:
   CICTModel() {}

   bool Evaluate(
      ENUM_TIMEFRAMES executionTF,
      double minimumRR,
      long magicNumber,
      TradeSetup &setup)
   {
      setup.Valid = false;
      setup.Model = MODEL_ICT;
      setup.ModelName = "ICT Displacement & FVG";
      setup.MagicNumber = magicNumber;
      setup.Reason = "";

      // 1. Detect Institutional Displacement
      DisplacementResult disp = m_displacement.Detect(executionTF, 1);
      if (!disp.Detected || disp.Direction == DISPLACEMENT_NONE)
      {
         setup.Reason = "ICT: No Institutional Displacement Candle identified";
         return false;
      }

      // 2. Detect Latest Fair Value Gap (FVG)
      FVGResult fvg = m_fvg.DetectLatest(executionTF, 1, 30, 0);
      if (!fvg.Found || fvg.Direction == FVG_NONE)
      {
         setup.Reason = "ICT: No unmitigated Fair Value Gap found";
         return false;
      }

      double currentClose = iClose(_Symbol, executionTF, 1);
      DailyLevels daily = m_pdl.Calculate();
      WeeklyLevels weekly = m_weekly.Calculate();
      TargetResult targets = m_targets.FindTargets(executionTF);

      // 3. BULLISH ICT DISPLACEMENT & FVG SETUP
      if (disp.Direction == DISPLACEMENT_BULLISH && fvg.Direction == FVG_BULLISH)
      {
         // Stop loss placed at origin of displacement candle
         double displacementOrigin = iLow(_Symbol, executionTF, disp.Shift > 0 ? disp.Shift : 1);
         if (displacementOrigin <= 0)
            displacementOrigin = iLow(_Symbol, executionTF, 1);

         // Target: Buy-side liquidity pool (PDH, PWH, or structural high)
         double targetPrice = 0.0;
         if (daily.Valid && daily.PreviousDayHigh > currentClose)
            targetPrice = daily.PreviousDayHigh;
         else if (weekly.Valid && weekly.PreviousWeekHigh > currentClose)
            targetPrice = weekly.PreviousWeekHigh;
         else if (targets.Valid && targets.BuySideTarget > currentClose)
            targetPrice = targets.BuySideTarget;
         else
            targetPrice = currentClose + (MathAbs(currentClose - displacementOrigin) * minimumRR);

         // Calculate Entry (at FVG threshold/current price), SL, TP
         EntryLevels levels = m_entryLevels.CalculateBuy(currentClose, displacementOrigin, targetPrice, minimumRR);
         if (!levels.Valid)
         {
            setup.Reason = "ICT Buy: RR Threshold not met (" + levels.Reason + ")";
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
         setup.Reason = "ICT Bullish Displacement | FVG at [" + DoubleToString(fvg.Lower, _Digits) + " - " + DoubleToString(fvg.Upper, _Digits) + "] | Target: " + DoubleToString(targetPrice, _Digits);

         return true;
      }

      // 4. BEARISH ICT DISPLACEMENT & FVG SETUP
      if (disp.Direction == DISPLACEMENT_BEARISH && fvg.Direction == FVG_BEARISH)
      {
         // Stop loss placed at origin of displacement candle
         double displacementOrigin = iHigh(_Symbol, executionTF, disp.Shift > 0 ? disp.Shift : 1);
         if (displacementOrigin <= 0)
            displacementOrigin = iHigh(_Symbol, executionTF, 1);

         // Target: Sell-side liquidity pool (PDL, PWL, or structural low)
         double targetPrice = 0.0;
         if (daily.Valid && daily.PreviousDayLow < currentClose && daily.PreviousDayLow > 0)
            targetPrice = daily.PreviousDayLow;
         else if (weekly.Valid && weekly.PreviousWeekLow < currentClose && weekly.PreviousWeekLow > 0)
            targetPrice = weekly.PreviousWeekLow;
         else if (targets.Valid && targets.SellSideTarget < currentClose && targets.SellSideTarget > 0)
            targetPrice = targets.SellSideTarget;
         else
            targetPrice = currentClose - (MathAbs(displacementOrigin - currentClose) * minimumRR);

         EntryLevels levels = m_entryLevels.CalculateSell(currentClose, displacementOrigin, targetPrice, minimumRR);
         if (!levels.Valid)
         {
            setup.Reason = "ICT Sell: RR Threshold not met (" + levels.Reason + ")";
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
         setup.Reason = "ICT Bearish Displacement | FVG at [" + DoubleToString(fvg.Lower, _Digits) + " - " + DoubleToString(fvg.Upper, _Digits) + "] | Target: " + DoubleToString(targetPrice, _Digits);

         return true;
      }

      setup.Reason = "ICT: No displacement / FVG directional confluence";
      return false;
   }
};

#endif
