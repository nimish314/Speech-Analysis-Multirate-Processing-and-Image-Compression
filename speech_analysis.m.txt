% SPEECH_ANALYSIS  Energy, ZCR, pitch, spectrogram and noise removal of speech
function speech_analysis
load mtlb                                    % built-in speech "MATLAB", Fs = 7418 Hz
x  = mtlb / max(abs(mtlb));  t = (0:numel(x)-1)'/Fs;
N  = round(0.030*Fs);  H = round(0.010*Fs);  % 30 ms frames, 10 ms hop
F  = buffer(x, N, N-H, 'nodelay');           % one frame per column
E  = sum(F.^2);                              % short-time energy
Z  = sum(abs(diff(sign(F)))) / (2*N);        % zero-crossing rate
tf = ((0:size(F,2)-1)*H + N/2) / Fs;         % frame centre times

% Pitch of loudest frame by autocorrelation (search 60-400 Hz)
[~,k] = max(E);  r = xcorr(F(:,k), 'coeff');  r = r(N+1:end);
lo = round(Fs/400);  [~,p] = max(r(lo:round(Fs/60)));
f0 = Fs / (p+lo-1);

% Add a 3 kHz whistle and remove it with a band-stop filter
xn = x + 0.3*sin(2*pi*3000*t);
y  = bandstop(xn, [2800 3200], Fs);
fprintf('Speech   : pitch = %.0f Hz | SNR noisy = %.1f dB, filtered = %.1f dB\n', ...
        f0, snr(x, xn-x), snr(x, y-x));

figure('Name','Speech analysis'); tiledlayout(4,1)
nexttile; plot(t, x);   title('Speech waveform'); xlabel('Time (s)')
nexttile; plot(tf, E);  title('Short-time energy (high = voiced)')
nexttile; plot(tf, Z);  title('Zero-crossing rate (high = unvoiced)')
nexttile; plot(t, [xn y]); legend('Noisy','Filtered'); title('Band-stop filtering')
figure('Name','Spectrogram'); spectrogram(x, hamming(N), N-H, 512, Fs, 'yaxis');
title('Spectrogram of speech')
end
