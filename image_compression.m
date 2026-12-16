% IMAGE_COMPRESSION  JPEG-style 8x8 block DCT compression
function image_compression
I = im2double(imread('cameraman.tif'));
T = dctmtx(8);
C = blockproc(I, [8 8], @(b) T*b.data*T');           % forward 2-D DCT per block
m = [2 3 4 6];  [cr, pq] = deal(zeros(size(m)));
figure('Name','Image compression'); tiledlayout(2,3)
nexttile; imshow(I); title('Original')
for k = 1:numel(m)
    mask = ((0:7)' + (0:7)) < m(k);                   % keep low-frequency coefficients
    R = blockproc(C, [8 8], @(b) T'*(b.data.*mask)*T); % drop the rest + inverse DCT
    cr(k) = 64/nnz(mask);  pq(k) = psnr(R, I);
    nexttile; imshow(R);
    title(sprintf('CR %.1f:1 | PSNR %.1f dB | SSIM %.2f', cr(k), pq(k), ssim(R, I)))
end
nexttile; plot(cr, pq, '-o'); xlabel('Compression ratio'); ylabel('PSNR (dB)');
title('Quality vs compression')
end
