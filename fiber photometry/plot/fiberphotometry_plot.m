row_mean = mean(fiber(:, 800:1600), 2);

[~, sort_idx] = sort(row_mean, 'descend');

fiber_sorted = fiber(sort_idx, :);
fiber=fiber_sorted

fiber=fiber(:,1:2400)
subplot(2,2,1)
hold on
clim = [-5 5];
imagesc(fiber,clim);
colormap("parula") 
ylabel('# of Trial')
ylim([1 size(fiber,1)])
set(gca,'ytick',1:size(fiber,1)-1:size(fiber,1))
xlabel('Time (s)')
xlim([0 size(fiber,2)])
set(gca,'XTick',0:5*fs:(post+pre)*fs);
set(gca, 'XTickLabel', get(gca, 'XTick')/40 - pre);
set(gca, 'XTickLabelRotation', 360);
set(gca, 'FontSize', 6);
subplot(2,2,3)
hold on

% --- SEM ---
avg = mean(fiber,1);                         % 1×T
se  = std(fiber,0,1)/sqrt(size(fiber,1));    % 1×T
x   = 1:length(avg);

% --- Gaussian ---
win = max(5, round(1*fs));    
avg_g = smoothdata(avg, 'gaussian', win);
se_g  = smoothdata(se,  'gaussian', win);

% ---（avg_g ± se_g）---
upper = avg_g + se_g;
lower = avg_g - se_g;

h = fill([x, fliplr(x)], [lower, fliplr(upper)], 'r');
set(h,'FaceColor','r','FaceAlpha',0.2,'EdgeColor','none');

plot(x, avg_g, 'r', 'LineWidth', 1.5)

patch([x(1)+fs*pre, x(1)+fs*(pre+20), x(1)+fs*(pre+20), x(1)+fs*pre], ...
      [-3, -3, 4, 4], 'b', 'FaceAlpha', 0.2, 'EdgeColor', 'none')

xlabel('Time (s)')
ylabel('\Delta F/F(%)')
ylim([-5 2])
set(gca,'tickdir','out','ticklength',[0.02 0.02],'linewidth',0.5)
xlim([0 size(fiber,2)])
set(gca,'XTick',0:5*fs:(post+pre)*fs);
set(gca,'XTickLabelRotation',360);
set(gca,'FontSize',6)
set(gca,'XTickLabel', get(gca,'XTick')/fs - pre);   
