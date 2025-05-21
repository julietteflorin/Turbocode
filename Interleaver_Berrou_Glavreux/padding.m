function [b, w] = padding(input)
    b = input;
    % I need to first padd before doing the convolution code of the first one
    length_input = length(b);
    w = ceil(log2(length_input));%interleaver memory power of two 
    if rem(w,2) == 1
        w = w + 1;
    end
    % padding b
    while length_input < w * w
        b(end+1) = 0;
        length_input = length(b);
    end
end