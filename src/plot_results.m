function plot_results(dates, prices, results_ma, results_mr, results_mom, mc_results, sharpe_grid)
% PLOT_RESULTS Generate comprehensive visualization of backtest results.

    %% Figure 1: Equity Curves Comparison
    figure('Position', [100, 100, 1200, 800]);

    subplot(2, 2, 1);
    plot(results_ma.equity, 'b', 'LineWidth', 1.2); hold on;
    plot(results_mr.equity, 'r', 'LineWidth', 1.2);
    plot(results_mom.equity, 'g', 'LineWidth', 1.2);

    % Buy and hold benchmark
    benchmark = 100000 * prices / prices(1);
    plot(benchmark, 'k--', 'LineWidth', 0.8);

    legend('MA Crossover', 'Mean Reversion', 'Momentum', 'Buy & Hold', 'Location', 'northwest');
    title('Equity Curves');
    xlabel('Trading Days');
    ylabel('Portfolio Value ($)');
    grid on;

    %% Figure 2: Drawdown
    subplot(2, 2, 2);
    plot(results_ma.drawdown * 100, 'b', 'LineWidth', 1); hold on;
    plot(results_mr.drawdown * 100, 'r', 'LineWidth', 1);
    plot(results_mom.drawdown * 100, 'g', 'LineWidth', 1);
    legend('MA Crossover', 'Mean Reversion', 'Momentum', 'Location', 'southwest');
    title('Drawdown');
    xlabel('Trading Days');
    ylabel('Drawdown (%)');
    grid on;

    %% Figure 3: Monte Carlo Distribution
    subplot(2, 2, 3);
    histogram(mc_results.sharpe_distribution, 50, 'FaceColor', [0.3, 0.5, 0.8], 'EdgeColor', 'none');
    hold on;
    xline(mc_results.mean_sharpe, 'r-', 'LineWidth', 2);
    xline(mc_results.ci_lower, 'r--', 'LineWidth', 1);
    xline(mc_results.ci_upper, 'r--', 'LineWidth', 1);
    xline(0, 'k-', 'LineWidth', 1);
    title(sprintf('Monte Carlo: Sharpe Distribution (n=%d)', length(mc_results.sharpe_distribution)));
    xlabel('Sharpe Ratio');
    ylabel('Frequency');
    legend('Distribution', 'Mean', '95% CI', '', 'Location', 'northeast');
    grid on;

    %% Figure 4: Parameter Heatmap
    subplot(2, 2, 4);
    imagesc(sharpe_grid');
    colorbar;
    colormap(hot);
    title('Parameter Optimization: Sharpe Ratio');
    xlabel('Lookback Period');
    ylabel('Entry Z-Score');
    set(gca, 'YDir', 'normal');

    % Save figure
    saveas(gcf, '../results/backtest_results.png');

    %% Figure 2: Return Distribution
    figure('Position', [100, 100, 800, 400]);

    subplot(1, 2, 1);
    histogram(mc_results.return_distribution * 100, 50, 'FaceColor', [0.2, 0.7, 0.3], 'EdgeColor', 'none');
    xline(0, 'k-', 'LineWidth', 1.5);
    xline(mc_results.mean_annual_return * 100, 'r-', 'LineWidth', 2);
    title('Monte Carlo: Annual Return Distribution');
    xlabel('Annual Return (%)');
    ylabel('Frequency');
    grid on;

    subplot(1, 2, 2);
    histogram(mc_results.drawdown_distribution * 100, 50, 'FaceColor', [0.8, 0.2, 0.2], 'EdgeColor', 'none');
    title('Monte Carlo: Max Drawdown Distribution');
    xlabel('Max Drawdown (%)');
    ylabel('Frequency');
    grid on;

    saveas(gcf, '../results/monte_carlo_distributions.png');

    fprintf('  Saved: results/backtest_results.png\n');
    fprintf('  Saved: results/monte_carlo_distributions.png\n');
end
