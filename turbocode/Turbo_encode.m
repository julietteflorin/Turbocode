function [encodedtext, b] = Turbo_encode(input)    

    %input = [1 1 1 1 0 0 1 1 0 0 0 1 0 0 0 0 0 0 0 0 0 0 0 0 0 1 0 1 0 1 0];
    % First I need to padd it throough the interleaver to get the end input
    % bits
    b = padding2(input);
    
    % we now need the padded message to go through a first convolution code
    first_coded = rsc_encoder(b);
    % we also need after, going through interleaver to go through the second
    % convolution code
    %[newb, interleavermatrix] = BGI(b, w);
    num = length(b);
    k= num - 1;
    h=ceil((num-1)/2);
    newb = algintrlv(b,num,'takeshita-costello',k,h);
    
    second_coded = rsc_encoder(newb);
    %we now need to concatinate the two code 
    len = numel(b);
    
    encodedtext = [];
    % Concatenate according to pattern: 2 from first, then 1 from second
    for i = 1:len
        encodedtext = [encodedtext, b(i), first_coded(i), second_coded(i)];
    end
end
