function codeword = rsc_encoder(input_bits)
    % G(D) = [1, (1 + D^2)/(1 + D + D^2)]
    
    N = length(input_bits);
    y = zeros(1, N); % parity output
    
    % Initialize past values
    u_tm2 = 0;
    u_tm1 = 0;
    y_tm1 = 0;
    y_tm2 = 0;

    for t = 1:N
        u_t = input_bits(t);
        
        % Parity bit computation:
        % y(t) = u(t) + u(t-2) + y(t-1) + y(t-2)
        y(t) = mod(u_t + u_tm2 + y_tm1 + y_tm2, 2);

        % Update memory
        u_tm2 = u_tm1;
        u_tm1 = u_t;
        y_tm2 = y_tm1;
        y_tm1 = y(t);
    end

    % Interleave: [u1, y1, u2, y2, ...]: this is only to have the right
    % output 
    codeword = reshape([input_bits; y], 1, []);
end


input = [1 1 1 1];
coded = rsc_encoder(input);
disp(coded);  % should output: [1 1 0 1 1 0 1 0]
