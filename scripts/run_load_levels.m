
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'scripts'), fullfile(root,'models'));
params;

model  = 'Power_System_Analysis';
levels = [0.5 0.75 1.0];
t0 = 0.1;  t1 = 0.2;                 % 5 tam periyot, ilk gecici hal haric

Zs  = (Rsrc + 1j*w*Lsrc + Rline + 1j*w*Lline)*(VLL2/VLL1)^2 + (2*pu_R + 1j*2*pu_X)*VLL2^2/Sn_tr;
Vph = VLL2/sqrt(3);


res = zeros(numel(levels),6);
for k = 1:numel(levels)
    in = Simulink.SimulationInput(model);
    in = in.setVariable('Rload', R100/levels(k));
    in = in.setVariable('Lload', L100/levels(k));
    in = in.setVariable('Ipick1',  15);
    in = in.setVariable('tdelay1', 0.4);
    in = in.setVariable('Ipick2',  300);
    in = in.setVariable('tdelay2', 0.1);
    in = in.setVariable('tf_lv',   100);    % LV arıza kolu kapalı
    in = in.setVariable('tf_mv',   100);    % MV arıza kolu kapalı
    in = in.setVariable('tf_yuk',  100);    % ek yük kolu kapalı
    in = in.setVariable('P_ek',    50e3);   % ek yük değeri (sıfır olamaz)
    out = sim(in);    

    Isim = mean(rms_ts(out.Iload, t0, t1));
    Vsim = mean(rms_ts(out.Vload, t0, t1));

    Zl = R100/levels(k) + 1j*w*L100/levels(k);
    Ic = abs(Vph/(Zs+Zl));
    Vc = sqrt(3)*Ic*abs(Zl);
    res(k,:) = [levels(k)*100, Isim, Ic, Vsim, Vc, 3*Ic^2*real(Zs)];
end

T = array2table(res, 'VariableNames', ...
   {'Yuk_yuzde','I_sim_A','I_hesap_A','V_sim_V','V_hesap_V','Kayip_trafo_hat_W'});
disp(T)

if ~exist(fullfile(root,'results'),'dir'), mkdir(fullfile(root,'results')); end
writetable(T, fullfile(root,'results','yuk_analizi.csv'));

function r = rms_ts(ts, t0, t1)
    t = ts.Time(:);
    d = squeeze(ts.Data);
    if size(d,1) ~= numel(t), d = d.'; end
    idx = t >= t0 & t <= t1;
    r = sqrt(trapz(t(idx), d(idx,:).^2) / (t(find(idx,1,'last')) - t(find(idx,1))));
end