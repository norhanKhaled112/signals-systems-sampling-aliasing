clear; 
clc;
close all;


f_sig   = 250;                 % Signal frequency in Hz
fs_good = 2000;                % Good sampling frequency in Hz
fs_low  = 2000;                 % Second/test sampling frequency in Hz
t_end   = 0.04;                % Duration in seconds (40 ms)

nyquist_rate = 2 * f_sig;
t_cont = 0 : 1/max(20000, 40*f_sig) : t_end;
x_cont = sin(2*pi*f_sig*t_cont);

%% 2. Proper Sampling
t_good = 0 : 1/fs_good : t_end;
x_good = sin(2*pi*f_sig*t_good);

%% 3. Second Sampling Case (Aliasing vs. No Aliasing)
t_low = 0 : 1/fs_low : t_end;
x_low = sin(2*pi*f_sig*t_low);

has_aliasing = (fs_low < nyquist_rate);

if has_aliasing
    % Fold into first Nyquist zone [0, fs_low/2]
    f_fold = mod(f_sig, fs_low);
    if f_fold > fs_low / 2
        f_alias = fs_low - f_fold;
    else
        f_alias = f_fold;
    end
    x_alias_curve = sin(2*pi*f_alias*t_cont);
    status_text = sprintf('Under-Sampling (f_s = %.0f Hz < %.0f Hz -> Alias %.1f Hz)', fs_low, nyquist_rate, f_alias);
else
    f_alias = f_sig;
    status_text = sprintf('Sampling Above Nyquist (f_s = %.0f Hz >= %.0f Hz -> No Aliasing, %.0f Hz)', fs_low, nyquist_rate, f_sig);
end

%% 4. Plot Comparison
figure('Name', 'Sampling and Aliasing Demonstration', 'NumberTitle', 'off');

% Subplot 1: Original
subplot(3, 1, 1);
plot(t_cont*1000, x_cont, 'b', 'LineWidth', 1.2);
title(sprintf('1. Original Signal (f_{sig} = %.0f Hz, Nyquist Rate = %.0f Hz)', f_sig, nyquist_rate));
xlabel('Time (ms)'); ylabel('Amplitude');
grid on;

% Subplot 2: Good Sampling
subplot(3, 1, 2);
plot(t_cont*1000, x_cont, 'b:', 'LineWidth', 1); hold on;
stem(t_good*1000, x_good, 'g', 'filled', 'MarkerSize', 4);
plot(t_good*1000, x_good, 'g--', 'LineWidth', 1); hold off;
title(sprintf('2. Proper Sampling (f_s = %.0f Hz)', fs_good));
xlabel('Time (ms)'); ylabel('Amplitude');
grid on;

% Subplot 3: Test / Aliasing Case
subplot(3, 1, 3);
plot(t_cont*1000, x_cont, 'b:', 'LineWidth', 1); hold on;
stem(t_low*1000, x_low, 'r', 'filled', 'MarkerSize', 5);
plot(t_low*1000, x_low, 'y-', 'LineWidth', 1.2);

if has_aliasing
    plot(t_cont*1000, x_alias_curve, 'm--', 'LineWidth', 1.1);
    legend( ...
        sprintf('Original (%.0f Hz)', f_sig), ...
        sprintf('Samples (%.0f Hz)', fs_low), ...
        'Connected Samples', ...
        sprintf('Aliased Wave (%.1f Hz)', f_alias), ...
        'Location', 'best');
else
    legend( ...
        sprintf('Original (%.0f Hz)', f_sig), ...
        sprintf('Samples (%.0f Hz)', fs_low), ...
        'Connected Samples', ...
        'Location', 'best');
end
hold off;

title(['3. ' status_text]);
xlabel('Time (ms)'); ylabel('Amplitude');
grid on;

%% 5. Print Summary in Command Window
fprintf('\n--- Sampling & Aliasing Summary ---\n');
fprintf('Signal Frequency (f_sig) : %.1f Hz\n', f_sig);
fprintf('Nyquist Rate (2 * f_sig) : %.1f Hz\n', nyquist_rate);
fprintf('Good Sampling Rate (f_s) : %.1f Hz\n', fs_good);
fprintf('Test Sampling Rate (f_s) : %.1f Hz\n', fs_low);
if has_aliasing
    fprintf('Status                   : Aliasing occurs (Apparent frequency = %.1f Hz)\n', f_alias);
else
    fprintf('Status                   : No aliasing (Apparent frequency = %.1f Hz)\n', f_sig);
end
