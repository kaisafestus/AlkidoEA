#ifndef __ALKIDO_STRATEGY_ROUTER_MQH__
#define __ALKIDO_STRATEGY_ROUTER_MQH__

#include "../Core/Types.mqh"
#include "../Core/Constants.mqh"
#include "../Core/Logger.mqh"
#include "../Strategy/SMCModel.mqh"
#include "../Strategy/AMDModel.mqh"
#include "../Strategy/ICTModel.mqh"

/*
   ============================================================
   STRATEGY PRIORITY ARBITER & FALLBACK ROUTER
   ============================================================
   Responsibilities:
   - Arbitrates setup evaluation across decoupled strategy models.
   - Prioritizes Model 1 (SMC) -> Fallback 1: Model 2 (AMD) -> Fallback 2: Model 3 (ICT).
   - Prevents conflicts by ensuring one validated setup is chosen per bar.
   - Tags each model with a dedicated Magic Number for distinct tracking.
*/

struct RouterAudit
{
   bool SetupFound;
   StrategyModelType ExecutedModel;
   string ExecutedModelName;
   string SMCStatus;
   string AMDStatus;
   string ICTStatus;
};

class CStrategyRouter
{
private:
   CSMCModel m_smcModel;
   CAMDModel m_amdModel;
   CICTModel m_ictModel;

public:
   CStrategyRouter() {}

   bool EvaluatePriorityCascade(
      ENUM_TIMEFRAMES executionTF,
      bool enableSMC,
      bool enableAMD,
      bool enableICT,
      double minRRSMC,
      double minRRAMD,
      double minRRICT,
      long baseMagic,
      TradeSetup &selectedSetup,
      RouterAudit &audit)
   {
      selectedSetup.Valid = false;
      selectedSetup.Model = MODEL_NONE;
      
      audit.SetupFound = false;
      audit.ExecutedModel = MODEL_NONE;
      audit.ExecutedModelName = "NONE";
      audit.SMCStatus = "Disabled";
      audit.AMDStatus = "Disabled";
      audit.ICTStatus = "Disabled";

      long magicSMC = baseMagic + 100;
      long magicAMD = baseMagic + 200;
      long magicICT = baseMagic + 300;

      // ---------------------------------------------------------
      // 1. EVALUATE PRIMARY MODEL: SMART MONEY CONCEPTS (SMC)
      // ---------------------------------------------------------
      if (enableSMC)
      {
         TradeSetup smcSetup;
         if (m_smcModel.Evaluate(executionTF, minRRSMC, magicSMC, smcSetup) && smcSetup.Valid)
         {
            selectedSetup = smcSetup;
            audit.SetupFound = true;
            audit.ExecutedModel = MODEL_SMC;
            audit.ExecutedModelName = "Model 1: Smart Money (SMC)";
            audit.SMCStatus = "QUALIFIED: " + smcSetup.Reason;
            return true;
         }
         else
         {
            audit.SMCStatus = "Unmet: " + smcSetup.Reason;
         }
      }

      // ---------------------------------------------------------
      // 2. EVALUATE FALLBACK 1: AMD SESSION CYCLE MODEL
      // ---------------------------------------------------------
      if (enableAMD)
      {
         TradeSetup amdSetup;
         if (m_amdModel.Evaluate(executionTF, minRRAMD, magicAMD, amdSetup) && amdSetup.Valid)
         {
            selectedSetup = amdSetup;
            audit.SetupFound = true;
            audit.ExecutedModel = MODEL_AMD;
            audit.ExecutedModelName = "Model 2: AMD Session Cycle (Fallback 1)";
            audit.AMDStatus = "QUALIFIED: " + amdSetup.Reason;
            return true;
         }
         else
         {
            audit.AMDStatus = "Unmet: " + amdSetup.Reason;
         }
      }

      // ---------------------------------------------------------
      // 3. EVALUATE FALLBACK 2: ICT DISPLACEMENT & FVG MODEL
      // ---------------------------------------------------------
      if (enableICT)
      {
         TradeSetup ictSetup;
         if (m_ictModel.Evaluate(executionTF, minRRICT, magicICT, ictSetup) && ictSetup.Valid)
         {
            selectedSetup = ictSetup;
            audit.SetupFound = true;
            audit.ExecutedModel = MODEL_ICT;
            audit.ExecutedModelName = "Model 3: ICT Displacement & FVG (Fallback 2)";
            audit.ICTStatus = "QUALIFIED: " + ictSetup.Reason;
            return true;
         }
         else
         {
            audit.ICTStatus = "Unmet: " + ictSetup.Reason;
         }
      }

      return false;
   }
};

#endif
