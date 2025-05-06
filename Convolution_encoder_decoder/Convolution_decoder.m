% State encoding: 0='00', 1='01', 2='10', 3='11'
% RSC SISO Decoder for G(D) = [1, (1+D^2)/(1+D+D^2)] using BCJR Algorithm

function [LLR, u_hat] = rsc_siso_decoder(rx_sys, rx_par, sigma2)
    % Inputs:
    % - rx_sys: received systematic symbols (e.g. from BPSK: 0 -> +1, 1 -> -1)
    % - rx_par: received parity symbols
    %
    % Outputs:
    % - LLR: log-likelihood ratios of each bit
    % - u_hat: hard decisions (0 or 1)

    N = length(rx_sys);  % number of bits
    S = 4;               % 2-bit memory => 4 states

    % Define trellis transitions manually (starting from thetralli)
    % Each row: [from_state, input, to_state, systematic, parity]
    T = [
        0, 0, 0, 0, 0;
        0, 1, 2, 1, 1;
        1, 0, 0, 0, 1;
        1, 1, 2, 1, 0;
        2, 0, 1, 0, 0;
        2, 1, 3, 1, 1;
        3, 0, 1, 0, 1;
        3, 1, 3, 1, 0
    ];

       % Initialize alpha, beta
    alpha = zeros(N+1, S);
    beta = zeros(N+1, S);
    gamma = zeros(N, S, 2);  % for each state and input

    % Force initial state to be 00
    % Set initial state probability p(σ₀) — σ₀ = 0 is known
    alpha(1, :) = 0;
    alpha(1, 1) = 1;  % p(σ₀) = 1 if σ₀ = 00
    beta(end, :) = 1; % final probabilities all = 1

    % Precompute gamma
    for t = 1:N
        r_sys = rx_sys(t);
        r_par = rx_par(t);
        for i = 1:size(T, 1)
            s_from = T(i, 1)+1;
            input  = T(i, 2);
            s_to   = T(i, 3)+1;
            sys    = T(i, 4);
            par    = T(i, 5);
            expected = [1 - 2*sys, 1 - 2*par]; % BPSK mapping
            metric = exp(-((r_sys - expected(1))^2 + (r_par - expected(2))^2)/(2*sigma2));
            gamma(t, s_from, input+1) = gamma(t, s_from, input+1) + metric;
        end
    end

    % Forward recursion (alpha)
    for t = 1:N
        for i = 1:size(T, 1)
            s_from = T(i, 1)+1;
            input  = T(i, 2);
            s_to   = T(i, 3)+1;
            alpha(t+1, s_to) = alpha(t+1, s_to) + alpha(t, s_from) * gamma(t, s_from, input+1);
        end
        alpha(t+1, :) = alpha(t+1, :) / sum(alpha(t+1, :) + 1e-300);  % normalize with epsilon
    end

    % Backward recursion (beta)
    for t = N:-1:1
        for i = 1:size(T, 1)
            s_from = T(i, 1)+1;
            input  = T(i, 2);
            s_to   = T(i, 3)+1;
            beta(t, s_from) = beta(t, s_from) + beta(t+1, s_to) * gamma(t, s_from, input+1);
        end
        beta(t, :) = beta(t, :) / sum(beta(t, :) + 1e-300);  % normalize with epsilon
    end

    % Compute LLR for each bit
    LLR = zeros(1, N);
    for t = 1:N
        num = 0;
        den = 0;
        for i = 1:size(T, 1)
            s_from = T(i, 1)+1;
            input  = T(i, 2);
            s_to   = T(i, 3)+1;
            prob = alpha(t, s_from) * gamma(t, s_from, input+1) * beta(t+1, s_to);
            if input == 0
                num = num + prob;
            else
                den = den + prob;
            end
        end
        LLR(t) = log(num / den + 1e-300);  % add epsilon to avoid log(0)
    end

    % Hard decision
    u_hat = double(LLR < 0);
end

% 1. Define input message
u =[1 0 1 1 1 1];  % input bits

% 2. Encode with known RSC encoder (same one we used to build the trellis)
% Encoder uses y(t) = u(t) ⊕ u(t-2) ⊕ y(t-1) ⊕ y(t-2)

N = length(u);
y = zeros(1, N);  % parity
u_tm2 = 0;
y_tm1 = 0;
y_tm2 = 0;
for t = 1:N
    y(t) = mod(u(t) + u_tm2 + y_tm1 + y_tm2, 2);
    % shift history
    u_tm2 = u(t);
    y_tm2 = y_tm1;
    y_tm1 = y(t);
end

% 3. BPSK Modulate
x_sys = 1 - 2 * u;   % 0 → +1, 1 → -1
x_par = 1 - 2 * y;

% 4. Add AWGN
SNR_dB = 3;
SNR = 10^(SNR_dB/10);
sigma2 = 1 / (2 * SNR);  % for BPSK, Eb/N0 = SNR

rx_sys = x_sys + sqrt(sigma2) * randn(1, N);
rx_par = x_par + sqrt(sigma2) * randn(1, N);

% 5. Decode with your SISO decoder
[LLR, u_hat] = rsc_siso_decoder(rx_sys, rx_par, sigma2);

% 6. Display results
disp('Original:');
disp(u);
disp('Decoded:');
disp(u_hat);
disp('LLR:');
disp(LLR);
