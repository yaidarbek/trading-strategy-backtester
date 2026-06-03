function results = backtest_ma_crossover(prices, fast_period, slow_period, initial_capital, commission)
% BACKTEST_MA_CROSSOVER Moving Average Crossover strategy.
% Generates buy signal when fast MA crosses above slow MA.
% Generates sell signal when fast MA crosses below slow MA.

    n = length(prices);
    capital = initial_capital;
    position = 0;  % 0 = flat, 1 = long
    entry_price = 0;

    % Calculate moving averages
    fast_ma = movmean(prices, [fast_period-1, 0]);
    slow_ma = movmean(prices, [slow_period-1, 0]);

    % Track equity curve and trades
    equity = zeros(n, 1);
    trades = [];
    shares = 0;

    for i = slow_period:n
        % Generate signal
        signal = 0;
        if fast_ma(i) > slow_ma(i) && fast_ma(i-1) <= slow_ma(i-1)
            signal = 1;   % buy
        elseif fast_ma(i) < slow_ma(i) && fast_ma(i-1) >= slow_ma(i-1)
            signal = -1;  % sell
        end

        % Execute trades
        if signal == 1 && position == 0
            % Open long position
            cost = capital * commission;
            shares = floor((capital - cost) / prices(i));
            entry_price = prices(i);
            capital = capital - shares * prices(i) - cost;
            position = 1;
        elseif signal == -1 && position == 1
            % Close long position
            proceeds = shares * prices(i);
            cost = proceeds * commission;
            pnl = proceeds - cost - shares * entry_price;
            capital = capital + proceeds - cost;
            trades = [trades; pnl];
            position = 0;
            shares = 0;
        end

        % Mark-to-market equity
        equity(i) = capital + shares * prices(i);
    end

    % Close any open position at end
    if position == 1
        proceeds = shares * prices(end);
        cost = proceeds * commission;
        pnl = proceeds - cost - shares * entry_price;
        capital = capital + proceeds - cost;
        trades = [trades; pnl];
    end

    equity(equity == 0) = initial_capital;  % fill initial period
    results = calculate_metrics(equity, trades, initial_capital, n);
end
