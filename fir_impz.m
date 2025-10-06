%    Purp. and Func.: Plot impulse and step responses for EDAS filters
%    
%    Input: one column of coefficients  
%    Output: figures of impulse function (at t=0), impulse responses for linear and minimal phase fir filters
%            figures of step function (at t=0), step responses for linear and minimal phase fir filters  

%    For impulse response the core function is "impz", actually y[n]=h[n] because input is an impulse   
%    For step response the key function is "filter", actually do convolution y[n]=sum(b[k]*x[n-k])

%    24/09/2025  @NTU        Initial Coding        Author: Ye Qingdong

clc;
clear all;
fprintf(['#--------------------------------------------------------------------------\n',...
         'Ensure that the coefficients are in the correct order; ', ...
         'sometimes they are in reverse order.\n', ...
         '--------------------------------------------------------------------------#\n']);
%-------------------------------Set  Parameters-----------------------------
datal = load('EDAS_lh135.txt');  % "lh" for linear filter 
datam = load('EDAS_mh135.txt');  % while "mh" for minimal phase filter
Fs = 200;
%---------------------------------------------------------------------------

bl = flip(datal);     % Ensure the correct order of the coefficients
al = 1;
[h, t] = impz(bl,al);
t = t/Fs;
x = zeros(length(t)+20,1);
x(21) = 1;

delta = t(2) - t(1);
t_left = -20*delta:delta:(-delta);
tp = [t_left t'];
figure(1);
subplot(311)
stem(tp,x,'LineWidth',1.5)
ylim([0.05 1.1])
%xlabel('Time/s', 'FontName', 'Times New Roman');
ylabel('Amplitude', 'FontName', 'Times New Roman');
set(gca,'FontName','Times New Roman','LineWidth',1.5)
title('Impulse Input', 'FontName', 'Times New Roman');
grid on; 

hl = zeros(20,1);
hp = [hl' h'];
subplot(312)
plot(tp,hp,'LineWidth',1.5)
%xlabel('Time/s', 'FontName', 'Times New Roman');
ylabel('Amplitude', 'FontName', 'Times New Roman');
set(gca,'FontName','Times New Roman','LineWidth',1.5)
title('Impulse Response (Linear Phase Filter)', 'FontName', 'Times New Roman');
grid on;

bm = flip(datam);
am = 1;
[hh, t] = impz(bm,am);
hhp = [hl' hh'];
subplot(313)
plot(tp,hhp,'LineWidth',1.5)
xlabel('Time/s', 'FontName', 'Times New Roman');
ylabel('Amplitude', 'FontName', 'Times New Roman');
set(gca,'FontName','Times New Roman','LineWidth',1.5)
title('Impulse Response (Minimal Phase Filter)', 'FontName', 'Times New Roman');
grid on;

%----------------------------- Plot for figure 2-----------------------------
figure(2);

% 1. plot step function
subplot(311);
step_input = [zeros(1,20), ones(1, length(t))];  % Step input: starts at 0 and jumps to 1
plot(tp, step_input, 'LineWidth', 1.5);
ylim([0 1.2]);  % Limit y-axis to keep it within range
ylabel('Amplitude', 'FontName', 'Times New Roman');
set(gca, 'FontName', 'Times New Roman', 'LineWidth', 1.5);
title('Step Input', 'FontName', 'Times New Roman');
grid on;

% 2. Step response for linear filter
linear_step_response = filter(h, al, step_input);  % Get the step response for linear filter
subplot(312);
plot(tp, linear_step_response, 'LineWidth', 1.5);
ylabel('Amplitude', 'FontName', 'Times New Roman');
set(gca, 'FontName', 'Times New Roman', 'LineWidth', 1.5);
title('Step Response (Linear Phase Filter)', 'FontName', 'Times New Roman');
grid on;

% 3. Step response for minimal phase filter
bm = flip(datam);  % For minimal phase filter
am = 1;
[hh, t] = impz(bm, am);
minimal_step_response = filter(hh, am, step_input);  % Get the step response for minimal filter
subplot(313);
plot(tp, minimal_step_response, 'LineWidth', 1.5);
xlabel('Time/s', 'FontName', 'Times New Roman');
ylabel('Amplitude', 'FontName', 'Times New Roman');
set(gca, 'FontName', 'Times New Roman', 'LineWidth', 1.5);
title('Step Response (Minimal Phase Filter)', 'FontName', 'Times New Roman');
grid on;


