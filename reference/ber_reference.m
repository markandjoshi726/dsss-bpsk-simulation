% Unit-energy real DSSS-BPSK, four chips per bit and five samples per chip.
rng(42, 'twister');
numBits = 200000;
carrier = cos(2*pi*(0:19)' / 5);
carrier = carrier / norm(carrier);
levels = -4:2:8;
errors = zeros(size(levels));
for batch = 1:20
    n = numBits / 20;
    bits = rand(1,n) > 0.5;
    chips = 2*(rand(4,n) > 0.5)-1;
    template = repelem(chips,5,1) .* carrier;
    tx = template .* (2*bits-1);
    assert(all(abs(sum(tx.^2,1)-1) < 1e-10));
    assert(isequal(sum(tx.*template,1)>0,bits));
    for k = 1:numel(levels)
        sigma = sqrt(0.5 / 10^(levels(k)/10));
        rx = tx + sigma*randn(size(tx));
        decoded = sum(rx.*template,1) > 0;
        errors(k) = errors(k) + nnz(decoded ~= bits);
    end
end
ber = errors / numBits;
theory = 0.5*erfc(sqrt(10.^(levels/10)));
disp(table(levels',errors',ber',theory','VariableNames', ...
    {'EbN0_dB','Errors','SimulatedBER','Theory'}));
figure;
semilogy(levels,theory,'-',levels,ber,'o');
xlabel('E_b/N_0 (dB)'); ylabel('Bit error rate'); grid on;
legend('Coherent BPSK theory','DSSS simulation','Location','southwest');
