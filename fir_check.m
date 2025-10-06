%    Purp. and Func.: Plot frequency response of EDAS digitizer
%    
%    Input: coeficients in one column   
%    Output: frequency response, group delay and zero-pole distribution figures
%
%    Core function is "freqz": Convert Z transform to Fourier transform
%                      sum(b[n]*z^[-n]) = sum(b[n]*exp[-j*wn])
%--------------------------------------------------------------------------
%    function [H, w] = my_freqz(b, n_points)                              |
%        if nargin < 2                                                    |
%            n_points = 512;                                              |
%        end                                                              |
%        w = linspace(0, pi, n_points);  % Normalized frequency           |
%        H = zeros(1, n_points);                                          |
%        N = length(b);                                                   |
%        for k = 1:n_points                                               |
%            omega = w(k);  % Current frequency point                     |
%            H(k) = sum(b .* exp(-1j * omega * (0:N-1)));  % Calculate    |
%        end                                                              |
%    end                                                                  |
%--------------------------------------------------------------------------
%    23/09/2025  @NTU     Initial Coding       Author: Ye Qingdong

clc;
clear all;
%-------------------------------------Set Parameters---------------------------------------------%
data = load('TEST133.txt');  % "lh" for linear filter while "mh" for minimal filter
Npoints = 1024;                % length of points used to calculate fourier transform
%-----------------------------------------------------------------------------------------------%

fprintf(['#--------------------------------------------------------------------------\n',...
         'Ensure that the coefficients are in the correct order; ', ...
         'sometimes they are in reverse order.\n', ...
         'If you find the zeros outside the unit circle ', ...
         'when applying this script to a minimal phase filter, ', ...
         'please flip the coefficients.\n',...
         '--------------------------------------------------------------------------#\n']);
     
if length(data) == 135
    fprintf(['Length of fir coefficients is %d, for EDAS this means to decimate by 2, such as\n',...
        '1000-->500, 400-->200, 200-->100, and 100-->50 etc.\n'], length(data));
elseif length(data) == 25
    fprintf(['Length of fir coefficients is %d, for EDAS this means to decimate by 2, only used',...
        'in the first step (2000-->1000)\n'], length(data));
elseif length(data) == 71
    fprintf(['Length of fir coefficients is %d, for EDAS this means to decimate by 5, such as ', ...
             '2000-->400, 200-->40 etc.\n'], length(data));
else
    fprintf('warning: input may not EDAS filter coefficients, length is %d\n', length(data));
end

defaultFs = 1000;
while true
    str = input('Input the sample rate (sps)£¬press "enter" will adopt default 1000: ', 's');  % receive str
    if isempty(str)  % if null, 
        fs = defaultFs;
        fprintf('No input£¬adopt the default sample rate is %d Hz\n', fs);
        break;
    else
        fs = str2double(str);  % a string
        if isnan(fs) || fs <= 0  % NAN or less than 0
            fprintf('a invalid input£¬please input a positive number\n');
        else
            break;  %Valid input, break out of the loop
        end
    end
end
%fs = 1000;    %for Edas the sample rate 1000 (to 500), 400 (to 200) and 200 (to 100) share the name filter.
data = flip(data);            % Ensure the correct order
[H,w] = freqz(data,1,Npoints);
f = w/pi * (fs/2);
mag_db = 20 * log10(abs(H) + eps);

% plot
figure(1);

subplot(2,1,1);
plot(f, mag_db, 'LineWidth', 1.5);
xlabel('Frequency (Hz)', 'FontName', 'Times New Roman');
ylabel('Amplitude', 'FontName', 'Times New Roman');
set(gca,'FontName','Times New Roman')
title('Frequency Response of FIR Filter', 'FontName', 'Times New Roman');
grid on;

subplot(2,1,2);
plot(f, phase(H), 'LineWidth', 1.5);
xlabel('Frequency (Hz)', 'FontName', 'Times New Roman');
ylabel('Phase (radians)', 'FontName', 'Times New Roman');
set(gca,'FontName','Times New Roman')
title('Phase Response of FIR Filter', 'FontName', 'Times New Roman');
grid on;

%---------------------------Group delay ----------------------------%
[gd, w_gd] = grpdelay(data, 1, Npoints);
gds = gd/fs;
f_gd = w_gd/pi * (fs/2);

figure(2)
plot(f_gd, gds, 'LineWidth', 1.5);
xlabel('Frequency (Hz)', 'FontName', 'Times New Roman');
ylabel('Group Delay (Seconds)', 'FontName', 'Times New Roman');
set(gca,'FontName','Times New Roman')
title('Group Delay of the Filter', 'FontName', 'Times New Roman');
grid on;

mean_delays = mean(gd);
mean_delayt = mean(gds);
fprintf('Mean group delay is %.3f samples.\n', mean_delays);
fprintf('Mean group delay is %.3f seconds.\n', mean_delayt);

figure(3)
data = data(:).';  % column to row
%[z, p, k] = tf2zpk(data, 1);
%--------The zplane function can directly recognize num and den, so tf2zpk is not always necessary---------% 
zplane(data, 1);
title('Zeros and Poles of FIR filter', 'FontName', 'Times New Roman');
set(gca, 'FontName', 'Times New Roman');
grid on;

