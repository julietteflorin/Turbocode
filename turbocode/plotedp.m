% generate random input bits
inputBits = randi([0 1], 1, 256*256);

[encodedText, originalBits] = Turbo_encode(inputBits);

% list of decoding iterations and SNR points
iterations = [1, 2, 3, 6, 18];
SNR_dB     = [-10 -9 -8 -7 -6 -5 -4 -3 -2 -1 0];%linspace(-10,0, 10);

% pre-allocate BER matrix: rows = SNR points, cols = different iteration counts
ber = zeros(numel(SNR_dB), numel(iterations));

% open a new figure and hold on for multiple curves
figure;
hold on;

% for each number of iterations...
for ii = 1:numel(iterations)
    iter = iterations(ii);
    
    % for each SNR point...
    for jj = 1:numel(SNR_dB)
        % decode and compute bit-error rate
        decoded = Turbo_decode(encodedText, iter, SNR_dB(jj));
        ber(jj,ii) = sum(decoded ~= originalBits)/numel(originalBits);
    end
    
    % plot the BER curve for this iteration count
    plot(SNR_dB, ber(:,ii), '-o', 'LineWidth', 1.5);
end

set(gca,'YScale','log');
xlabel('SNR (dB)');
ylabel('Bit Error Rate');
legend(arrayfun(@(n) sprintf('%d iterations', n), iterations, 'UniformOutput', false), ...
       'Location','southwest');
grid on;
