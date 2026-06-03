function mc = monte_carlo(prices, strategy_fn, num_simulations)
% MONTE_CARLO Run Monte Carlo simulation to stress-test a strategy.
% Uses bootstrap resampling of daily returns to generate synthetic price paths.
% Tests strategy robustness across 10,000+ randomized scenarios.

    daily_returns = diff(prices) ./ prices(1:end-1);
    n_days = length(daily_returns);

    sharpe_dist = zeros(num_simulations, 1);
    annual_returns = zeros(num_simulations, 1);
    max_drawdowns = zeros(num_simulations, 1);

    fprintf('  Monte Carlo: [');
    progress_step = floor(num_simulations / 50);

    for sim = 1:num_simulations
        % Bootstrap resampling: randomly shuffle daily returns
        shuffled_idx = randi(n_days, n_days, 1);
        synthetic_returns = daily_returns(shuffled_idx);

        % Reconstruct synthetic price path
        synthetic_prices = prices(1) * cumprod(1 + synthetic_returns);
        synthetic_prices = [prices(1); synthetic_prices];

        % Run strategy on synthetic data
        results = strategy_fn(synthetic_prices);

        sharpe_dist(sim) = results.sharpe;
        annual_returns(sim) = results.annual_return;
        max_drawdowns(sim) = results.max_drawdown;

        if mod(sim, progress_step) == 0
            fprintf('.');
        end
    end
    fprintf(']\n');

    % Calculate statistics
    mc.sharpe_distribution = sharpe_dist;
    mc.return_distribution = annual_returns;
    mc.drawdown_distribution = max_drawdowns;

    mc.mean_sharpe = mean(sharpe_dist);
    mc.std_sharpe = std(sharpe_dist);
    mc.median_sharpe = median(sharpe_dist);

    % 95% confidence interval
    sorted_sharpe = sort(sharpe_dist);
    mc.ci_lower = sorted_sharpe(floor(0.025 * num_simulations));
    mc.ci_upper = sorted_sharpe(ceil(0.975 * num_simulations));

    mc.mean_annual_return = mean(annual_returns);
    mc.prob_profit = sum(annual_returns > 0) / num_simulations;
    mc.mean_max_drawdown = mean(max_drawdowns);

    % Value at Risk (95th percentile worst case)
    sorted_returns = sort(annual_returns);
    mc.var_95 = sorted_returns(floor(0.05 * num_simulations));
end
