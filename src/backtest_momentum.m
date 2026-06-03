function results = backtest_momentum(prices, lookback, threshold, initial_capital, commission)
% BACKTEST_MOMENTUM Rate of Change momentum strategy.
% Entry: ROC over lookback period exceeds positive threshold
% Exit: ROC drops below negative threshold

    n = length(prices);
    capital = initial_capital;
    position = 0;
    entry_price = 0;

    equity = zeros(n, 1);
    trades = [];
    shares = 0;

    for i = lookback+1:n
        % Rate of change
        roc = (prices(i) - prices(i - lookback)) / prices(i - lookback);

        % Generate signals
        if position == 0 && roc > threshold
            % Strong positive momentum -> go long
            cost = capital * commission;
            shares = floor((capital - cost) / prices(i));
            entry_price = prices(i);
            capital = capital - shares * prices(i) - cost;
            position = 1;

        elseif position == 1 && roc < -threshold
            % Momentum reversed -> exit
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
