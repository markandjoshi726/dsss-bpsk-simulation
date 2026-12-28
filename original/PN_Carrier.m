% Generating the PN sequence bit pattern for spreading
d = round(rand(1,120));
pn_seq = [];
carrier = [];

% Creating 5 samples for one cosine carrier cycle
t = [0:2*pi/4:2*pi];
for j = 1:120
    if d(1,j) == 0
        s = -ones(1,5);
    else
        s = ones(1,5);
    end
    c = cos(t);
    carrier = [carrier c];
    pn_seq = [pn_seq s];
end
subplot(6,1,2)
plot(pn_seq)
axis([-1 600 -1.5 1.5]);
title('PN sequence');