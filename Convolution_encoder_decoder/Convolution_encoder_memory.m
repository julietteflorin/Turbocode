function codeword = rsc_encoder(input_bits)
    % Input: binary vector of input bits (e.g., [1 0 1 1])
    % Output: codeword = interleaved systematic/parity bits
    
    N = length(input_bits);
    y = zeros(1, N); % parity bits

    % Pad input with 2 zeros at the beginning
    u = [0 0 input_bits];  % so u(t+2) = actual input

    for t = 1:N
        % Feedback terms
        u_t   = u(t+2);    % u(t)
        u_tm2 = u(t);      % u(t-2)
        y_tm1 = 0;
        y_tm2 = 0;

        if t >= 2, y_tm1 = y(t-1); end
        if t >= 3, y_tm2 = y(t-2); end

        y(t) = mod(u_t + u_tm2 + y_tm1 + y_tm2, 2);
    end

    % Interleave [systematic, parity] into output
    codeword = zeros(1, 2*N);
    for t = 1:N
        codeword(2*t-1) = input_bits(t);  % systematic
        codeword(2*t)   = y(t);           % parity
    end
end


input = [1 0 1 1];
coded = rsc_encoder(input);
disp(coded);  % should print: [1 1 0 1 1 0 1 0]
