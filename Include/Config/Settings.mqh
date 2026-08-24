#ifndef __SETTINGS_MQH__
#define __SETTINGS_MQH__

//--- Execution Settings
input group "=== Execution & Safety ==="
input bool   EnableLiveTrading     = true;   // Enable Automated Order Execution
input long   BaseMagicNumber       = 26081800; // Base Magic Number
input int    MaxSpreadPoints       = 30;     // Maximum Allowed Spread (Points)
input int    SlippagePoints        = 10;     // Maximum Slippage (Points)

//--- Risk Management Settings
input group "=== Risk Management ==="
input double RiskPercent           = 0.5;    // Risk Per Trade (% of Equity)
input double DailyDrawdownLimit    = 2.0;    // Max Daily Drawdown Limit (%)
input double WeeklyDrawdownLimit   = 6.0;    // Max Weekly Drawdown Limit (%)
input int    MaxConsecutiveLosses  = 3;      // Max Consecutive Losses Before Pause

//--- Strategy Models & Fallback Hierarchy
input group "=== Strategy Models ==="
input bool   EnableModelSMC        = true;   // Enable Model 1: Smart Money (SMC)
input bool   EnableModelAMD        = true;   // Enable Model 2: AMD Session Cycle
input bool   EnableModelICT        = true;   // Enable Model 3: ICT Displacement & FVG
input double MinRRSMC              = 3.0;    // SMC Minimum Risk-to-Reward
input double MinRRAMD              = 2.5;    // AMD Minimum Risk-to-Reward
input double MinRRICT              = 2.5;    // ICT Minimum Risk-to-Reward

//--- Trade Lifecycle Management
input group "=== Trade Lifecycle Management ==="
input bool   EnableBreakEven       = true;   // Move Stop Loss to Break-Even
input double BreakEvenTriggerRR    = 1.5;    // Move to Break-Even at (X * Risk)

#endif
