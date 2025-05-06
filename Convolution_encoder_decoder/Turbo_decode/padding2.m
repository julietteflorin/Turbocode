function [b, w] = padding2(input)
%make b the size of a power of two
    b = input;
    % I need to first padd before doing the convolution code of the first one
    length_input = length(b);
    w = ceil(log2(length_input));%interleaver memory power of two 
    % padding b
    while length_input < 2^w
        b(end+1) = 0;
        length_input = length(b);
    end
end