
function [newb, interleaveremat] = BGIInverse(input_b, size_w)
        table = [17 37 19 29 41 23 13 7];
        % Create first matrix and pad if not right size 
        mat1 = reshape(input_b, size_w, size_w)';
        disp(mat1)

        interleaveremat = zeros(size_w, size_w);
        for i_writing = 0:size_w-1
            for j_writing = 0:size_w-1
                i_reading = mod((size_w/2  + 1)*(i_writing+j_writing), size_w) + 1;
                epsilon = mod(i_writing+j_writing, 8);
                pep = table(epsilon + 1);
                j_reading = mod((pep*(j_writing+1)-1) ,size_w)+1; %add one for matlab starting at one
                interleaveremat(i_reading, j_reading)= mat1(i_writing+1,j_writing+1);
            end 
        end
       
        newb = reshape(interleaveremat', 1, []);
end

%b = [1 1 1 0 1 1 1 1];
b = [1 0 0 1 0 0 1 0 0 1 1 0 1 1 0 0];
length_input = length(b);
w = ceil(log2(length_input));
[newb, interleavermatrix] = BGIInverse(b, w);
disp(interleavermatrix)
disp(newb)