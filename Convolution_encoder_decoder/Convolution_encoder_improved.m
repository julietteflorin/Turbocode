% G(D) = [1, (1 + D^2)/(1 + D + D^2)]

function codeword = rsc_encoder(input_bits)
    % G(D) = [1, (1 + D^2)/(1 + D + D^2)]
    
    N = length(input_bits);
    c = zeros(1, N); % parity output
    
    % Only need 2 saved data 
    v_tm2 = 0;
    v_tm1 = 0;

    for t = 1:N
        b_t = input_bits(t);
        
        % Parity bit computation:
        vn = mod(abs(b_t - v_tm1 - v_tm2),2);
        disp(vn)
        disp(v_tm2)
        c(t) = mod(abs(vn + v_tm2), 2);
        disp(c(t))
        % Update memory
        v_tm2 = v_tm1;
        v_tm1 = vn;
    end

    % output 
    codeword = reshape([input_bits; c], 1, []);
end


input = [1 1 1 1];
coded = rsc_encoder(input);
disp(coded);  % should output: [1 1 1 0 1 1 1 1]
