% Spreading of sequence
spread_signal = bit_pattern .* pn_seq;
subplot(6,1,3)
plot(spread_signal)
axis([-1 600 -1.5 1.5]);
title('Spreaded signal');

% BPSK modulation of the spreaded signal
bpsk = spread_signal .* carrier;
subplot(6,1,4);
plot(bpsk)
axis([-1 600 -1.5 1.5]);
title('BPSK Modulated Signal');