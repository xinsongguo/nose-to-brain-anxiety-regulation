close all;clear;clc
fs = 40;
pre = 20;
post = 50;
% % Select the folders to be analyzed
FolderList = uipickfiles;

%% Analysis
for i = 1:size(FolderList,2)
    % Determine the current subfolder name
    selected_path = FolderList{i};
    cd(selected_path);
    work_folder = selected_path(find(selected_path == '\',1,'last')+1:end);
    disp([work_folder,' is being processed . . .']);

% Load Cal_signal
load('20260416_7hz_04mouse_Cal470.mat');
cal_row = data;
roi1 = cal_row(:,2)    %%% 
roi2 = cal_row(:,3)    %%% 
roi3 = cal_row(:,4)    %%% 
roi4 = cal_row(:,5)    %%% 
roi = roi2
load('20260416_7hz_04mouse_Cal405.mat');
calcontrol_row = data;
roi_control1 = calcontrol_row(:,2)      %%%%
roi_control2 = calcontrol_row(:,3)      %%%%
roi_control3 = calcontrol_row(:,4)      %%%%
roi_control4 = calcontrol_row(:,5)      %%%%
roi_control = roi_control3

% Find Event
load('20260416_7hz_04mouse_Event.mat');
event_row = data(:,2)
event_half = event_row(1:2:end, :);

event = find(diff(event_half)==1);
Index_e = event(1);
for e = 1:length(event)-1
    if event(e+1)-event(e)>5*fs
        Index_e = [Index_e,event(e+1)];
    end
end

 fiber = [];
        for i = 1:length(Index_e)
            F0 = mean(roi(Index_e(i) - pre * fs+1:Index_e(i)));        % mean of baseline
            F0_control = mean(roi_control(Index_e(i) - pre * fs+1:Index_e(i)));        % mean of baseline
            fiber(i,:) = (roi(Index_e(i) - pre * fs+1:Index_e(i) + post * fs) - F0)/F0*100;                  % deltaF/F (%)
            fiber_control(i,:) = (roi_control(Index_e(i) - pre * fs+1:Index_e(i) + post * fs) - F0_control)/F0_control*100;
        end
end

%% Plot
fig  = figure('name','roi01','numbertitle','off');  %%%%

subplot(2,2,1)
hold on
clim = [-6 3];
imagesc(fiber,clim);
colormap(hot)
ylabel('# of Trial')
ylim([1 size(fiber,1)])
set(gca,'ytick',1:size(fiber,1)-1:size(fiber,1))
xlabel('Time (s)')
xlim([0 size(fiber,2)])
set(gca,'XTick',0:5*fs:(post+pre)*fs);
set(gca, 'XTickLabel', get(gca, 'XTick')/40 - pre);
set(gca, 'XTickLabelRotation', 360);
set(gca, 'FontSize', 6);

patch([fs*pre fs*(pre+20) fs*(pre+20) fs*pre],[-3 -3 1 1], 'b', 'FaceAlpha', 0.2, 'EdgeColor', 'none')
axes1 = axes('parent',fig,'position',[0.85 0.35 0.08 .1],'fontsize',8);
hold(axes1,'all')
ch = colorbar();caxis(clim);axis off;set(ch,'ticks',(-6:3:3));ch.Label.String = '\Delta F/F(%)';

subplot(2,2,3)
hold on
avg = mean(fiber,1);
avg_control = mean(fiber_control,1)
se = std(fiber,0,1)/sqrt(size(fiber,1));
se_control = std(fiber_control,0,1)/sqrt(size(fiber_control,1));
x = 1:length(avg);
x_control = 1:length(avg_control);
h=fill([x,x(end:-1:1)],[avg-se,avg(end:-1:1)+se(end:-1:1)],'r');
h_control=fill([x_control,x_control(end:-1:1)],[avg_control-se_control,avg_control(end:-1:1)+se_control(end:-1:1)],'b');
set(h,'FaceColor','r','FaceAlpha',0.2,'EdgeColor','none');
set(h_control,'FaceColor','b','FaceAlpha',0.2,'EdgeColor','none');
plot(x,avg,'r','LineWidth',1.5)
plot(x_control,avg_control,'b','LineWidth',1.5)

patch([x(1)+fs*pre x(1)+fs*(pre+20) x(1)+fs*(pre+20) x(1)+fs*pre],[-3 -3 4 4], 'b', 'FaceAlpha', 0.2, 'EdgeColor', 'none')
xlabel('Time (s)')
ylabel('\Delta F/F(%)')
ylim([-5 5])
set(gca,'tickdir','out','ticklength',[0.02 0.02],'linewidth',0.5)
xlim([0 size(fiber,2)])
set(gca,'XTick',0:5*fs:(post+pre)*fs);
set(gca, 'XTickLabelRotation', 360);
set(gca, 'FontSize', 6);
set(gca, 'XTickLabel', get(gca, 'XTick')/40 - pre);

%% Save
print(fig,fig.Name,'-djpeg','-r300');
