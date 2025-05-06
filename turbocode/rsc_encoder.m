function codeword = rsc_encoder(input_bits)
    % G(D) = [1, (1 + D^2)/(1 + D + D^2)]
    
    N = length(input_bits);
    codeword = zeros(1, N); % parity output
    
    % Only need 2 saved data 
    v_tm2 = 0;
    v_tm1 = 0;

    for t = 1:N
        b_t = input_bits(t);
        
        % Parity bit computation:
        vn = mod(abs(b_t - v_tm1 - v_tm2),2);
        codeword(t) = mod(abs(vn + v_tm2), 2);

        % Update memory
        v_tm2 = v_tm1;
        v_tm1 = vn;
    end
end