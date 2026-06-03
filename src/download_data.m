% DOWNLOAD_DATA Fetch historical stock data from Yahoo Finance.
% Saves as CSV in the data/ directory.
% Requires: MATLAB R2021a+ or Octave with io package

symbols = {'SPY', 'QQQ', 'AAPL', 'MSFT'};
start_date = '2018-01-01';
end_date = '2024-01-01';

for i = 1:length(symbols)
    sym = symbols{i};
    fprintf('Downloading %s (%s to %s)...\n', sym, start_date, end_date);

    % Yahoo Finance URL format
    url = sprintf('https://query1.finance.yahoo.com/v7/finance/download/%s?period1=%d&period2=%d&interval=1d&events=history', ...
        sym, posixtime(datetime(start_date)), posixtime(datetime(end_date)));

    filename = sprintf('../data/%s.csv', sym);

    try
        websave(filename, url);
        fprintf('  Saved: %s\n', filename);
    catch e
        fprintf('  Error downloading %s: %s\n', sym, e.message);
        fprintf('  Try downloading manually from finance.yahoo.com\n');
    end
end

fprintf('\nDone. Data saved to ../data/\n');
fprintf('If automatic download fails, manually download from:\n');
fprintf('  https://finance.yahoo.com/quote/SPY/history/\n');
fprintf('  Select date range, click Download, save as SPY.csv in data/\n');
