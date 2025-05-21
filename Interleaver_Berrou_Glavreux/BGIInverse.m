function orig_b = BGIInverse(newb, size_w, idx_map)
    interleaveremat = reshape(newb, size_w, size_w)';

    orig_mat = zeros(size_w, size_w);

    for i_reading = 1:size_w
        for j_reading = 1:size_w
            % read back the stored source indices
            i_writing = idx_map(i_reading, j_reading, 1)
            j_writing = idx_map(i_reading, j_reading, 2)
            % reverse the move
            orig_mat(i_writing, j_writing) = interleaveremat(i_reading, j_reading)
        end
    end
    orig_b = reshape(orig_mat', 1, []);
end
