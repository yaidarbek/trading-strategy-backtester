function [dates, prices, volumes] = load_data(filename)
% LOAD_DATA Load historical price data from CSV file.
% Expected format: Date,Open,High,Low,Close,Adj Close,Volume
% Returns adjusted close prices for backtesting.

    data = readtable(filename);

    dates = data.Date;
    prices = data.AdjClose;
    volumes = data.Volume;

    % Remove NaN values
    valid = ~isnan(prices);
    dates = dates(valid);
    prices = prices(valid);
    volumes = volumes(valid);

    % Ensure chronological order
    [dates, idx] = sort(dates);
    prices = prices(idx);
    volumes = volumes(idx);
end
