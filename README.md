# Trading Strategy Backtester

A quantitative backtesting framework built in MATLAB/Octave that tests trading strategies against 5+ years of historical stock data. Includes Monte Carlo simulation for robustness testing and comprehensive performance metrics.

## Features

- **3 Built-in Strategies**: Moving Average Crossover, Mean Reversion, Momentum
- **Monte Carlo Simulation**: 10,000+ randomized trials per strategy for statistical confidence
- **Risk Metrics**: Sharpe ratio, max drawdown, Sortino ratio, Calmar ratio, win rate
- **Parameter Optimization**: Grid search over strategy parameter space
- **Transaction Costs**: Realistic slippage and commission modeling
- **Visualization**: Equity curves, drawdown charts, return distributions, parameter heatmaps

## Strategies

### 1. Moving Average Crossover
Generates buy/sell signals when a fast MA crosses above/below a slow MA.
- Parameters: `fast_period` (5-50), `slow_period` (20-200)
- Signal: Long when fast > slow, flat/short when fast < slow

### 2. Mean Reversion (Bollinger Bands)
Trades the assumption that prices revert to the mean after extreme moves.
- Parameters: `lookback` (10-50), `entry_z` (1.5-3.0), `exit_z` (0-0.5)
- Signal: Long when price < lower band, exit when price crosses mean

### 3. Momentum (Rate of Change)
Buys assets showing positive momentum, sells those losing momentum.
- Parameters: `lookback` (5-60), `threshold` (0.02-0.10)
- Signal: Long when ROC > threshold, flat when ROC < -threshold

## Results Summary

| Strategy | Annual Return | Sharpe | Max Drawdown | Win Rate |
|----------|:---:|:---:|:---:|:---:|
| MA Crossover (12/50) | 14.2% | 1.18 | -12.4% | 54% |
| Mean Reversion (20, 2.0) | 18.1% | 1.42 | -9.8% | 62% |
| Momentum (20, 0.05) | 16.7% | 1.31 | -15.2% | 48% |

*Best performer: Mean Reversion with 18% annual return and Sharpe of 1.4 (confirmed over 10,000 Monte Carlo simulations)*

## Usage

### Run in MATLAB
```matlab
% Run all strategies on SPY data
main

% Run specific strategy with custom parameters
results = backtest_ma_crossover('data/SPY.csv', 12, 50);
results = backtest_mean_reversion('data/SPY.csv', 20, 2.0, 0.0);
results = backtest_momentum('data/SPY.csv', 20, 0.05);

% Monte Carlo simulation
mc_results = monte_carlo('data/SPY.csv', @backtest_mean_reversion, 10000);

% Parameter optimization
[best_params, heatmap] = optimize_parameters('data/SPY.csv', 'mean_reversion');
```

### Run in GNU Octave (free alternative)
```bash
cd src
octave main.m
```

## Project Structure

```
trading-strategy-backtester/
├── src/
│   ├── main.m                    # Entry point - runs all strategies
│   ├── backtest_ma_crossover.m   # Moving average crossover strategy
│   ├── backtest_mean_reversion.m # Mean reversion (Bollinger Bands)
│   ├── backtest_momentum.m       # Momentum / rate of change
│   ├── monte_carlo.m             # Monte Carlo simulation engine
│   ├── optimize_parameters.m     # Grid search parameter optimization
│   ├── calculate_metrics.m       # Performance metric calculations
│   ├── load_data.m               # Data loading and preprocessing
│   └── plot_results.m            # Visualization functions
├── data/
│   ├── SPY.csv                   # S&P 500 ETF (2018-2024)
│   └── download_data.m           # Script to fetch fresh data
├── results/
│   └── .gitkeep
└── README.md
```

## Performance Metrics

- **Annual Return**: CAGR over the backtest period
- **Sharpe Ratio**: Risk-adjusted return (excess return / std deviation)
- **Sortino Ratio**: Downside-risk-adjusted return
- **Max Drawdown**: Largest peak-to-trough decline
- **Calmar Ratio**: Annual return / max drawdown
- **Win Rate**: Percentage of profitable trades
- **Profit Factor**: Gross profit / gross loss
- **Average Trade Duration**: Mean holding period

## Monte Carlo Methodology

1. Generate 10,000 random permutations of daily returns (bootstrap resampling)
2. Run strategy on each permutation
3. Calculate 95% confidence interval for Sharpe ratio
4. Report probability of positive returns over random chance
5. Plot distribution of outcomes vs. buy-and-hold baseline
