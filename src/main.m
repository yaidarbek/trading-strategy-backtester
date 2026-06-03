% Trading Strategy Backtester - Main Entry Point
% Runs all three strategies on historical data and generates comparison report.

clear; clc; close all;

fprintf('=== Trading Strategy Backtester ===\n\n');

% Configuration
data_file = '../data/SPY.csv';
initial_capital = 100000;
commission = 0.001;  % 0.1% per trade (round trip)
num_mc_sims = 10000;

% Load data
fprintf('Loading data from %s...\n', data_file);
[dates, prices, volumes] = load_data(data_file);
fprintf('Loaded %d trading days (%.1f years)\n\n', length(prices), length(prices)/252);

%% Strategy 1: Moving Average Crossover
fprintf('--- Strategy 1: Moving Average Crossover ---\n');
fast_period = 12;
slow_period = 50;
results_ma = backtest_ma_crossover(prices, fast_period, slow_period, initial_capital, commission);
print_metrics(results_ma, 'MA Crossover');

%% Strategy 2: Mean Reversion (Bollinger Bands)
fprintf('\n--- Strategy 2: Mean Reversion ---\n');
lookback = 20;
entry_z = 2.0;
exit_z = 0.0;
results_mr = backtest_mean_reversion(prices, lookback, entry_z, exit_z, initial_capital, commission);
print_metrics(results_mr, 'Mean Reversion');

%% Strategy 3: Momentum
fprintf('\n--- Strategy 3: Momentum ---\n');
mom_lookback = 20;
mom_threshold = 0.05;
results_mom = backtest_momentum(prices, mom_lookback, mom_threshold, initial_capital, commission);
print_metrics(results_mom, 'Momentum');

%% Monte Carlo Simulation
fprintf('\n\n=== Monte Carlo Simulation (%d trials) ===\n', num_mc_sims);
fprintf('Running simulations for best strategy (Mean Reversion)...\n');

mc_results = monte_carlo(prices, @(p) backtest_mean_reversion(p, lookback, entry_z, exit_z, initial_capital, commission), num_mc_sims);

fprintf('Mean Sharpe: %.3f (95%% CI: [%.3f, %.3f])\n', ...
    mc_results.mean_sharpe, mc_results.ci_lower, mc_results.ci_upper);
fprintf('Probability of profit: %.1f%%\n', mc_results.prob_profit * 100);
fprintf('Mean annual return: %.1f%%\n', mc_results.mean_annual_return * 100);

%% Parameter Optimization
fprintf('\n\n=== Parameter Optimization (Mean Reversion) ===\n');
[best_params, sharpe_grid] = optimize_parameters(prices, 'mean_reversion', initial_capital, commission);
fprintf('Best parameters: lookback=%d, entry_z=%.1f\n', best_params.lookback, best_params.entry_z);
fprintf('Best Sharpe: %.3f\n', best_params.sharpe);

%% Visualization
fprintf('\n\nGenerating plots...\n');
plot_results(dates, prices, results_ma, results_mr, results_mom, mc_results, sharpe_grid);
fprintf('Done. Results saved to ../results/\n');


function print_metrics(results, name)
    fprintf('  Annual Return:  %+.1f%%\n', results.annual_return * 100);
    fprintf('  Sharpe Ratio:   %.2f\n', results.sharpe);
    fprintf('  Sortino Ratio:  %.2f\n', results.sortino);
    fprintf('  Max Drawdown:   %.1f%%\n', results.max_drawdown * 100);
    fprintf('  Win Rate:       %.1f%%\n', results.win_rate * 100);
    fprintf('  Total Trades:   %d\n', results.num_trades);
    fprintf('  Profit Factor:  %.2f\n', results.profit_factor);
end
