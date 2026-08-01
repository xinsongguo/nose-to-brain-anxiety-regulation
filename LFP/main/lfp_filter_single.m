clear;clc

% Set default parameters
fs   = 1000; 
bin  = 0.1;
pre  = 4;   
post = 5;

%% Analysis    
    % Find Event
     load('AIF01.mat');
    event_raw = find(diff(AIF01)>400); 
    event = event_raw(1);
    for e = 1:length(event_raw)-1
        if event_raw(e+1)-event_raw(e)>5*fs
            event = [event,event_raw(e+1)];
        end
    end

    % Load LFP
    load('FP02.mat') %%%
    lfp_raw = FP02;  %%%
    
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

 % butterfilter
figure(1);
fs = 1000;
Wp=[65 95]/(fs/2);                                          
Ws=[1 100]/(fs/2);                                          
Rp = 3;             
Rs = 30;            
[N1,wn] =buttord(Wp,Ws,Rp,Rs);
[b,a]=butter(N1,wn,'bandpass');

%滤波
lfp_demo = lfp(1,:);                   
n = round(4*fs)
f= linspace(-fs/2,fs/2-1,n)
Signal_Filter=filter(b,a,lfp_demo);

%频谱
N = length(Signal_Filter);
y0 = abs(fftshift(fft(Signal_Filter./(n))));


%plot
subplot(221)
plot(Signal_Filter);
ylim([-0.2,0.2])
