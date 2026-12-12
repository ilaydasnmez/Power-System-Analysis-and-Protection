
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'scripts'), fullfile(root,'models'));
params;

tf_lv = tfault; tf_mv = 100; tf_yuk = 100; P_ek = 50e3; Ipick1 = 15; tdelay1 = 0.4;
tdelay2 = 10;   % arıza analizinde CB2 açmasın

model = 'Power_System_Analysis';
out = sim(model);

% Olcumler
t  = out.Iload.Time(:);
I  = squeeze(out.Iload.Data);   if size(I,1)~=numel(t), I = I.'; end
V  = squeeze(out.Vload.Data);   if size(V,1)~=numel(t), V = V.'; end

pre  = [0.06 0.10];      % ariza oncesi, 2 periyot
dur  = [0.20 0.30];      % ariza sirasi, kararli (5 periyot)
Ipre = mean(rms_w(t,I,pre));   Vpre = mean(rms_w(t,V,pre));
Idur = mean(rms_w(t,I,dur));   Vdur = mean(rms_w(t,V,dur));
idx  = t>=tfault & t<=tfault+0.04;
Ipeak1 = max(abs(I(idx,:)),[],'all');

% Elle hesap (3 faz, yuk barasinda)
Rsw = 1e-3;    % ariza anahtari kapali direnci (blokta kontrol et)
a   = VLL2/VLL1;
Zth = (Rsrc + 1j*w*Lsrc + Rline + 1j*w*Lline)*a^2 ...
    + (2*pu_R + 1j*2*pu_X)*VLL2^2/Sn_tr + (Rfault + Rsw);
Ik  = (VLL2/sqrt(3))/abs(Zth);

T = table(Ipre, Idur, Ik, Ipeak1, Vpre, Vdur, 'VariableNames', ...
  {'I_onceki_A','I_ariza_sim_A','I_ariza_hesap_A','I_ilk_tepe_A','V_onceki_V','V_ariza_V'});
disp(T)
if ~exist(fullfile(root,'results'),'dir'), mkdir(fullfile(root,'results')); end
writetable(T, fullfile(root,'results','ariza_3faz.csv'));


function r = rms_w(t,x,win)
    k = t>=win(1) & t<=win(2);
    r = sqrt(trapz(t(k), x(k,:).^2) / (t(find(k,1,'last')) - t(find(k,1))));
end