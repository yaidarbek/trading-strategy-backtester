function results = backtest_mean_reversion(prices, lookback, entry_z, exit_z, initial_capital, commission)
% BACKTEST_MEAN_REVERSION Bollinger Band mean reversion strategy.
% Entry: price drops below lower Bollinger Band (mean - entry_z * std)
% Exit: price reverts to mean (within exit_z * std of mean)

    n = length(prices);
    capital = initial_capital;
    position = 0;
    entry_price = 0;

    equity = zeros(n, 1);
    trades = [];
    shares = 0;

    for i = lookback:n
        % Calculate Bollinger Bands
        window = prices(i-lookback+1:i);
        mu = mean(window);
        sigma = std(window);

        lower_band = mu - entry_z * sigma;
        upper_band = mu + entry_z * sigma;
        exit_lower = mu - exit_z * sigma;
        exit_upper = mu + exit_z * sigma;

        % Z-score of current price
        z_score = (prices(i) - mu) / sigma;

        % Generate signals
        if position == 0 && prices(i) < lower_band
            % Price below lower band -> buy (expect reversion up)
            cost = capital * commission;
            shares = floor((capital - cost) / prices(i));
            entry_price = prices(i);
            capital = capital - shares * prices(i) - cost;
            position = 1;

        elseif position == 1 && prices(i) >= mu - exit_z * sigma
            % Price reverted to mean -> take profit
            proceeds = shares * prices(i);
            cost = proceeds * commission;
            pnl = proceeds - cost - shares * entry_price;
            capital = capital + proceeds - cost;
            trades = [trades; pnl];
            position = 0;
            shares = 0;

        elseif position == 1 && prices(i) > upper_band
            % Price shot above upper band -> close (stop-profit)
            proceeds = shares * prices(i);
            cost = proceeds * commission;
            pnl = proceeds - cost - shares * entry_price;
            capital = capital + proceeds - cost;
            trades = [trades; pnl];
            position = 0;
            shares = 0;
        end

        equity(i) = capital + shares * prices(i);
    end

    % Close open position
    if position == 1
        proceeds = shares * prices(end);
        cost = proceeds * commission;
        pnl = proceeds - cost - shares * entry_price;
        capital = capital + proceeds - cost;
        trades = [trades; pnl];
    end

    equity(equity == 0) = initial_capital;
    results = calculate_metrics(equity, trades, initial_capital, n);
end
