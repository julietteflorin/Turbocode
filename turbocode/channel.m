function outputchannel = channel(b, sigma2)

    
    %BPSK Modulate
    bn = 1 - 2 * b;   
    N = length(b);
    outputchannel = bn + sqrt(sigma2) * randn(1, N);
end 