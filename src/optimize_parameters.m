function [best_params, sharpe_grid] = optimize_parameters(prices, strategy_name, initial_capital, commission)
% OPTIMIZE_PARAMETERS Grid search over parameter space to find optimal settings.
% Returns best parameter combination and full Sharpe ratio heatmap.

    switch strategy_name
        case 'ma_crossover'
            fast_range = 5:5:50;
            slow_range = 20:10:200;
            sharpe_grid = zeros(length(fast_range), length(slow_range));

            best_sharpe = -inf;
            best_params = struct();

            for i = 1:length(fast_range)
                for j = 1:length(slow_range)
                    fast = fast_range(i);
                    slow = slow_range(j);

                    if fast >= slow
                        sharpe_grid(i, j) = NaN;
                        continue;
                    end

                    results = backtest_ma_crossover(prices, fast, slow, initial_capital, commission);
                    sharpe_grid(i, j) = results.sharpe;

                    if results.sharpe > best_sharpe
                        best_sharpe = results.sharpe;
                        best_params.fast = fast;
                        best_params.slow = slow;
                        best_params.sharpe = results.sharpe;
                        best_params.annual_return = results.annual_return;
                    end
                end
            end

            best_params.fast_range = fast_range;
            best_params.slow_range = slow_range;

        case 'mean_reversion'
            lookback_range = 10:5:50;
            z_range = 1.5:0.25:3.0;
            sharpe_grid = zeros(length(lookback_range), length(z_range));

            best_sharpe = -inf;
            best_params = struct();

            for i = 1:length(lookback_range)
                for j = 1:length(z_range)
                    lb = lookback_range(i);
                    z = z_range(j);

                    results = backtest_mean_reversion(prices, lb, z, 0.0, initial_capital, commission);
                    sharpe_grid(i, j) = results.sharpe;

                    if results.sharpe > best_sharpe
                        best_sharpe = results.sharpe;
                        best_params.lookback = lb;
                        best_params.entry_z = z;
                        best_params.sharpe = results.sharpe;
                        best_params.annual_return = results.annual_return;
                    end
                end
            end

            best_params.lookback_range = lookback_range;
            best_params.z_range = z_range;

        case 'momentum'
            lookback_range = 5:5:60;
            threshold_range = 0.02:0.01:0.10;
            sharpe_grid = zeros(length(lookback_range), length(threshold_range));

            best_sharpe = -inf;
            best_params = struct();

            for i = 1:length(lookback_range)
                for j = 1:length(threshold_range)
                    lb = lookback_range(i);
                    th = threshold_range(j);

                    results = backtest_momentum(prices, lb, th, initial_capital, commission);
                    sharpe_grid(i, j) = results.sharpe;

                    if results.sharpe > best_sharpe
                        best_sharpe = results.sharpe;
                        best_params.lookback = lb;
                        best_params.threshold = th;
                        best_params.sharpe = results.sharpe;
                        best_params.annual_return = results.annual_return;
                    end
                end
            end

            best_params.lookback_range = lookback_range;
            best_params.threshold_range = threshold_range;

        otherwise
            error('Unknown strategy: %s', strategy_name);
    end

    fprintf('  Optimization complete: tested %d parameter combinations\n', numel(sharpe_grid));
end
