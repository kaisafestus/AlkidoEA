#ifndef __ALKIDO_RISK_MANAGER_MQH__
#define __ALKIDO_RISK_MANAGER_MQH__

struct RiskGuardResult
{
   bool Allowed;

   bool DailyLimitPassed;
   bool WeeklyLimitPassed;
   bool ConsecutiveLossLimitPassed;
   bool EquityProtectionPassed;

   double CurrentEquity;
   double DayStartEquity;
   double WeekStartEquity;

   double DailyDrawdownPercent;
   double WeeklyDrawdownPercent;

   int ConsecutiveLosses;

   string Reason;
};

class CRiskManager
{
private:

   double m_dayStartEquity;
   double m_weekStartEquity;

   datetime m_dayStart;
   datetime m_weekStart;

   int m_consecutiveLosses;

   double m_riskPerTrade;
   double m_maxDailyDrawdown;
   double m_maxWeeklyDrawdown;

   int m_maxConsecutiveLosses;

   datetime StartOfDay(datetime value)
   {
      MqlDateTime dt;
      TimeToStruct(value,dt);

      dt.hour=0;
      dt.min=0;
      dt.sec=0;

      return StructToTime(dt);
   }

   datetime StartOfWeek(datetime value)
   {
      MqlDateTime dt;
      TimeToStruct(value,dt);

      /*
         MQL5 day_of_week:
         Sunday = 0
         Monday = 1
         ...
         Saturday = 6

         Trading week starts Monday.
      */

      int daysFromMonday=dt.day_of_week-1;

      if(daysFromMonday<0)
         daysFromMonday=6;

      datetime dayStart=StartOfDay(value);

      return(
         dayStart-
         (daysFromMonday*86400)
      );
   }

   void ResetDailyBaseline()
   {
      datetime now=TimeCurrent();

      datetime start=StartOfDay(now);

      if(
         m_dayStart!=start ||
         m_dayStartEquity<=0.0
      )
      {
         m_dayStart=start;

         m_dayStartEquity=
            AccountInfoDouble(
               ACCOUNT_EQUITY
            );
      }
   }

   void ResetWeeklyBaseline()
   {
      datetime now=TimeCurrent();

      datetime start=StartOfWeek(now);

      if(
         m_weekStart!=start ||
         m_weekStartEquity<=0.0
      )
      {
         m_weekStart=start;

         m_weekStartEquity=
            AccountInfoDouble(
               ACCOUNT_EQUITY
            );
      }
   }

   double CalculateDrawdown(
      double baseline,
      double current)
   {
      if(baseline<=0.0)
         return 100.0;

      if(current>=baseline)
         return 0.0;

      return(
         ((baseline-current)/
          baseline)*
         100.0
      );
   }

public:

   CRiskManager()
   {
      m_dayStartEquity=0.0;
      m_weekStartEquity=0.0;

      m_dayStart=0;
      m_weekStart=0;

      m_consecutiveLosses=0;

      m_riskPerTrade=0.5;
      m_maxDailyDrawdown=2.0;
      m_maxWeeklyDrawdown=6.0;

      m_maxConsecutiveLosses=3;
   }

   void Configure(
      double riskPerTrade=0.5,
      double maxDailyDrawdown=2.0,
      double maxWeeklyDrawdown=6.0,
      int maxConsecutiveLosses=3)
   {
      if(riskPerTrade>0.0)
         m_riskPerTrade=riskPerTrade;

      if(maxDailyDrawdown>0.0)
         m_maxDailyDrawdown=maxDailyDrawdown;

      if(maxWeeklyDrawdown>0.0)
         m_maxWeeklyDrawdown=maxWeeklyDrawdown;

      if(maxConsecutiveLosses>0)
         m_maxConsecutiveLosses=maxConsecutiveLosses;
   }

   bool Initialize()
   {
      double equity=
         AccountInfoDouble(
            ACCOUNT_EQUITY
         );

      if(equity<=0.0)
         return false;

      datetime now=TimeCurrent();

      m_dayStart=StartOfDay(now);
      m_weekStart=StartOfWeek(now);

      m_dayStartEquity=equity;
      m_weekStartEquity=equity;

      m_consecutiveLosses=0;

      return true;
   }

   RiskGuardResult Check()
   {
      RiskGuardResult result;

      result.Allowed=false;

      result.DailyLimitPassed=false;
      result.WeeklyLimitPassed=false;
      result.ConsecutiveLossLimitPassed=false;
      result.EquityProtectionPassed=false;

      result.CurrentEquity=0.0;
      result.DayStartEquity=m_dayStartEquity;
      result.WeekStartEquity=m_weekStartEquity;

      result.DailyDrawdownPercent=0.0;
      result.WeeklyDrawdownPercent=0.0;

      result.ConsecutiveLosses=
         m_consecutiveLosses;

      result.Reason="";

      ResetDailyBaseline();
      ResetWeeklyBaseline();

      result.CurrentEquity=
         AccountInfoDouble(
            ACCOUNT_EQUITY
         );

      result.DayStartEquity=
         m_dayStartEquity;

      result.WeekStartEquity=
         m_weekStartEquity;

      if(result.CurrentEquity<=0.0)
      {
         result.Reason=
            "Invalid account equity";

         return result;
      }

      result.DailyDrawdownPercent=
         CalculateDrawdown(
            m_dayStartEquity,
            result.CurrentEquity
         );

      result.WeeklyDrawdownPercent=
         CalculateDrawdown(
            m_weekStartEquity,
            result.CurrentEquity
         );

      /*
         Daily drawdown protection.
      */

      result.DailyLimitPassed=(
         result.DailyDrawdownPercent<
         m_maxDailyDrawdown
      );

      if(!result.DailyLimitPassed)
      {
         result.Reason=
            "Daily drawdown limit reached";

         return result;
      }

      /*
         Weekly drawdown protection.
      */

      result.WeeklyLimitPassed=(
         result.WeeklyDrawdownPercent<
         m_maxWeeklyDrawdown
      );

      if(!result.WeeklyLimitPassed)
      {
         result.Reason=
            "Weekly drawdown limit reached";

         return result;
      }

      /*
         Consecutive loss protection.
      */

      result.ConsecutiveLossLimitPassed=(
         m_consecutiveLosses<
         m_maxConsecutiveLosses
      );

      if(!result.ConsecutiveLossLimitPassed)
      {
         result.Reason=
            "Consecutive loss limit reached";

         return result;
      }

      /*
         Basic equity protection.
      */

      result.EquityProtectionPassed=(
         result.CurrentEquity>0.0
      );

      if(!result.EquityProtectionPassed)
      {
         result.Reason=
            "Equity protection failed";

         return result;
      }

      result.Allowed=true;

      result.Reason=
         "Risk guard passed";

      return result;
   }

   void RegisterWin()
   {
      m_consecutiveLosses=0;
   }

   void RegisterLoss()
   {
      if(m_consecutiveLosses<
         m_maxConsecutiveLosses)
      {
         m_consecutiveLosses++;
      }
   }

   void RegisterTradeResult(
      double profit)
   {
      if(profit>0.0)
         RegisterWin();
      else if(profit<0.0)
         RegisterLoss();
   }

   double RiskPerTrade()
   {
      return m_riskPerTrade;
   }

   double MaxDailyDrawdown()
   {
      return m_maxDailyDrawdown;
   }

   double MaxWeeklyDrawdown()
   {
      return m_maxWeeklyDrawdown;
   }

   int MaxConsecutiveLosses()
   {
      return m_maxConsecutiveLosses;
   }

   int ConsecutiveLosses()
   {
      return m_consecutiveLosses;
   }
};

#endif
