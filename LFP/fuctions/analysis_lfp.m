function [power_log, freq, time] = analysis_lfp(data, bin, window, noverlap, nfft, fs, pre)
% data: K x Nsamp（每行一个trial）
% 输出 power_log: (power - baseline_mean) ./ baseline_mean，逐 trial 做基线
% 基线定义：time-pre <= 0（把 spectrogram 的时间轴左移 pre 秒）

    % ---- 计算每个 trial 的时频功率 ----
    K = size(data,1);
    [~, freq, time, P0] = spectrogram(data(1,:), window, noverlap, nfft, fs);
    F = numel(freq); T = numel(time);
    power = nan(F, T, K);
    power(:,:,1) = P0;
    for k = 2:K
        [~, ~, ~, power(:,:,k)] = spectrogram(data(k,:), window, noverlap, nfft, fs);
    end
    % power: F x T x K
power_log = 10*log10(power)

end
