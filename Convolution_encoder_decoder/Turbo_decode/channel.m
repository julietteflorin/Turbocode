function outputchannel = channel(b, SNR_dB)

    
    %BPSK Modulate
    bn = 1 - 2 * b;   
    %Add AWGN
    SNR = 10^(SNR_dB/10);
    sigma2 = 1 / (2 * SNR);  % for BPSK, Eb/N0 = SNR
    
    N = length(b);
    outputchannel = bn + sqrt(sigma2) * randn(1, N);
end 