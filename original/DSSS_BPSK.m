clc; clear all; close all;

% Generating the bit pattern with each bit 20 samples long
bit = round(rand(1,30));
bit_pattern = [];
for i = 1:30
    if bit(1,i) == 0
        s = -ones(1,20);
    else
        s = ones(1,20);
    end
    bit_pattern = [bit_pattern s];
end
subplot(6,1,1)
plot(bit_pattern)
axis([-1 600 -1.5 1.5]);
title('Original Bit Sequence');