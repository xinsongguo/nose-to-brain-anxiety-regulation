fig = figure('name', 'symbol_heatmap', 'numbertitle', 'off');
set(gcf, 'visible', 'on', 'unit', 'centimeters', 'PaperUnits', 'centimeters', 'position', [0 0 20 20], 'color', 'w', 'PaperSize', [20, 15]);

for f = 3:3
    row = ceil(f / 3); 
    col = mod(f - 1, 3) + 1; 
    x_offset = left_margin + (col - 1) * (plot_width + horizontal_spacing);
    y_offset = bottom_margin + (3 - row) * (plot_height + vertical_spacing);
    ax = axes('Units', 'centimeters', 'Position', [x_offset, y_offset, plot_width, plot_height]);
  
    [Xq, Yq] = meshgrid(roi_time, freq{f}(roi_band));
    Zq = interp2(X, Y, mean(power_log{f}(roi_band, :, roi_trial), 3), Xq, Yq, 'linear');
    
    pcolor(ax, Xq, Yq, Zq);
    shading flat;  
    shading interp;  
    
    colormap(turbo);
    clim([-8 35]);  
    xlim([roi_time(1), roi_time(end)]);
    ylim([freq{f}(roi_band(1)), freq{f}(roi_band(end))]);
    
    xline1 = 0;
    line([xline1 xline1], ylim, 'Color', 'w', 'LineStyle', '--', 'LineWidth', 1);
    xline2 = 10;
    line([xline2 xline2], ylim, 'Color', 'w', 'LineStyle', '--', 'LineWidth', 1);
    
end


set(fig, 'PaperPositionMode', 'auto');
