clc; clear all; close all;

%% Parameters
num_bits     = 10000;          % more bits = smoother curve
samp_per_bit = 20;
N = num_bits * samp_per_bit;

%% Transmitter
bit = round(rand(1,num_bits));
bit_pattern = repelem(2*bit - 1, samp_per_bit);
pn_seq = 2*round(rand(1,N)) - 1;
t = 0:2*pi/4:2*pi;
carrier = repmat(cos(t(1:5)), 1, N/5);

spread_signal = bit_pattern .* pn_seq;
bpsk = spread_signal .* carrier;

%% BER vs SNR sweep (simulated DSSS)
EbN0_dB = -30:2:0;
ber = zeros(size(EbN0_dB));

for k = 1:length(EbN0_dB)
    rx = awgn(bpsk, EbN0_dB(k), 'measured');
    rec_signal = rx .* carrier;
    despread   = rec_signal .* pn_seq;

    rx_bits = zeros(1,num_bits);
    for i = 1:num_bits
        idx = (i-1)*samp_per_bit + (1:samp_per_bit);
        rx_bits(i) = sum(despread(idx)) >= 0;
    end
    ber(k) = sum(rx_bits ~= bit) / num_bits;
end

%% Theoretical un-spread BPSK BER (for comparison)
EbN0_theory = -10:1:10;                        % typical BPSK range
ber_theory  = 0.5*erfc(sqrt(10.^(EbN0_theory/10)));

%% Plot both
figure;
semilogy(EbN0_dB, max(ber,1e-5), '-o', 'LineWidth', 1.5); hold on;
semilogy(EbN0_theory, ber_theory, '--s', 'LineWidth', 1.5);
grid on;
xlabel('E_b/N_0 (dB)');
ylabel('Bit Error Rate (BER)');
title('DSSS-BPSK vs Theoretical BPSK under AWGN');
legend('Simulated DSSS-BPSK', 'Theoretical BPSK (un-spread)', 'Location','southwest');
ylim([1e-5 1]);