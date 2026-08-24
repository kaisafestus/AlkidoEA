//+------------------------------------------------------------------+
//|                                              ALKIDOExpertAI.mq5  |
//|                             Copyright 2026, ALKIDO Systems Inc.  |
//|                                       https://alkidosystems.com  |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, ALKIDO Systems Inc."
#property link      "https://alkidosystems.com"
#property version   "1.00"
#property strict

//--- Core Framework Includes
#include "../Include/Core/Types.mqh"
#include "../Include/Core/Constants.mqh"
#include "../Include/Core/Logger.mqh"
#include "../Include/Config/Settings.mqh"

//--- Session & Market Phase Analysis
#include "../Include/Sessions/AsianSession.mqh"
#include "../Include/Sessions/LondonSession.mqh"
#include "../Include/Sessions/NewYorkSession.mqh"

//--- Market Structure Engines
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

//--- Liquidity Identification & Sweep Engines
#include "../Include/Liquidity/PreviousDayLevels.mqh"
#include "../Include/Liquidity/WeeklyLevels.mqh"
#include "../Include/Liquidity/EqualHighsLows.mqh"
#include "../Include/Liquidity/LiquidityPools.mqh"
#include "../Include/Liquidity/LiquiditySweep.mqh"
#include "../Include/Liquidity/RealLiquiditySweep.mqh"
#include "../Include/Liquidity/LiquidityTargets.mqh"

//--- ICT Concepts (Displacement, FVG, Order Blocks, Equilibrium)
#include "../Include/ICT/Displacement.mqh"
#include "../Include/ICT/FVG.mqh"
#include "../Include/ICT/PremiumDiscount.mqh"
#include "../Include/ICT/OrderBlocks.mqh"

//--- AMD Session Cycle
#include "../Include/AMD/Accumulation.mqh"
#include "../Include/AMD/Manipulation.mqh"
#include "../Include/AMD/Distribution.mqh"

//--- Risk, Sizing, and Trade Governance
#include "../Include/Risk/PositionSizing.mqh"
#include "../Include/Risk/RiskManager.mqh"
#include "../Include/Trade/TradeIdentity.mqh"
#include "../Include/Trade/Execution.mqh"
#include "../Include/Trade/TradeTransaction.mqh"
#include "../Include/Trade/PositionManager.mqh"

//--- Strategy Architecture: Decoupled Models & Priority Arbiter
#include "../Include/Strategy/SMCModel.mqh"
#include "../Include/Strategy/AMDModel.mqh"
#include "../Include/Strategy/ICTModel.mqh"
#include "../Include/Trade/StrategyRouter.mqh"

//+------------------------------------------------------------------+
//| Global Class Instances                                           |
//+------------------------------------------------------------------+
CAsianSession       AsianSession;
CLondonSession      LondonSession;
CNewYorkSession     NewYorkSession;
CMarketStructure    Structure;
CBOS                BOS;
CCHOCH              CHOCH;
CMSS                MSS;
CSwingDetector      SwingDetector;
CTrendStructure     TrendStructure;
CStructureBreak     StructureBreak;
CSwingHistory       SwingHistory;
CRealCHOCH          RealCHOCH;
CRealMSS            RealMSS;
CHandleHTFBias      HTFBias;
CPreviousDayLevels  PreviousDayLevels;
CWeeklyLevels       WeeklyLevelsEngine;
CEqualHighsLows     EqualHighsLows;
CLiquidityPools     LiquidityPools;
CLiquiditySweep     LiquiditySweep;
CRealLiquiditySweep RealLiquiditySweep;
CLiquidityTargets   LiquidityTargets;
CDisplacement       Displacement;
CFVG                FVG;
CPremiumDiscount    PremiumDiscount;
COrderBlocks        OrderBlocks;
CAccumulation       Accumulation;
CManipulation       Manipulation;
CDistribution       Distribution;

