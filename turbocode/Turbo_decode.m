function final_output = Turbo_decode(concatenated_output, iteration, SNR_dB)
    b = concatenated_output;
    N = numel(b);
    SNR = 10^(SNR_dB/10);
    sigma2 = 1 / (2 * SNR*3);  % for BPSK, Eb/N0 = SNR
    
    outputchannel = 1 - 2 * b + sqrt(sigma2) * randn(1, N);
    
    % Extract the systematic bits and the parity bits
    b_sys = outputchannel(1:3:end);
    b_par1 = outputchannel(2:3:end);
    b_par2 = outputchannel(3:3:end);
    
    
    %newb = algintrlv(b_sys,num,'takeshita-costello',k,h)
    
    
    %Length of each parts
    length_sys = length(b_sys);
    length_par1 = length(b_par1);
    length_par2 = length(b_par2);
    
    %Interleave the first message
    %w_sys = ceil(log2(length_sys));
    num = length(b_sys);
    k= num/2 - 1;
    h=ceil((num-1)/2);
    b_sys_interleaved = algintrlv(b_sys,num,'takeshita-costello',k,h);  %BGI(b_sys,w_sys);
    
    
    LLR_part2_Interleaved_inversed = zeros(1, length_sys);  % no prior knowledge → p(d=0)=p(d=1)=0.5
    LLR_part1_Interleaved = zeros(1, length_sys);
    for i = 1:iteration
        % FBA 1 and 2
        [LLR_part1, ~] = rsc_siso_decoder(b_sys, b_par1, sigma2, LLR_part2_Interleaved_inversed);
        [LLR_part2, test] = rsc_siso_decoder(b_sys_interleaved, b_par2, sigma2, LLR_part1_Interleaved);
    
        % Interleave the probabilistic information
        LLR_part1_Interleaved = algintrlv(LLR_part1,num,'takeshita-costello',k,h);%BGI(LLR_part1, w_sys);
        LLR_part2_Interleaved_inversed = algdeintrlv(LLR_part2,num,'takeshita-costello',k,h); %BGIInverse(LLR_part2, w_sys);
    end
    
    
    final_output = algdeintrlv(test,num,'takeshita-costello',k,h); % BGIInverse(test, w_sys);
end
    % % Display results
% disp('Original:');
% disp(LLR_part1);
% disp('Decoded:');
% disp(final_output);
