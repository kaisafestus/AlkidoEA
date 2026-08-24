import { useState } from 'react';
import { 
  ShieldCheck, 
  Layers, 
  Cpu, 
  GitFork, 
  CheckCircle2, 
  Code2, 
  FileCode, 
  TrendingUp, 
  Activity,
  Terminal,
  BookOpen,
  ArrowRight,
  Sliders,
  DollarSign,
  AlertCircle
} from 'lucide-react';

interface FileItem {
  name: string;
  path: string;
  category: string;
  description: string;
  status: 'Ready' | 'Core' | 'Active';
}

const fileModules: FileItem[] = [
  { name: 'ALKIDOExpertAI.mq5', path: '/Experts/ALKIDOExpertAI.mq5', category: 'Expert Entry', description: 'Main EA engine connecting Bar-Close Timing Guard, Risk Manager, Strategy Router, Position Sizing, and Order Execution.', status: 'Ready' },
  { name: 'StrategyRouter.mqh', path: '/Include/Trade/StrategyRouter.mqh', category: 'Strategy Arbiter', description: 'Priority Router arbitrating setup execution: Model 1 (SMC) -> Fallback 1: Model 2 (AMD) -> Fallback 2: Model 3 (ICT).', status: 'Ready' },
  { name: 'SMCModel.mqh', path: '/Include/Strategy/SMCModel.mqh', category: 'Strategy Model', description: 'Model 1: Smart Money Concepts evaluating HTF Bias, Liquidity Sweep, MSS/CHOCH, and Order Blocks (Min RR >= 1:3.0).', status: 'Ready' },
  { name: 'AMDModel.mqh', path: '/Include/Strategy/AMDModel.mqh', category: 'Strategy Model', description: 'Model 2: Accumulation-Manipulation-Distribution evaluating Asian Range, Judas Swings, and London/NY Expansion (Min RR >= 1:2.5).', status: 'Ready' },
  { name: 'ICTModel.mqh', path: '/Include/Strategy/ICTModel.mqh', category: 'Strategy Model', description: 'Model 3: ICT Displacement & Fair Value Gap (FVG) evaluating institutional displacement, imbalances, and discount/premium (Min RR >= 1:2.5).', status: 'Ready' },
  { name: 'PositionManager.mqh', path: '/Include/Trade/PositionManager.mqh', category: 'Trade Lifecycle', description: 'Active position lifecycle manager automating Break-Even Stop Loss protection and position count verification.', status: 'Ready' },
  { name: 'Execution.mqh', path: '/Include/Trade/Execution.mqh', category: 'Trade', description: 'MQL5 CTrade wrapper with dynamic magic assignment, spread filter, slippage control, and order dispatch.', status: 'Ready' },
  { name: 'Types.mqh', path: '/Include/Core/Types.mqh', category: 'Core', description: 'Enums for Market Bias, Setup State, StrategyModelType, and TradeSetup structs.', status: 'Ready' },
  { name: 'Constants.mqh', path: '/Include/Core/Constants.mqh', category: 'Core', description: 'Global magic numbers (SMC 26081801, AMD 26081802, ICT 26081803), versioning, and RR constants.', status: 'Ready' },
  { name: 'Settings.mqh', path: '/Include/Config/Settings.mqh', category: 'Config', description: 'User input parameters for risk %, drawdown caps, model toggles, and Break-Even trigger.', status: 'Ready' },
  { name: 'Logger.mqh', path: '/Include/Core/Logger.mqh', category: 'Core', description: 'High-speed headless trade logging to MT5 journal and diagnostics file.', status: 'Ready' },
  { name: 'PositionSizing.mqh', path: '/Include/Risk/PositionSizing.mqh', category: 'Risk', description: 'Institutional lot sizing calculating volume from account equity, risk %, and stop loss distance.', status: 'Ready' },
  { name: 'RiskManager.mqh', path: '/Include/Risk/RiskManager.mqh', category: 'Risk', description: 'Hard daily loss limits, weekly drawdown protection, consecutive loss circuit breakers, and equity baseline.', status: 'Ready' },
  { name: 'TradeTransaction.mqh', path: '/Include/Trade/TradeTransaction.mqh', category: 'Trade', description: 'Passive deal observer updating realized P&L and consecutive loss statistics.', status: 'Ready' },
  { name: 'TradeIdentity.mqh', path: '/Include/Trade/TradeIdentity.mqh', category: 'Trade', description: 'Multi-magic symbol filtering identifying ALKIDO family orders and deals.', status: 'Ready' },
  { name: 'AsianSession.mqh', path: '/Include/Sessions/AsianSession.mqh', category: 'Sessions', description: 'Calculates Asian accumulation session high, low, midpoint, and range.', status: 'Ready' },
  { name: 'LondonSession.mqh', path: '/Include/Sessions/LondonSession.mqh', category: 'Sessions', description: 'Calculates London session expansion and manipulation windows.', status: 'Ready' },
  { name: 'NewYorkSession.mqh', path: '/Include/Sessions/NewYorkSession.mqh', category: 'Sessions', description: 'Calculates New York session overlap and continuation phases.', status: 'Ready' },
  { name: 'HTFBias.mqh', path: '/Include/Structure/HTFBias.mqh', category: 'Structure', description: 'Computes higher timeframe (H4/H1) structural alignment without lagging indicators.', status: 'Ready' },
  { name: 'RealMSS.mqh', path: '/Include/Structure/RealMSS.mqh', category: 'Structure', description: 'Identifies Market Structure Shifts accompanied by institutional displacement.', status: 'Ready' },
  { name: 'RealCHOCH.mqh', path: '/Include/Structure/RealCHOCH.mqh', category: 'Structure', description: 'Detects initial Change of Character shifts against the prevailing intermediate trend.', status: 'Ready' },
  { name: 'RealLiquiditySweep.mqh', path: '/Include/Liquidity/RealLiquiditySweep.mqh', category: 'Liquidity', description: 'Validates wick-only penetrations of swing highs/lows with candle close back inside.', status: 'Ready' },
  { name: 'OrderBlocks.mqh', path: '/Include/ICT/OrderBlocks.mqh', category: 'ICT', description: 'Scans institutional order blocks formed prior to high-momentum breaks.', status: 'Ready' },
  { name: 'FVG.mqh', path: '/Include/ICT/FVG.mqh', category: 'ICT', description: 'Detects 3-bar Fair Value Gaps and monitors real-time mitigation.', status: 'Ready' },
  { name: 'Displacement.mqh', path: '/Include/ICT/Displacement.mqh', category: 'ICT', description: 'Measures institutional candle volume, body-to-range ratios, and ATR expansion.', status: 'Ready' },
  { name: 'PremiumDiscount.mqh', path: '/Include/ICT/PremiumDiscount.mqh', category: 'ICT', description: 'Calculates 50% equilibrium dealing range for discount buy and premium sell filtering.', status: 'Ready' },
];

