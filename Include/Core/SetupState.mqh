#ifndef __ALKIDO_SETUP_STATE_MQH__
#define __ALKIDO_SETUP_STATE_MQH__

/*
   ALKIDOExpertAI Setup State Machine

   IMPORTANT:
   SetupState is already defined in Types.mqh.

   This module intentionally DOES NOT redefine it.
   It uses the existing SetupState enum.
*/

enum ALKIDOSetupDirection
{
   ALKIDO_DIRECTION_NONE = 0,
   ALKIDO_DIRECTION_BUY  = 1,
   ALKIDO_DIRECTION_SELL = -1
};

struct ALKIDOSetupContext
{
   SetupState State;
   ALKIDOSetupDirection Direction;

   datetime CreatedTime;
   datetime LastUpdateTime;

   double LiquidityLevel;
   double SweepExtreme;
   double MSSLevel;

   double FVGUpper;
   double FVGLower;

   double OBHigh;
   double OBLow;

   double EntryPrice;
   double StopLoss;
   double TakeProfit;

   double RiskReward;

   bool AccumulationConfirmed;
   bool ManipulationConfirmed;
   bool CHOCHConfirmed;
   bool MSSConfirmed;
   bool DisplacementConfirmed;
   bool FVGConfirmed;
   bool OBConfirmed;
   bool RetracementConfirmed;
   bool NewsPassed;
   bool RiskPassed;
};

class CSetupStateMachine
{
private:

   ALKIDOSetupContext m_setup;

public:

   void Reset()
   {
      /*
         Use the existing enum from Types.mqh.
      */

      m_setup.State=WAITING_ACCUMULATION;
      m_setup.Direction=ALKIDO_DIRECTION_NONE;

      m_setup.CreatedTime=0;
      m_setup.LastUpdateTime=0;

      m_setup.LiquidityLevel=0.0;
      m_setup.SweepExtreme=0.0;
      m_setup.MSSLevel=0.0;

      m_setup.FVGUpper=0.0;
      m_setup.FVGLower=0.0;

      m_setup.OBHigh=0.0;
      m_setup.OBLow=0.0;

      m_setup.EntryPrice=0.0;
      m_setup.StopLoss=0.0;
      m_setup.TakeProfit=0.0;

      m_setup.RiskReward=0.0;

      m_setup.AccumulationConfirmed=false;
      m_setup.ManipulationConfirmed=false;
      m_setup.CHOCHConfirmed=false;
      m_setup.MSSConfirmed=false;
      m_setup.DisplacementConfirmed=false;
      m_setup.FVGConfirmed=false;
      m_setup.OBConfirmed=false;
      m_setup.RetracementConfirmed=false;
      m_setup.NewsPassed=false;
      m_setup.RiskPassed=false;
   }

   ALKIDOSetupContext GetContext()
   {
      return m_setup;
   }

   SetupState GetState()
   {
      return m_setup.State;
   }

   ALKIDOSetupDirection GetDirection()
   {
      return m_setup.Direction;
   }

   void SetAccumulation()
   {
      m_setup.State=WAITING_MANIPULATION;
      m_setup.AccumulationConfirmed=true;
      m_setup.LastUpdateTime=TimeCurrent();

      if(m_setup.CreatedTime==0)
         m_setup.CreatedTime=TimeCurrent();
   }

   void SetManipulation(
      ALKIDOSetupDirection direction,
      double liquidity,
      double extreme)
   {
      if(!m_setup.AccumulationConfirmed)
         return;

      m_setup.Direction=direction;

      m_setup.State=WAITING_CHOCH;

      m_setup.ManipulationConfirmed=true;

      m_setup.LiquidityLevel=liquidity;
      m_setup.SweepExtreme=extreme;

      m_setup.LastUpdateTime=TimeCurrent();
   }

   void SetCHOCH()
   {
      if(!m_setup.ManipulationConfirmed)
         return;

      m_setup.State=WAITING_MSS;

      m_setup.CHOCHConfirmed=true;

      m_setup.LastUpdateTime=TimeCurrent();
   }

   void SetMSS(double level)
   {
      if(!m_setup.CHOCHConfirmed)
         return;

      m_setup.State=WAITING_FVG;

      m_setup.MSSConfirmed=true;
      m_setup.MSSLevel=level;

      m_setup.LastUpdateTime=TimeCurrent();
   }

   void SetDisplacement()
   {
      if(!m_setup.MSSConfirmed)
         return;

      /*
         The existing architecture uses WAITING_FVG
         as the next stage after MSS/displacement.
      */

      m_setup.DisplacementConfirmed=true;

      m_setup.State=WAITING_FVG;

      m_setup.LastUpdateTime=TimeCurrent();
   }

   void SetFVG(
      double upper,
      double lower)
   {
      if(!m_setup.MSSConfirmed)
         return;

      m_setup.FVGConfirmed=true;

      m_setup.FVGUpper=upper;
      m_setup.FVGLower=lower;

      m_setup.LastUpdateTime=TimeCurrent();

      if(m_setup.OBConfirmed)
         m_setup.State=WAITING_ENTRY;
   }

   void SetOrderBlock(
      double high,
      double low)
   {
      if(!m_setup.MSSConfirmed)
         return;

      m_setup.OBConfirmed=true;

      m_setup.OBHigh=high;
      m_setup.OBLow=low;

      m_setup.LastUpdateTime=TimeCurrent();

      if(m_setup.FVGConfirmed)
         m_setup.State=WAITING_ENTRY;
   }

   void SetRetracement()
   {
      if(
         !m_setup.FVGConfirmed ||
         !m_setup.OBConfirmed
      )
         return;

      m_setup.RetracementConfirmed=true;

      m_setup.State=WAITING_ENTRY;

      m_setup.LastUpdateTime=TimeCurrent();
   }

   void SetValidation(
      bool newsPassed,
      bool riskPassed)
   {
      m_setup.NewsPassed=newsPassed;
      m_setup.RiskPassed=riskPassed;

      /*
         WAITING_ENTRY is the existing state used by
         the project before actual execution.
      */

      if(
         m_setup.RetracementConfirmed &&
         newsPassed &&
         riskPassed
      )
      {
         m_setup.State=WAITING_ENTRY;
      }
   }

   void SetEntryLevels(
      double entry,
      double stopLoss,
      double takeProfit)
   {
      m_setup.EntryPrice=entry;
      m_setup.StopLoss=stopLoss;
      m_setup.TakeProfit=takeProfit;

      double risk=MathAbs(
         entry-stopLoss
      );

      double reward=MathAbs(
         takeProfit-entry
      );

      if(risk>0.0)
         m_setup.RiskReward=reward/risk;
      else
         m_setup.RiskReward=0.0;
   }

   void SetTradeActive()
   {
      m_setup.State=TRADE_ACTIVE;
      m_setup.LastUpdateTime=TimeCurrent();
   }

   void SetCooldown()
   {
      m_setup.State=COOLDOWN;
      m_setup.LastUpdateTime=TimeCurrent();
   }

   bool IsReady()
   {
      return(
         m_setup.State==WAITING_ENTRY &&
         m_setup.AccumulationConfirmed &&
         m_setup.ManipulationConfirmed &&
         m_setup.CHOCHConfirmed &&
         m_setup.MSSConfirmed &&
         m_setup.DisplacementConfirmed &&
         m_setup.FVGConfirmed &&
         m_setup.OBConfirmed &&
         m_setup.RetracementConfirmed &&
         m_setup.NewsPassed &&
         m_setup.RiskPassed
      );
   }
};

#endif