// Governance & Execution
CPositionSizing     PositionSizingEngine;
CRiskManager        RiskManager;
CTradeIdentity      TradeIdentity;
CExecution          ExecutionEngine;
CTradeTransaction   TradeTransactionEngine;
CPositionManager    PositionManager;
CStrategyRouter     StrategyRouter;

// Runtime Tracking State
datetime g_lastM15BarTime = 0;
datetime g_lastStatusLog   = 0;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   // 1. Initialize Risk Management Parameters
   RiskManager.Configure(
      RiskPercent,
      DailyDrawdownLimit,
      WeeklyDrawdownLimit,
      MaxConsecutiveLosses
   );

   if(!RiskManager.Initialize())
   {
      LogInfo("FATAL: Risk Manager initialization failed (Invalid equity baseline).");
      return(INIT_FAILED);
   }

   // 2. Configure Trade Identity & Magic Hierarchy
   TradeIdentity.Configure(BaseMagicNumber);

   // 3. Configure Execution Engine & Safety Switches
   ExecutionEngine.Configure(
      BaseMagicNumber,
      SlippagePoints,
      (double)MaxSpreadPoints,
      EnableLiveTrading
   );

   // 4. Log Initialization Status Banner
   LogInfo("==============================================================");
   LogInfo(EA_NAME + " v" + EA_VERSION + " Initialized Successfully (Headless)");
   LogInfo("Symbol: " + _Symbol + " | Base Magic: " + IntegerToString(BaseMagicNumber));
   LogInfo("Risk Per Trade: " + DoubleToString(RiskPercent, 2) + "% | Daily DD Limit: " + DoubleToString(DailyDrawdownLimit, 2) + "%");
   LogInfo("Execution Mode: " + (EnableLiveTrading ? "LIVE TRADING ACTIVE" : "PAPER AUDIT ONLY"));
   LogInfo("Strategy Priority: Model 1 [SMC: " + (EnableModelSMC ? "ON" : "OFF") + "] -> Model 2 [AMD: " + (EnableModelAMD ? "ON" : "OFF") + "] -> Model 3 [ICT: " + (EnableModelICT ? "ON" : "OFF") + "]");
   LogInfo("Break-Even Protection: " + (EnableBreakEven ? "ENABLED (Trigger " + DoubleToString(BreakEvenTriggerRR, 1) + "R)" : "DISABLED"));
   LogInfo("==============================================================");

   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   LogInfo("EA Shutdown initiated. Deinit Reason Code: " + IntegerToString(reason));
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
   // ================================================================
   // PHASE 1: REAL-TIME POSITION LIFECYCLE MANAGEMENT (EVERY TICK)
   // ================================================================
   if(EnableBreakEven)
   {
      PositionManager.ManageBreakEven(
         BaseMagicNumber,
         BreakEvenTriggerRR,
         SlippagePoints
      );
   }

   // ================================================================
   // PHASE 2: NEW BAR EXECUTION TIMING GUARD (STRICT M15 BAR CLOSE)
   // ================================================================
   datetime currentBarTime = iTime(_Symbol, PERIOD_M15, 0);
   if(currentBarTime <= 0)
      return;

   // If still on the current M15 bar, skip new trade evaluation
   if(currentBarTime == g_lastM15BarTime)
      return;

   // Mark current bar as processed
   g_lastM15BarTime = currentBarTime;

   // Periodic Telemetry Status Logging (Every 5 minutes)
   if(TimeCurrent() - g_lastStatusLog >= 300)
   {
      SessionData asian = AsianSession.Calculate();
      SessionData london = LondonSession.Calculate();

      LogInfo("--- [M15 Bar Close Telemetry: " + TimeToString(currentBarTime, TIME_DATE|TIME_MINUTES) + "] ---");
      if(asian.Valid)
         LogInfo("Asian Range: High=" + DoubleToString(asian.High, _Digits) + " | Low=" + DoubleToString(asian.Low, _Digits));
      if(london.Valid)
         LogInfo("London Range: High=" + DoubleToString(london.High, _Digits) + " | Low=" + DoubleToString(london.Low, _Digits));
      
      g_lastStatusLog = TimeCurrent();
   }

   // ================================================================
   // PHASE 3: RISK MANAGER CAPITAL PROTECTION CHECKS
   // ================================================================
   RiskGuardResult riskCheck = RiskManager.Check();
   if(!riskCheck.Allowed)
   {
      LogInfo("EXECUTION BLOCKED by Risk Manager: " + riskCheck.Reason);
      return;
   }

   // ================================================================
   // PHASE 4: ACTIVE POSITION CONCURRENCY GUARD
   // ================================================================
   int openCount = PositionManager.CountOpenPositions(BaseMagicNumber);
   if(openCount > 0)
   {
      // Maximum 1 active position allowed per symbol for strict capital isolation
      return;
   }

   // ================================================================
   // PHASE 5: STRATEGY PRIORITY ARBITER (SMC -> AMD -> ICT)
   // ================================================================
   TradeSetup setup;
   RouterAudit audit;

   bool setupQualified = StrategyRouter.EvaluatePriorityCascade(
      PERIOD_M15,
      EnableModelSMC,
      EnableModelAMD,
      EnableModelICT,
      MinRRSMC,
      MinRRAMD,
      MinRRICT,
      BaseMagicNumber,
      setup,
      audit
   );

   if(!setupQualified || !setup.Valid)
   {
      // All strategy models rejected current market state - continue monitoring
      return;
   }

   // ================================================================
   // PHASE 6: POSITION SIZING & SAFE ORDER EXECUTION
   // ================================================================
   LogInfo(">>> QUALIFIED SETUP FOUND via " + audit.ExecutedModelName + " <<<");
   LogInfo("Setup: " + (setup.Direction == SETUP_DIR_BUY ? "BUY" : "SELL") + 
           " | Entry: " + DoubleToString(setup.Entry, _Digits) + 
           " | SL: " + DoubleToString(setup.StopLoss, _Digits) + 
           " | TP: " + DoubleToString(setup.TakeProfit, _Digits) + 
           " | Projected RR: " + DoubleToString(setup.RiskReward, 2) + ":1");
   LogInfo("Rationale: " + setup.Reason);

   // Calculate Institutional Position Size based on fractional equity risk
   PositionSizeResult sizeResult = PositionSizingEngine.Calculate(
      setup.Entry,
      setup.StopLoss,
      RiskPercent
   );

   if(!sizeResult.Valid || sizeResult.Volume <= 0.0)
   {
      LogInfo("ORDER REJECTED: Position sizing failed. Reason: " + sizeResult.Reason);
      return;
   }

   LogInfo("Position Sizing: " + DoubleToString(sizeResult.Volume, 2) + " Lots | Calculated Risk: $" + DoubleToString(sizeResult.RiskMoney, 2));

   // Configure execution magic number specific to the winning model
   ExecutionEngine.SetMagicNumber(setup.MagicNumber);

   // Trigger Execution
   string orderComment = "ALKIDO [" + setup.ModelName + "]";
   ExecutionResult execResult;

   if(setup.Direction == SETUP_DIR_BUY)
   {
      execResult = ExecutionEngine.Buy(
         sizeResult.Volume,
         setup.StopLoss,
         setup.TakeProfit,
         orderComment
      );
   }
   else if(setup.Direction == SETUP_DIR_SELL)
   {
      execResult = ExecutionEngine.Sell(
         sizeResult.Volume,
         setup.StopLoss,
         setup.TakeProfit,
         orderComment
      );
   }

   if(execResult.Success)
   {
      LogInfo(">>> TRADE EXECUTED SUCCESSFULLY | Ticket: " + IntegerToString((long)execResult.OrderTicket) + " | Model: " + setup.ModelName + " <<<");
   }
   else
   {
      LogInfo(">>> TRADE EXECUTION FAILED | Reason: " + execResult.Reason + " <<<");
   }
}

//+------------------------------------------------------------------+
//| Trade transaction handler for passive risk tracking              |
//+------------------------------------------------------------------+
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
//+------------------------------------------------------------------+
