function metrics = calculate_metrics(equity, trades, initial_capital, n_days)
% CALCULATE_METRICS Compute comprehensive performance metrics.
%   equity: daily equity curve
%   trades: vector of individual trade P&L
%   initial_capital: starting portfolio value
%   n_days: total trading days

    % Daily returns
    daily_returns = diff(equity) ./ equity(1:end-1);
    daily_returns(isnan(daily_returns) | isinf(daily_returns)) = 0;

    % Annual return (CAGR)
    years = n_days / 252;
    final_equity = equity(end);
    metrics.annual_return = (final_equity / initial_capital)^(1/years) - 1;

    % Sharpe Ratio (annualized, assuming 0% risk-free rate)
    avg_daily = mean(daily_returns);
    std_daily = std(daily_returns);
    if std_daily > 0
        metrics.sharpe = (avg_daily / std_daily) * sqrt(252);
    else
        metrics.sharpe = 0;
    end

    % Sortino Ratio (only penalize downside deviation)
    downside_returns = daily_returns(daily_returns < 0);
    downside_std = std(downside_returns);
    if ~isempty(downside_returns) && downside_std > 0
        metrics.sortino = (avg_daily / downside_std) * sqrt(252);
    else
        metrics.sortino = 0;
    end

    % Maximum Drawdown
    peak = cummax(equity);
    drawdown = (equity - peak) ./ peak;
    metrics.max_drawdown = min(drawdown);

    % Calmar Ratio
    if metrics.max_drawdown ~= 0
        metrics.calmar = metrics.annual_return / abs(metrics.max_drawdown);
    else
        metrics.calmar = 0;
    end

    % Trade statistics
    metrics.num_trades = length(trades);
    if metrics.num_trades > 0
        winning_trades = trades(trades > 0);
        losing_trades = trades(trades < 0);

        metrics.win_rate = length(winning_trades) / metrics.num_trades;
        metrics.avg_win = mean(winning_trades);
        metrics.avg_loss = mean(losing_trades);

        % Profit factor
        gross_profit = sum(winning_trades);
        gross_loss = abs(sum(losing_trades));
        if gross_loss > 0
            metrics.profit_factor = gross_profit / gross_loss;
        else
            metrics.profit_factor = inf;
        end
    else
        metrics.win_rate = 0;
        metrics.avg_win = 0;
        metrics.avg_loss = 0;
        metrics.profit_factor = 0;
    end

    % Equity curve for plotting
    metrics.equity = equity;
    metrics.daily_returns = daily_returns;
    metrics.drawdown = drawdown;
    metrics.final_equity = final_equity;
end
