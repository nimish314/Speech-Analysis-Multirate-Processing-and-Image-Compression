% MULTIRATE_PROCESSING  Decimation, interpolation and sample-rate conversion
function multirate_processing
load mtlb;  x = mtlb;  M = 2;
xa = downsample(x, M);                       % no filter -> aliasing
xd = decimate(x, M);                         % anti-alias low-pass + downsample
xi = interp(xd, M);  xi = xi(1:numel(x));    % upsample + interpolation filter
xr = resample(x, 3, 2);                      % fractional rate change 3/2
fprintf('Multirate: Fs %g -> %g -> %g Hz, resample = %g Hz | reconstruction SNR = %.1f dB\n', ...
        Fs, Fs/M, Fs, Fs*3/2, snr(x, x-xi));

sig  = {x, xa, xd, xi, xr};   fs = Fs*[1 1/M 1/M 1 3/2];
name = {'Original','Downsample (aliased)','Decimate','Interpolated back','Resample 3/2'};
figure('Name','Multirate processing'); tiledlayout(3,2)
for k = 1:5
    [P,f] = pwelch(sig{k}, [], [], [], fs(k));
    nexttile; plot(f, 10*log10(P)); xlabel('Hz'); ylabel('dB');
    title(sprintf('%s (Fs = %g Hz)', name{k}, fs(k)))
end
end
