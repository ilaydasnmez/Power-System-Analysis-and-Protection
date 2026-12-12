%% Test 4: Aşırı yük (arıza yok). Ek yük t = tf_yuk anında devreye girer
mdl = 'Power_System_Analysis';
load_system(mdl);
Tstop = 0.6;  tYuk = 0.1;

% ad, P_ek (W)
S = { 'O1: load x1.5', 50e3;
      'O2: load x1.9', 90e3;
      'O3: load x2.5', 150e3 };
n = size(S,1);
Ipick1 = 15; tdelay1 = 0.4; Ipick2 = 300; tdelay2 = 0.1;

in(1:n) = Simulink.SimulationInput(mdl);
for k = 1:n
    in(k) = in(k).setVariable('Ipick1',  Ipick1);
    in(k) = in(k).setVariable('tdelay1', tdelay1);
    in(k) = in(k).setVariable('Ipick2',  Ipick2);
    in(k) = in(k).setVariable('tdelay2', tdelay2);
    in(k) = in(k).setVariable('tf_lv',   100);     % arızalar kapalı
    in(k) = in(k).setVariable('tf_mv',   100);
    in(k) = in(k).setVariable('P_ek',    S{k,2});
    in(k) = in(k).setVariable('tf_yuk',  tYuk);
    in(k) = in(k).setModelParameter('StopTime', num2str(Tstop));
end
out = sim(in);

%% Sonuçlar
ad = strings(n,1); P_kW = nan(n,1);
I_once = nan(n,1); I_yuk = nan(n,1); oran = nan(n,1);
t_esik = nan(n,1); t_cmd2 = nan(n,1); t_op2 = nan(n,1);
t_toplam = nan(n,1); CB1_acti = false(n,1);
V_once = nan(n,1); V_sonra = nan(n,1);

for k = 1:n
    o = out(k);
    ad(k) = string(S{k,1});  P_kW(k) = S{k,2}/1e3;

    [tm2,rms2] = getsig(o,'Irms');    [tr2,y2] = getsig(o,'Trip');
    [ti2,i2]   = getsig(o,'Iload');   [tr1,y1] = getsig(o,'Trip1');
    [tv,v]     = getsig(o,'Vload');

    I_once(k) = mean(rms2(tm2>=0.05 & tm2<=tYuk-0.005));      % yük öncesi
    I_yuk(k)  = mean(rms2(tm2>=tYuk+0.05 & tm2<=tYuk+0.09));  % yük sonrası
    oran(k)   = I_yuk(k)/Ipick2;

    t_esik(k) = ilkZaman(tm2, rms2>Ipick2, tYuk);
    t_cmd2(k) = ilkZaman(tr2, y2>0.5, tYuk);
    t_op2(k)  = acmaZamani(ti2, i2, t_cmd2(k), 1);
    t_toplam(k) = t_op2(k) - t_esik(k);
    CB1_acti(k) = any(y1>0.5);

    % hat gerilimi (RMS) = 1 periyotluk pencerede tepe / sqrt(2)
    V_once(k)  = max(max(abs(v(tv>=0.06 & tv<=0.08,:))))/sqrt(2);
    V_sonra(k) = max(max(abs(v(tv>=0.14 & tv<=0.16,:))))/sqrt(2);
end

T = table(ad, P_kW, I_once, I_yuk, oran, t_esik, t_cmd2, t_op2, t_toplam, ...
          CB1_acti, V_once, V_sonra, ...
  'VariableNames', {'senaryo','P_ek_kW','I_once_A','I_yuk_A','I_yuk_Ipick', ...
  't_esik_s','t_komut2_s','t_kesici2_s','esik_kesici_s','CB1_acti', ...
  'V_once_V','V_sonra_V'});
disp(T)
if ~exist('results','dir'), mkdir results; end
writetable(T,'results/asiri_yuk_testleri.csv');
save('results/asiri_yuk_testleri.mat','T','out');

%% Grafik 5: Röle 2 RMS akımı, üç senaryo
figure('Position',[100 100 900 800]);
tiledlayout(n,1,'TileSpacing','compact');
for k = 1:n
    nexttile; hold on; grid on;
    [tm2,r2] = getsig(out(k),'Irms');
    plot(tm2, r2, 'LineWidth',1.5);
    ylim([0 400]);
    yline(Ipick2,'r--','Pickup');
    xline(tYuk,'k--','Extra load');
    if ~isnan(t_cmd2(k))
        xline(t_cmd2(k),'m:','CB2 trip', ...
          'LabelVerticalAlignment','bottom','LabelHorizontalAlignment','left');
    end
    xlim([0 Tstop]); ylabel('I_{rms} (A)');
    title(S{k,1}, 'Interpreter','none');
end
xlabel('Time (s)');
if ~exist('figures','dir'), mkdir figures; end
exportgraphics(gcf,'figures/grafik5_asiri_yuk.png','Resolution',200);

%% Yardımcı fonksiyonlar (dosyanın sonuna)
function [t,y] = getsig(o,name)
    s = o.get(name);
    if isa(s,'timeseries')
        t = s.Time(:);  y = squeeze(s.Data);
    elseif isstruct(s)
        t = s.time(:);  y = squeeze(s.signals.values);
    else
        error('%s için beklenmeyen veri biçimi', name);
    end
    if isvector(y), y = y(:); else
        if size(y,1) ~= numel(t), y = y.'; end
    end
end

function tx = ilkZaman(t, mask, t0)
    idx = find(mask & t>=t0, 1, 'first');
    if isempty(idx), tx = NaN; else, tx = t(idx); end
end

function tx = acmaZamani(t, i, t_komut, esik)
    if isnan(t_komut), tx = NaN; return; end
    kes = max(abs(i),[],2) < esik & t > t_komut;
    idx = find(kes,1,'first');
    if isempty(idx), tx = NaN; else, tx = t(idx); end
end