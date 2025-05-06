function [logFIM, u_hat] = rsc_siso_decoder(rx_sys, rx_par, sigma2, L_int)
    N = length(rx_sys);  % number of bits
    S_num = 4;           % Number of states: 00, 10, 11, 01

    % Transition logic using matrices C and S
    C = [0,1,1,0;         % parity bit: row = input (0 or 1), col = state
         1,0,0,1];
    S = [0,2,3,1;         % next state: row = input (0 or 1), col = state
         1,3,2,0];

    % Initialize alpha, beta, gamma
    alpha = zeros(N+1, S_num);
    beta = zeros(N+1, S_num);
    gamma = zeros(N, S_num, 2);

    alpha(1, :) = 0;
    alpha(1, 1) = 1; % start from state '00'
    beta(end, :) = 1;

    % Compute gamma
    %representing the likelihood of a specific transition occurrin
    for t = 1:N
        r_sys = rx_sys(t);
        r_par = rx_par(t);
    
        % Convert prior LLR to probabilities
        L = L_int(t);
        p_d = [exp(L)/(1+exp(L)), 1/(1+exp(L))];  % p(d=0), p(d=1)
    
        for s = 0:S_num-1
            for u = 0:1
                
                s_next = S(u+1, s+1);

                %For Gamma
                p = C(u+1, s+1);
    
                sys_bpsk = 1 - 2 * u;
                par_bpsk = 1 - 2 * p;
    
                p_xq = exp(-((r_sys - sys_bpsk)^2 + (r_par - par_bpsk)^2) / (2*sigma2));
    
                gamma(t, s+1, u+1) = p_d(u+1) * p_xq;  
                % Forward alpha
                alpha(t+1, s_next+1) = alpha(t+1, s_next+1) + alpha(t, s+1) * gamma(t, s+1, u+1);
            end
            
        end
       alpha(t+1, :) = alpha(t+1, :) / sum(alpha(t+1, :) + 1e-300);
 
    end


    % Backward beta you need all the gamma already written
    for t = N:-1:1
        for s = 0:S_num-1
            for u = 0:1
                s_next = S(u+1, s+1);
                beta(t, s+1) = beta(t, s+1) + beta(t+1, s_next+1) * gamma(t, s+1, u+1);
            end
        end
        beta(t, :) = beta(t, :) / sum(beta(t, :) + 1e-300);
    end

    % Computing the choice
    logFIM = zeros(1, N);
    epsilon = 1e-300;  % To avoid log(0)
    
    for t = 1:N
        Probability_d0 = 0;
        Probability_d1 = 0;
    
        for s = 0:S_num-1
            for u = 0:1
                s_next = S(u+1, s+1);
                prob = alpha(t, s+1) * gamma(t, s+1, u+1) * beta(t+1, s_next+1);
    
                if u == 0
                    Probability_d0 = Probability_d0 + prob;
                else
                    Probability_d1 = Probability_d1 + prob;
                end
            end
        end
    
        % Compute log-likelihood ratio with safe division
        logFIM(t) = log((Probability_d0 + epsilon) / (Probability_d1 + epsilon));
    end
    
    % Hard decision
    u_hat = double(logFIM < 0);
end



%def 
b = [1 1 1 0 1 1 1 1]

% Extraire les bits systématiques (u) et parité (y)
u = b(1:2:end);  % bits à position impaire: u0, u1, ...
N = length(u);
y = b(2:2:end);  % bits à position paire:  y0, y1, ...
% 3. BPSK Modulate
x_sys = 1 - 2 * u;   % 0 → +1, 1 → -1
x_par = 1 - 2 * y;

% 4. Add AWGN
SNR_dB = 3;
SNR = 10^(SNR_dB/10);
sigma2 = 1 / (2 * SNR);  % for BPSK, Eb/N0 = SNR

rx_sys = x_sys + sqrt(sigma2) * randn(1, N);
rx_par = x_par + sqrt(sigma2) * randn(1, N);

L_int = zeros(1, N);  % no prior knowledge → p(d=0)=p(d=1)=0.5

% 5. Decode with your SISO decoder
[LLR, u_hat] = rsc_siso_decoder(rx_sys, rx_par, sigma2, L_int);

% 6. Display results
disp('Original:');
disp(u);
disp('Decoded:');
disp(u_hat);
disp('LLR:');
disp(LLR);