close all;clear;clc
% Set default parameters
fs   = 1000; 
bin  = 0.1;
pre  = 10;   
post = 20;
% Select the folders to be analyzed
FolderList = uipickfiles;

%% Analysis
mice_odor_power = [];
for i = 1:size(FolderList,2)
    
    % Determine the current subfolder name
    selected_path = FolderList{i};
    cd(selected_path);
    work_folder = selected_path(find(selected_path == '\',1,'last')+1:end);
    disp([work_folder,' is being processed . . .']);
    
    % Find Event
     load('AIF01.mat');
    event_raw = find(diff(AIF01)>800); 
    event = event_raw(1);
    for e = 1:length(event_raw)-1
        if event_raw(e+1)-event_raw(e)>5*fs
            event = [event,event_raw(e+1)];
        end
    end

    
    % Load LFP
    load('FP07.mat') %%%
    lfp_raw = FP07;  %%%
    
    % Split 'lfp_raw' by 'event'
    for j = 1:length(event)
        lfp(j,:) = lfp_raw(event(j)-pre*fs+1:event(j)+post*fs,1);
    end
    
    % STFT
    bin = 0.1;
    window = hamming(1*fs);
    noverlap = (1-bin)*fs;
    nfft = max(256,2^nextpow2(length(window)));
    for k = 1:length(event)
        [~,freq,time,power(:,:,k)] = spectrogram(lfp(k,:),window,noverlap,nfft,fs);
    end

end
%% Plot
roi_time = time-pre;
roi_band = find(freq >= 65 ,1,'first'):find(freq <= 95,1,'last');
roi_trial = 1:20;
fig  = figure('name','09mosue_03LFP_2hz_AON','numbertitle','off');  %%%%
set(gcf,'visible','on','unit','centimeters','PaperUnits','centimeters','PaperPosition',[0,0,30,15],'color','w','PaperSize',[20,15]);

% Surf
subplot(221)
surf(roi_time,freq(roi_band),mean(power_log(roi_band,:,roi_trial),3));
view(2); shading interp;
colorbar
caxis([-10 30])
xlim([roi_time(1),roi_time(end)]); ylim([freq(roi_band(1)),freq(roi_band(end))]);
set(gca,'tickdir','out','ticklength',[0,0],'linewidth',0.0001,'Fontname', 'Arial','fontsize',6);
xlabel('Time (s)','fontsize',9);ylabel(('Frequency (Hz)'),'fontsize',9);


% Plot
subplot(222)
power_trial = squeeze(mean(power_log(roi_band,:,roi_trial),1));
plot_shadow(roi_time, mean(power_trial,2), sem(power_trial,2), 'k')

set(gca,'tickdir','out','ticklength',[0.03 0.03],'linewidth',0.75,'Fontname', 'Arial','fontsize',6);
xlabel('Time (s)','fontsize',9);ylabel(' Power','fontsize',9);

%% Save
 print(fig,fig.Name,'-djpeg','-r300');