export default function App() {
  const [activeTab, setActiveTab] = useState<'overview' | 'models' | 'arbiter' | 'inventory' | 'deployment'>('overview');
  const [selectedCategory, setSelectedCategory] = useState<string>('All');

  const categories = ['All', 'Expert Entry', 'Strategy Arbiter', 'Strategy Model', 'Trade Lifecycle', 'Trade', 'Risk', 'Structure', 'Liquidity', 'Sessions', 'ICT', 'Config', 'Core'];

  const filteredFiles = selectedCategory === 'All' 
    ? fileModules 
    : fileModules.filter(f => f.category === selectedCategory);

  return (
    <div className="min-h-screen bg-slate-950 text-slate-100 flex flex-col font-sans">
      {/* Top Header */}
      <header className="border-b border-slate-800 bg-slate-900/60 backdrop-blur px-6 py-4 sticky top-0 z-50">
        <div className="max-w-7xl mx-auto flex flex-col md:flex-row md:items-center justify-between gap-4">
          <div className="flex items-center space-x-3">
            <div className="p-2.5 bg-emerald-500/10 border border-emerald-500/30 rounded-xl text-emerald-400">
              <Cpu className="w-6 h-6" />
            </div>
            <div>
              <div className="flex items-center space-x-2">
                <h1 className="text-xl font-bold tracking-tight text-white">ALKIDO Expert AI</h1>
                <span className="text-xs px-2 py-0.5 rounded-full bg-emerald-500/20 text-emerald-300 border border-emerald-500/40 font-mono">
                  v1.0.0 Production MQL5
                </span>
              </div>
              <p className="text-xs text-slate-400">
                Institutional Algorithmic Trading Architecture: Decoupled SMC, AMD &amp; ICT Multi-Model Strategy Router
              </p>
            </div>
          </div>

          <div className="flex items-center gap-2">
            <div className="px-3 py-1.5 rounded-lg bg-emerald-500/10 border border-emerald-500/30 text-xs flex items-center gap-2 text-emerald-300">
              <ShieldCheck className="w-4 h-4 text-emerald-400" />
              <span>Full Strategy Router Connected</span>
            </div>
            <div className="px-3 py-1.5 rounded-lg bg-slate-800/80 border border-slate-700 text-xs flex items-center gap-2 text-slate-300">
              <Terminal className="w-4 h-4 text-sky-400" />
              <span>Zero-UI Headless MT5</span>
            </div>
          </div>
        </div>
      </header>

      {/* Navigation Bar */}
      <div className="border-b border-slate-800/80 bg-slate-900/30">
        <div className="max-w-7xl mx-auto px-6 flex space-x-1 overflow-x-auto py-2">
          <button
            onClick={() => setActiveTab('overview')}
            className={`px-4 py-2 text-sm font-medium rounded-lg transition-colors flex items-center space-x-2 whitespace-nowrap ${
              activeTab === 'overview'
                ? 'bg-emerald-500/15 text-emerald-300 border border-emerald-500/30'
                : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800/50'
            }`}
          >
            <Layers className="w-4 h-4" />
            <span>Architecture &amp; Execution Pipeline</span>
          </button>

          <button
            onClick={() => setActiveTab('models')}
            className={`px-4 py-2 text-sm font-medium rounded-lg transition-colors flex items-center space-x-2 whitespace-nowrap ${
              activeTab === 'models'
                ? 'bg-emerald-500/15 text-emerald-300 border border-emerald-500/30'
                : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800/50'
            }`}
          >
            <TrendingUp className="w-4 h-4" />
            <span>3 Decoupled Strategy Models</span>
          </button>

          <button
            onClick={() => setActiveTab('arbiter')}
            className={`px-4 py-2 text-sm font-medium rounded-lg transition-colors flex items-center space-x-2 whitespace-nowrap ${
              activeTab === 'arbiter'
                ? 'bg-emerald-500/15 text-emerald-300 border border-emerald-500/30'
                : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800/50'
            }`}
          >
            <GitFork className="w-4 h-4" />
            <span>Priority Arbiter (Fallback Logic)</span>
          </button>

          <button
            onClick={() => setActiveTab('inventory')}
            className={`px-4 py-2 text-sm font-medium rounded-lg transition-colors flex items-center space-x-2 whitespace-nowrap ${
              activeTab === 'inventory'
                ? 'bg-emerald-500/15 text-emerald-300 border border-emerald-500/30'
                : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800/50'
            }`}
          >
            <Code2 className="w-4 h-4" />
            <span>Source Code Inventory ({fileModules.length} Files)</span>
          </button>

          <button
            onClick={() => setActiveTab('deployment')}
            className={`px-4 py-2 text-sm font-medium rounded-lg transition-colors flex items-center space-x-2 whitespace-nowrap ${
              activeTab === 'deployment'
                ? 'bg-emerald-500/15 text-emerald-300 border border-emerald-500/30'
                : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800/50'
            }`}
          >
            <BookOpen className="w-4 h-4" />
            <span>MT5 Compilation &amp; Deployment</span>
          </button>
        </div>
      </div>

      {/* Main Content Area */}
      <main className="max-w-7xl mx-auto px-6 py-8 flex-1 w-full">
        {/* TAB 1: OVERVIEW & PIPELINE */}
        {activeTab === 'overview' && (
          <div className="space-y-8">
            {/* Status Summary Banner */}
            <div className="p-6 rounded-2xl bg-gradient-to-r from-emerald-950/40 via-slate-900 to-slate-900 border border-emerald-500/30">
              <div className="flex flex-col md:flex-row md:items-center justify-between gap-4">
                <div>
                  <div className="flex items-center space-x-2 mb-1">
                    <CheckCircle2 className="w-5 h-5 text-emerald-400" />
                    <span className="text-emerald-400 font-semibold tracking-wide text-sm uppercase">
                      Architecture Verification Complete
                    </span>
                  </div>
                  <h2 className="text-2xl font-bold text-white tracking-tight">
                    Decoupled Strategy Architecture &amp; Execution Engine Connected
                  </h2>
                  <p className="text-slate-300 text-sm mt-1 max-w-3xl">
                    The EA has been completely restructured from a monolithic logger into an institutional-grade, multi-model execution system. When Model 1 (SMC) fails or produces no setup, the Priority Arbiter automatically falls back to Model 2 (AMD) or Model 3 (ICT), applying independent thresholds and risk parameters before dispatching orders on M15 candle closes.
                  </p>
                </div>
                <div className="flex flex-col items-end gap-2 shrink-0">
                  <span className="text-xs px-3 py-1 bg-emerald-500/20 text-emerald-300 rounded-full border border-emerald-500/40 font-mono">
                    Zero-UI MT5 Compliant
                  </span>
                  <span className="text-xs px-3 py-1 bg-sky-500/20 text-sky-300 rounded-full border border-sky-500/40 font-mono">
                    Break-Even Auto-Tracking
                  </span>
                </div>
              </div>
            </div>

            {/* Execution Sequence Grid */}
            <div>
              <h3 className="text-lg font-semibold text-white mb-4 flex items-center space-x-2">
                <Activity className="w-5 h-5 text-emerald-400" />
                <span>6-Phase Institutional Execution Sequence</span>
              </h3>

              <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
                <div className="p-5 rounded-xl bg-slate-900/70 border border-slate-800">
                  <div className="flex items-center justify-between mb-3">
                    <span className="text-xs font-mono font-bold text-emerald-400 bg-emerald-950/60 px-2.5 py-1 rounded-md border border-emerald-800/60">
                      PHASE 1 (EVERY TICK)
                    </span>
                    <ShieldCheck className="w-4 h-4 text-emerald-400" />
                  </div>
                  <h4 className="font-semibold text-white text-base mb-1">Active Position Lifecycle</h4>
                  <p className="text-xs text-slate-400 leading-relaxed">
                    Monitors open positions in real-time. Automatically executes Break-Even modification to OpenPrice + 2 points when profit reaches 1.5R, locking in risk-free exposure.
                  </p>
                </div>

                <div className="p-5 rounded-xl bg-slate-900/70 border border-slate-800">
                  <div className="flex items-center justify-between mb-3">
                    <span className="text-xs font-mono font-bold text-sky-400 bg-sky-950/60 px-2.5 py-1 rounded-md border border-sky-800/60">
                      PHASE 2 (BAR CLOSE)
                    </span>
                    <Terminal className="w-4 h-4 text-sky-400" />
                  </div>
                  <h4 className="font-semibold text-white text-base mb-1">M15 Bar-Close Guard</h4>
                  <p className="text-xs text-slate-400 leading-relaxed">
                    Strategy evaluations execute strictly once upon the close of each M15 bar (via <code className="text-sky-300 font-mono text-xs">iTime</code>). Eliminates intra-bar tick repaint and high-frequency noise.
                  </p>
                </div>

                <div className="p-5 rounded-xl bg-slate-900/70 border border-slate-800">
                  <div className="flex items-center justify-between mb-3">
                    <span className="text-xs font-mono font-bold text-amber-400 bg-amber-950/60 px-2.5 py-1 rounded-md border border-amber-800/60">
                      PHASE 3
                    </span>
                    <AlertCircle className="w-4 h-4 text-amber-400" />
                  </div>
                  <h4 className="font-semibold text-white text-base mb-1">Risk Manager Capital Guard</h4>
                  <p className="text-xs text-slate-400 leading-relaxed">
                    Evaluates 2.0% daily drawdown limit, 6.0% weekly drawdown limit, consecutive loss threshold (max 3), and broker spread ceiling prior to allowing any computation.
                  </p>
                </div>

                <div className="p-5 rounded-xl bg-slate-900/70 border border-slate-800">
                  <div className="flex items-center justify-between mb-3">
                    <span className="text-xs font-mono font-bold text-purple-400 bg-purple-950/60 px-2.5 py-1 rounded-md border border-purple-800/60">
                      PHASE 4
                    </span>
                    <Layers className="w-4 h-4 text-purple-400" />
                  </div>
                  <h4 className="font-semibold text-white text-base mb-1">Position Concurrency Guard</h4>
                  <p className="text-xs text-slate-400 leading-relaxed">
                    Verifies active ALKIDO position count across the family magic numbers. Caps max open positions to 1 per symbol to prevent over-leverage and conflicting directions.
                  </p>
                </div>

                <div className="p-5 rounded-xl bg-slate-900/70 border border-slate-800">
                  <div className="flex items-center justify-between mb-3">
                    <span className="text-xs font-mono font-bold text-emerald-400 bg-emerald-950/60 px-2.5 py-1 rounded-md border border-emerald-800/60">
                      PHASE 5
                    </span>
                    <GitFork className="w-4 h-4 text-emerald-400" />
                  </div>
                  <h4 className="font-semibold text-white text-base mb-1">Strategy Router (Arbiter)</h4>
                  <p className="text-xs text-slate-400 leading-relaxed">
                    Sequentially evaluates Model 1 (SMC). If unmet, cascades to Model 2 (AMD), and then to Model 3 (ICT). Returns qualified setup with dynamic magic number and verified RR.
                  </p>
                </div>

                <div className="p-5 rounded-xl bg-slate-900/70 border border-slate-800">
                  <div className="flex items-center justify-between mb-3">
                    <span className="text-xs font-mono font-bold text-emerald-400 bg-emerald-950/60 px-2.5 py-1 rounded-md border border-emerald-800/60">
                      PHASE 6
                    </span>
                    <DollarSign className="w-4 h-4 text-emerald-400" />
                  </div>
                  <h4 className="font-semibold text-white text-base mb-1">Position Sizing &amp; Execution</h4>
                  <p className="text-xs text-slate-400 leading-relaxed">
                    Calculates exact lot size from account equity and SL pips (0.5% risk). Sets model magic number and executes Market Buy/Sell with slippage protection and audit comment.
                  </p>
                </div>
              </div>
            </div>
          </div>
        )}

        {/* TAB 2: 3 DECOUPLED STRATEGY MODELS */}
        {activeTab === 'models' && (
          <div className="space-y-6">
            <div>
              <h2 className="text-xl font-bold text-white tracking-tight">Three Independent Strategy Models</h2>
              <p className="text-sm text-slate-400">
                Each strategy model is fully self-contained with its own mathematical criteria, validation filters, risk thresholds, and dedicated magic numbers.
              </p>
            </div>

            <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
              {/* MODEL 1: SMC */}
              <div className="p-6 rounded-2xl bg-slate-900/80 border border-emerald-500/30 flex flex-col justify-between">
                <div className="space-y-4">
                  <div className="flex items-center justify-between">
                    <span className="text-xs font-mono px-2.5 py-1 bg-emerald-500/20 text-emerald-300 rounded border border-emerald-500/40">
                      PRIORITY 1
                    </span>
                    <span className="text-xs text-slate-400 font-mono">Magic: Base + 100</span>
                  </div>

                  <h3 className="text-lg font-bold text-white">Smart Money Concepts (SMC)</h3>
                  <p className="text-xs text-slate-300 leading-relaxed">
                    Institutional trend structure model identifying high-probability reversals following liquidity sweeps in the direction of higher timeframe (H4/H1) order flow.
                  </p>

                  <div className="space-y-2 pt-2 border-t border-slate-800 text-xs">
                    <div className="flex justify-between py-1 border-b border-slate-800/50">
                      <span className="text-slate-400">HTF Alignment:</span>
                      <span className="text-emerald-400 font-medium">H4 &amp; H1 Structural Bias</span>
                    </div>
                    <div className="flex justify-between py-1 border-b border-slate-800/50">
                      <span className="text-slate-400">Liquidity Trigger:</span>
                      <span className="text-slate-200">Sweep of PDH/PDL or EQH/EQL</span>
                    </div>
                    <div className="flex justify-between py-1 border-b border-slate-800/50">
                      <span className="text-slate-400">Confirmation:</span>
                      <span className="text-slate-200">M15 Real MSS or Real CHOCH</span>
                    </div>
                    <div className="flex justify-between py-1 border-b border-slate-800/50">
                      <span className="text-slate-400">Zone Filter:</span>
                      <span className="text-slate-200">Discount Buy / Premium Sell</span>
                    </div>
                    <div className="flex justify-between py-1">
                      <span className="text-slate-400">Target &amp; Min RR:</span>
                      <span className="text-emerald-400 font-bold font-mono">Min 1:3.0 RR (Opposing Target)</span>
                    </div>
                  </div>
                </div>

                <div className="mt-6 pt-4 border-t border-slate-800 text-xs text-slate-400 font-mono">
                  File: <span className="text-emerald-300">/Include/Strategy/SMCModel.mqh</span>
                </div>
              </div>

              {/* MODEL 2: AMD */}
              <div className="p-6 rounded-2xl bg-slate-900/80 border border-sky-500/30 flex flex-col justify-between">
                <div className="space-y-4">
                  <div className="flex items-center justify-between">
                    <span className="text-xs font-mono px-2.5 py-1 bg-sky-500/20 text-sky-300 rounded border border-sky-500/40">
                      FALLBACK 1
                    </span>
                    <span className="text-xs text-slate-400 font-mono">Magic: Base + 200</span>
                  </div>

                  <h3 className="text-lg font-bold text-white">AMD Session Cycle Model</h3>
                  <p className="text-xs text-slate-300 leading-relaxed">
                    Session-based liquidity model exploiting London and New York "Judas Swings" that trap retail breakout traders outside Asian session accumulation boundaries.
                  </p>

                  <div className="space-y-2 pt-2 border-t border-slate-800 text-xs">
                    <div className="flex justify-between py-1 border-b border-slate-800/50">
                      <span className="text-slate-400">Accumulation:</span>
                      <span className="text-sky-400 font-medium">Asian High/Low Tight Range</span>
                    </div>
                    <div className="flex justify-between py-1 border-b border-slate-800/50">
                      <span className="text-slate-400">Manipulation:</span>
                      <span className="text-slate-200">Judas Swing breaching Asian box</span>
                    </div>
                    <div className="flex justify-between py-1 border-b border-slate-800/50">
                      <span className="text-slate-400">Reclaim:</span>
                      <span className="text-slate-200">M15 candle closes back inside</span>
                    </div>
                    <div className="flex justify-between py-1 border-b border-slate-800/50">
                      <span className="text-slate-400">Distribution:</span>
                      <span className="text-slate-200">Expansion towards opposite extreme</span>
                    </div>
                    <div className="flex justify-between py-1">
                      <span className="text-slate-400">Target &amp; Min RR:</span>
                      <span className="text-sky-400 font-bold font-mono">Min 1:2.5 RR (Opposite Session)</span>
                    </div>
                  </div>
                </div>

                <div className="mt-6 pt-4 border-t border-slate-800 text-xs text-slate-400 font-mono">
                  File: <span className="text-sky-300">/Include/Strategy/AMDModel.mqh</span>
                </div>
              </div>

              {/* MODEL 3: ICT */}
              <div className="p-6 rounded-2xl bg-slate-900/80 border border-purple-500/30 flex flex-col justify-between">
                <div className="space-y-4">
                  <div className="flex items-center justify-between">
                    <span className="text-xs font-mono px-2.5 py-1 bg-purple-500/20 text-purple-300 rounded border border-purple-500/40">
                      FALLBACK 2
                    </span>
                    <span className="text-xs text-slate-400 font-mono">Magic: Base + 300</span>
                  </div>

                  <h3 className="text-lg font-bold text-white">ICT Displacement &amp; FVG</h3>
                  <p className="text-xs text-slate-300 leading-relaxed">
                    Momentum-imbalance model identifying institutional displacement candles that create unmitigated 3-bar Fair Value Gaps in discount/premium dealing ranges.
                  </p>

                  <div className="space-y-2 pt-2 border-t border-slate-800 text-xs">
                    <div className="flex justify-between py-1 border-b border-slate-800/50">
                      <span className="text-slate-400">Displacement:</span>
                      <span className="text-purple-400 font-medium">&gt; 1.5x ATR High-Volume Body</span>
                    </div>
                    <div className="flex justify-between py-1 border-b border-slate-800/50">
                      <span className="text-slate-400">Imbalance:</span>
                      <span className="text-slate-200">Unmitigated 3-bar Fair Value Gap</span>
                    </div>
                    <div className="flex justify-between py-1 border-b border-slate-800/50">
                      <span className="text-slate-400">Equilibrium:</span>
                      <span className="text-slate-200">&lt;50% Range (Buy) / &gt;50% Range (Sell)</span>
                    </div>
                    <div className="flex justify-between py-1 border-b border-slate-800/50">
                      <span className="text-slate-400">Stop Placement:</span>
                      <span className="text-slate-200">Displacement Candle Origin</span>
                    </div>
                    <div className="flex justify-between py-1">
                      <span className="text-slate-400">Target &amp; Min RR:</span>
                      <span className="text-purple-400 font-bold font-mono">Min 1:2.5 RR (Structural High/Low)</span>
                    </div>
                  </div>
                </div>

                <div className="mt-6 pt-4 border-t border-slate-800 text-xs text-slate-400 font-mono">
                  File: <span className="text-purple-300">/Include/Strategy/ICTModel.mqh</span>
                </div>
              </div>
            </div>
          </div>
        )}

        {/* TAB 3: PRIORITY ARBITER */}
        {activeTab === 'arbiter' && (
          <div className="space-y-6">
            <div>
              <h2 className="text-xl font-bold text-white tracking-tight">Strategy Router &amp; Fallback Arbiter</h2>
              <p className="text-sm text-slate-400">
                How ALKIDO evaluates market opportunities without signal collisions or missed trading setups.
              </p>
            </div>

            <div className="p-6 rounded-2xl bg-slate-900 border border-slate-800 space-y-6">
              <div className="flex items-center space-x-3 text-emerald-400">
                <GitFork className="w-6 h-6" />
                <h3 className="text-lg font-bold text-white">Cascading Fallback Decision Tree</h3>
              </div>

              {/* Step by step flow */}
              <div className="space-y-4">
                <div className="p-4 rounded-xl bg-slate-950 border border-emerald-500/30 flex flex-col md:flex-row md:items-center justify-between gap-3">
                  <div className="flex items-center space-x-3">
                    <span className="w-8 h-8 rounded-full bg-emerald-500/20 text-emerald-400 flex items-center justify-center font-bold text-xs border border-emerald-500/40 shrink-0">
                      1
                    </span>
                    <div>
                      <h4 className="font-semibold text-white text-sm">Step 1: Evaluate Primary Model (SMC)</h4>
                      <p className="text-xs text-slate-400">Checks H4/H1 trend bias, liquidity sweep, M15 MSS/CHOCH, order block, and 1:3.0 RR.</p>
                    </div>
                  </div>
                  <div className="flex items-center space-x-2 text-xs font-mono">
                    <span className="text-emerald-400 bg-emerald-950/60 px-2 py-1 rounded border border-emerald-800">If Valid: Execute SMC Trade</span>
                    <span className="text-slate-400">If Unmet: Fallback to Step 2</span>
                  </div>
                </div>

                <div className="p-4 rounded-xl bg-slate-950 border border-sky-500/30 flex flex-col md:flex-row md:items-center justify-between gap-3">
                  <div className="flex items-center space-x-3">
                    <span className="w-8 h-8 rounded-full bg-sky-500/20 text-sky-400 flex items-center justify-center font-bold text-xs border border-sky-500/40 shrink-0">
                      2
                    </span>
                    <div>
                      <h4 className="font-semibold text-white text-sm">Step 2: Fallback 1 &mdash; AMD Session Cycle Model</h4>
                      <p className="text-xs text-slate-400">Checks Asian accumulation range, London/NY Judas swing, reclaim, and 1:2.5 RR.</p>
                    </div>
                  </div>
                  <div className="flex items-center space-x-2 text-xs font-mono">
                    <span className="text-sky-400 bg-sky-950/60 px-2 py-1 rounded border border-sky-800">If Valid: Execute AMD Trade</span>
                    <span className="text-slate-400">If Unmet: Fallback to Step 3</span>
                  </div>
                </div>

                <div className="p-4 rounded-xl bg-slate-950 border border-purple-500/30 flex flex-col md:flex-row md:items-center justify-between gap-3">
                  <div className="flex items-center space-x-3">
                    <span className="w-8 h-8 rounded-full bg-purple-500/20 text-purple-400 flex items-center justify-center font-bold text-xs border border-purple-500/40 shrink-0">
                      3
                    </span>
                    <div>
                      <h4 className="font-semibold text-white text-sm">Step 3: Fallback 2 &mdash; ICT Displacement &amp; FVG Model</h4>
                      <p className="text-xs text-slate-400">Checks high-volume displacement candle, unmitigated Fair Value Gap, discount/premium, and 1:2.5 RR.</p>
                    </div>
                  </div>
                  <div className="flex items-center space-x-2 text-xs font-mono">
                    <span className="text-purple-400 bg-purple-950/60 px-2 py-1 rounded border border-purple-800">If Valid: Execute ICT Trade</span>
                    <span className="text-slate-400">If Unmet: Stand By</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        )}

        {/* TAB 4: SOURCE INVENTORY */}
        {activeTab === 'inventory' && (
          <div className="space-y-6">
            <div className="flex flex-col md:flex-row md:items-center justify-between gap-4">
              <div>
                <h2 className="text-xl font-bold text-white tracking-tight">Source Code Inventory &amp; Header Files</h2>
                <p className="text-sm text-slate-400">
                  Full list of all MQL5 source files, modules, and engine components.
                </p>
              </div>

              {/* Category Filter */}
              <div className="flex items-center gap-1.5 flex-wrap">
                {categories.map(cat => (
                  <button
                    key={cat}
                    onClick={() => setSelectedCategory(cat)}
                    className={`text-xs px-3 py-1.5 rounded-lg transition-colors ${
                      selectedCategory === cat
                        ? 'bg-emerald-500/20 text-emerald-300 border border-emerald-500/40'
                        : 'bg-slate-900 text-slate-400 hover:text-slate-200 border border-slate-800'
                    }`}
                  >
                    {cat}
                  </button>
                ))}
              </div>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              {filteredFiles.map((item, idx) => (
                <div key={idx} className="p-4 rounded-xl bg-slate-900/60 border border-slate-800 hover:border-slate-700 transition-colors">
                  <div className="flex items-start justify-between gap-2 mb-2">
                    <div className="flex items-center space-x-2">
                      <FileCode className="w-4 h-4 text-emerald-400 shrink-0" />
                      <span className="font-mono text-sm font-semibold text-white">{item.name}</span>
                    </div>
                    <span className="text-[10px] px-2 py-0.5 rounded-full font-mono bg-emerald-500/20 text-emerald-300 border border-emerald-500/40">
                      {item.category}
                    </span>
                  </div>
                  <p className="text-xs text-slate-400 font-mono mb-2">{item.path}</p>
                  <p className="text-xs text-slate-300 leading-relaxed">{item.description}</p>
                </div>
              ))}
            </div>
          </div>
        )}

        {/* TAB 5: DEPLOYMENT GUIDE */}
        {activeTab === 'deployment' && (
          <div className="space-y-6">
            <div>
              <h2 className="text-xl font-bold text-white tracking-tight">MetaTrader 5 Compilation &amp; Deployment Guide</h2>
              <p className="text-sm text-slate-400">
                Step-by-step instructions to compile <code className="text-emerald-300 font-mono">ALKIDOExpertAI.mq5</code> in MetaEditor and run on live/demo accounts.
              </p>
            </div>

            <div className="p-6 rounded-2xl bg-slate-900 border border-slate-800 space-y-6">
              <div className="space-y-4">
                <div className="flex items-start space-x-4">
                  <span className="w-8 h-8 rounded-xl bg-slate-800 text-emerald-400 font-bold flex items-center justify-center shrink-0 border border-slate-700 text-sm">
                    1
                  </span>
                  <div>
                    <h3 className="font-semibold text-white text-sm mb-1">Open MetaEditor 5</h3>
                    <p className="text-xs text-slate-400 leading-relaxed">
                      Launch MetaTrader 5, press <kbd className="px-1.5 py-0.5 bg-slate-800 rounded border border-slate-700 font-mono text-slate-300">F4</kbd> to open MetaEditor.
                    </p>
                  </div>
                </div>

                <div className="flex items-start space-x-4">
                  <span className="w-8 h-8 rounded-xl bg-slate-800 text-emerald-400 font-bold flex items-center justify-center shrink-0 border border-slate-700 text-sm">
                    2
                  </span>
                  <div>
                    <h3 className="font-semibold text-white text-sm mb-1">Place Files in MQL5 Directory</h3>
                    <p className="text-xs text-slate-400 leading-relaxed">
                      Copy <code className="text-emerald-300 font-mono">/Experts/ALKIDOExpertAI.mq5</code> into your MT5 terminal's <code className="text-slate-300 font-mono">MQL5/Experts/</code> directory, and all folders in <code className="text-emerald-300 font-mono">/Include/</code> into <code className="text-slate-300 font-mono">MQL5/Include/</code>.
                    </p>
                  </div>
                </div>

                <div className="flex items-start space-x-4">
                  <span className="w-8 h-8 rounded-xl bg-slate-800 text-emerald-400 font-bold flex items-center justify-center shrink-0 border border-slate-700 text-sm">
                    3
                  </span>
                  <div>
                    <h3 className="font-semibold text-white text-sm mb-1">Compile the Expert Advisor</h3>
                    <p className="text-xs text-slate-400 leading-relaxed">
                      Open <code className="text-emerald-300 font-mono">ALKIDOExpertAI.mq5</code> in MetaEditor and press <kbd className="px-1.5 py-0.5 bg-slate-800 rounded border border-slate-700 font-mono text-slate-300">F7</kbd> (Compile). It will compile cleanly with 0 errors into <code className="text-sky-300 font-mono">ALKIDOExpertAI.ex5</code>.
                    </p>
                  </div>
                </div>

                <div className="flex items-start space-x-4">
                  <span className="w-8 h-8 rounded-xl bg-slate-800 text-emerald-400 font-bold flex items-center justify-center shrink-0 border border-slate-700 text-sm">
                    4
                  </span>
                  <div>
                    <h3 className="font-semibold text-white text-sm mb-1">Attach to EURUSD / GBPUSD M15 Chart</h3>
                    <p className="text-xs text-slate-400 leading-relaxed">
                      Drag <code className="text-emerald-300 font-mono">ALKIDOExpertAI</code> from the Navigator onto an M15 chart. Enable "Allow Algo Trading" in both the MT5 toolbar and the EA Common tab.
                    </p>
                  </div>
                </div>
              </div>
            </div>
          </div>
        )}
      </main>

      {/* Footer */}
      <footer className="border-t border-slate-800/80 bg-slate-900/40 px-6 py-4 text-xs text-slate-500">
        <div className="max-w-7xl mx-auto flex flex-col sm:flex-row items-center justify-between gap-2">
          <span>ALKIDO Expert AI &bull; Headless Institutional Algorithmic Engine</span>
          <span className="font-mono text-[11px] text-slate-400">Strictly Zero-UI &bull; MT5 MQL5 Architecture</span>
        </div>
      </footer>
    </div>
  );
}
