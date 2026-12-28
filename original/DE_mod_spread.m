% Demodulation of received signal
rec_signal = bpsk .* carrier;
dem = [];
for i = 1:600
    if rec_signal(i) >= 0
        f = 1;
    else
        f = -1;
    end
    dem = [dem f];
end
subplot(6,1,5)
plot(dem)
axis([-1 600 -1.5 1.5]);
title('Demodulated Signal');

% Despreading
despread = dem .* pn_seq;
subplot(6,1,6)
plot(despread)
axis([-1 600 -1.5 1.5]);
title('Despreaded Data');