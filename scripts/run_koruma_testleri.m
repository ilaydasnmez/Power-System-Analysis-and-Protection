%% Koruma senaryoları: S1 normal, S2 yedek, S3 MV arızası
mdl = 'Power_System_Analysis';
load_system(mdl);
Tstop = 0.8;

% ad, Ipick1, tdelay1, Ipick2, tdelay2, tf_lv, tf_mv
S = { 'S1: primary protection', 15, 0.4, 300, 0.1, 0.1, 100;
      'S2: CB2 disabled',  15, 0.4, 300, 10,  0.1, 100;
      'S3: MV fault',    15, 0.4, 300, 0.1, 100, 0.1 };
n = size(S,1);

in(1:n) = Simulink.SimulationInput(mdl);
for k = 1:n
    in(k) = in(k).setVariable('Ipick1',  S{k,2});
    in(k) = in(k).setVariable('tdelay1', S{k,3});
    in(k) = in(k).setVariable('Ipick2',  S{k,4});
    in(k) = in(k).setVariable('tdelay2', S{k,5});
    in(k) = in(k).setVariable('tf_lv',   S{k,6});
    in(k) = in(k).setVariable('tf_mv',   S{k,7});
    in(k) = in(k).setVariable('P_ek',    50e3);   % ek yük devre dışı (kol kapalı)
    in(k) = in(k).setVariable('tf_yuk',  100);
    in(k) = in(k).setModelParameter('StopTime', num2str(Tstop));
end
out = sim(in);

%% Sonuçları çıkar
ad = strings(n,1); t_ariza = nan(n,1);
t_cmd1 = nan(n,1); t_cmd2 = nan(n,1);
t_op1 = nan(n,1);  t_op2 = nan(n,1);
t_toplam = nan(n,1); 
I_ariza1 = nan(n,1); I_ariza2 = nan(n,1); I_ss1 = nan(n,1);

for k = 1:n
    o = out(k);
    ad(k) = string(S{k,1});
    tf = min(S{k,6}, S{k,7});  t_ariza(k) = tf;

    [tr1,y1]   = getsig(o,'Trip1');   [tr2,y2]   = getsig(o,'Trip');
    [ti1,i1]   = getsig(o,'Iload1');  [ti2,i2]   = getsig(o,'Iload');
    [tm1,rms1] = getsig(o,'Irms1');   [tm2,rms2] = getsig(o,'Irms');

    t_cmd1(k) = ilkZaman(tr1, y1>0.5, tf);
    t_cmd2(k) = ilkZaman(tr2, y2>0.5, tf);
    t_op1(k)  = acmaZamani(ti1, i1, t_cmd1(k), 1);   % 1 A altı = akım kesildi
    t_op2(k)  = acmaZamani(ti2, i2, t_cmd2(k), 1);

    t_toplam(k) = min([t_op1(k) t_op2(k)]) - tf;

    % arıza akımı RMS (hangi röle arızayı görüyorsa onun ölçümü)
    w1 = tm1>=tf & tm1<=tf+0.09;   w2 = tm2>=tf & tm2<=tf+0.09;
    ws = tm1>=tf+0.05 & tm1<=tf+0.09;       % DC ofset sönmüş, kesici henüz açmamış
    I_ariza1(k) = max(rms1(w1));            % ofsetli en yüksek RMS
    I_ariza2(k) = max(rms2(w2));
    I_ss1(k)    = mean(rms1(ws));           % MV tarafı kalıcı hal RMS
end

T = table(ad, t_ariza, t_cmd1, t_cmd2, t_op1, t_op2, t_toplam, I_ariza1, I_ariza2, I_ss1, ...
  'VariableNames', {'senaryo','t_ariza_s','t_komut1_s','t_komut2_s', ...
  't_kesici1_s','t_kesici2_s','toplam_sure_s','I_ariza1_A','I_ariza2_A','I_ss1_A'});
disp(T)
% S3 için elle hesap (Zth: 250 MVA, X/R=10, hat R=0.2 ohm L=1 mH, Rf=0.1 ohm)
Zs  = 11e3^2/250e6;  Rs = Zs/sqrt(1+10^2);  Xs = 10*Rs;
Xl  = 2*pi*50*1e-3;
Zth = abs((Rs + 0.2 + 0.1) + 1i*(Xs + Xl));
I_hesap = (11e3/sqrt(3)) / Zth;
sapma_yuzde = 100*(T.I_ss1_A(3) - I_hesap)/I_hesap;
fprintf('S3: hesap = %.0f A, simülasyon = %.0f A, sapma = %%%.1f\n', ...
        I_hesap, T.I_ss1_A(3), sapma_yuzde);
if ~exist('results','dir'), mkdir results; end
writetable(T, 'results/koruma_testleri.csv');
save('results/koruma_testleri.mat','T','out');

%% Grafik 3b: RMS akım / pickup (iki röleyi tek eksende kıyaslamak için)
figure('Position',[100 100 900 800]);
tiledlayout(n,1,'TileSpacing','compact');
for k = 1:n
    nexttile; hold on; grid on;
    [tm1,r1] = getsig(out(k),'Irms1'); [tm2,r2] = getsig(out(k),'Irms');
    plot(tm1, r1/S{k,2}, 'LineWidth',1.5);
    plot(tm2, r2/S{k,4}, 'LineWidth',1.5);
    yline(1,'r--','Pickup');
    if ~isnan(t_cmd1(k)), xline(t_cmd1(k),'b:','CB1 trip','LabelVerticalAlignment','bottom','LabelHorizontalAlignment','left'); end
    if ~isnan(t_cmd2(k)), xline(t_cmd2(k),'m:','CB2 trip','LabelVerticalAlignment','bottom','LabelHorizontalAlignment','left'); end
    set(gca,'YScale','log'); ylim([1e-2 1e3]);
    title(S{k,1}, 'Interpreter','none'); ylabel('I_{rms} / I_{pickup}'); xlim([0 0.6]);
    legend('Relay 1 (MV)','Relay 2 (LV)','Location','best');
end
xlabel('Time (s)');
if ~exist('figures','dir'), mkdir figures; end
exportgraphics(gcf,'figures/grafik3b_secicilik.png','Resolution',200);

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
        if size(y,1) ~= numel(t), y = y.'; end   % N x 3 olsun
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