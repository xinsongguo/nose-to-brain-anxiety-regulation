%% Plot line&shadow
for i = 1:numel(power_log)
%     power_log_pre{i} = power_log{i}(:, 1:xx, :);
%     power_log_post{i} = power_log{i}(:,xx:xx, :);
end

power_fre_log = cellfun(@(x) squeeze(mean(x(roi_band, :, roi_trial), 2)), power_log_stim, 'UniformOutput', false);
power_fre_base_log = cellfun(@(x) squeeze(mean(x(roi_band, :, roi_trial), 2)), power_log_pre, 'UniformOutput', false);

fig = figure('name', 'line_shadow_plot', 'numbertitle', 'off');
set(gcf, 'visible', 'on', 'unit', 'centimeters', 'PaperUnits', 'centimeters', ...
    'position', [0 0 20 20], 'color', 'w', 'PaperSize', [20, 15]);

plot_width = 3.6;
plot_height = 1.5;

left_margin = 2;
bottom_margin = 2;
horizontal_spacing = 1;
vertical_spacing = 1;

for f = 1:8
    row = ceil((f + 8) / 4);
    col = mod((f + 8) - 1, 4) + 1;

    x_offset = left_margin + (col - 1) * (plot_width + horizontal_spacing);
    y_offset = bottom_margin + (4 - row) * (plot_height + vertical_spacing);

    ax = axes('Units', 'centimeters', 'Position', [x_offset, y_offset, plot_width, plot_height]);

    % Calculate the mean and SEM
    mean_base = mean(power_fre_base_log{f}, 2);
    sem_base = sem(power_fre_base_log{f}, 2);
    mean_log = mean(power_fre_log{f}, 2);
    sem_log = sem(power_fre_log{f}, 2);

    % Plot the SEM as filled areas
    fill([roi_band; flipud(roi_band)], [mean_base - sem_base; flipud(mean_base + sem_base)], ...
         'k', 'FaceAlpha', 0.3, 'EdgeColor', 'none');
    hold on;
    fill([roi_band; flipud(roi_band)], [mean_log - sem_log; flipud(mean_log + sem_log)], ...
         'r', 'FaceAlpha', 0.3, 'EdgeColor', 'none');

    % Plot the mean lines
    plot(roi_band, mean_base, 'k', 'LineWidth', 1);
    plot(roi_band, mean_log, 'r', 'LineWidth', 1);

    xlim([2 100]);
    set(ax, 'tickdir', 'out', 'xminortick', 'on', 'ticklength', [0.03 0.03], ...
        'linewidth', 0.75, 'Fontname', 'Arial', 'fontsize', 6);
    xlabel('Frequency (Hz)', 'fontsize', 7);
    ylabel('Power (db)', 'fontsize', 7);
  set(ax, 'XTick', [2, 12, 35, 65, 100]);

    ylim_values = ylim;
   x_lines = [12, 35, 65, 100];

    for i = 1:length(x_lines)
        line([x_lines(i) x_lines(i)], [ylim_values(1) ylim_values(2)], 'Color', [0.5 0.5 0.5], ...
            'LineStyle', ':', 'LineWidth', 0.75);
    end

    hold off;
end

set(fig, 'PaperPositionMode', 'auto');
