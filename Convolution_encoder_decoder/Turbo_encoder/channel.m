function channeloutput = channel(b, SNR_dB)

    
    % Extraire les bits systématiques (u) et parité (y)
    u = b(1:2:end);  % bits à position impaire: u0, u1, ...
    N = length(u);
    y = zeros(1, N);  % parity
    y = b(2:2:end);  % bits à position paire:  y0, y1, ...
    % 3. BPSK Modulate
    x_sys = 1 - 2 * u;   % 0 → +1, 1 → -1
    x_par = 1 - 2 * y;
    
    % 4. Add AWGN

    SNR = 10^(SNR_dB/10);
    sigma2 = 1 / (2 * SNR);  % for BPSK, Eb/N0 = SNR
    
    rx_sys = x_sys + sqrt(sigma2) * randn(1, N);
    rx_par = x_par + sqrt(sigma2) * randn(1, N);
end 