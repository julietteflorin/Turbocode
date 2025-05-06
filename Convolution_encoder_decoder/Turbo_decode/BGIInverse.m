function orig_b = BGIInverse(newb, size_w, idx_map)
    % newb     : 1×(size_w^2) interleaved bits
    % idx_map  : size_w×size_w×2 array from BGI
    % size_w   : width of the square matrix

    % 1) reshape interleaved bits into the written matrix
    interleaveremat = reshape(newb, size_w, size_w)';

    % 2) allocate space for the original matrix
    orig_mat = zeros(size_w, size_w);

    % 3) for each writing position, put its value back to
    %    the recorded reading position
    for i_reading = 1:size_w
        for j_reading = 1:size_w
            % read back the stored source indices
            i_writing = idx_map(i_reading, j_reading, 1)
            j_writing = idx_map(i_reading, j_reading, 2)
            % reverse the move
            orig_mat(i_writing, j_writing) = interleaveremat(i_reading, j_reading)
        end
    end

    % 4) (optional) flatten back to 1×(size_w^2) in the original order
    orig_b = reshape(orig_mat', 1, []);
end
