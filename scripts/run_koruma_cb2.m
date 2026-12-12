
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'scripts'), fullfile(root,'models'));
params;

tf_lv = tfault;  tf_mv = 100;              % LV yük barası arızası, MV arızası kapalı
P_ek = 50e3; tf_yuk = 100;                 % ek yük kolu kapalı
Ipick1 = 15; tdelay1 = 0.4;                % Röle 1 (CB1) ayarları

model = 'Power_System_Analysis';
out = sim(model);

t  = out.Iload.Time(:);
I  = squeeze(out.Iload.Data);  if size(I,1)~=numel(t), I = I.'; end
tr = out.Irms.Time(:);   Ir = squeeze(out.Irms.Data);  Ir = Ir(:);
tk = out.Trip.Time(:);   Tk = squeeze(out.Trip.Data);  Tk = Tk(:);


t_calisma = tr(find(Ir > Ipick2, 1, 'first'));     % eşik aşıldı
t_komut   = tk(find(Tk >= 0.5, 1, 'first'));       % açma komutu
t_acma    = t(find(max(abs(I),[],2) > 1, 1, 'last'));  % akım kesildi

assert(~isempty(t_calisma) && ~isempty(t_komut), ...
    'Akım eşiği aşılmadı veya röle açma komutu vermedi: arıza uygulandı mı (tf_lv)?');
T = table(tfault, t_calisma, t_komut, t_acma, t_acma - tfault, ...
    'VariableNames', {'t_ariza_s','t_esik_asildi_s','t_komut_s','t_kesici_acti_s','toplam_sure_s'});
disp(T)

if ~exist(fullfile(root,'results'),'dir'), mkdir(fullfile(root,'results')); end
writetable(T, fullfile(root,'results','koruma_cb2.csv'));

% Grafik 3
if ~exist(fullfile(root,'figures'),'dir'), mkdir(fullfile(root,'figures')); end
f3 = figure('Color','w','Position',[100 100 800 650]);
subplot(2,1,1);
plot(t, I, 'LineWidth', 0.8); hold on
plot(tr, Ir, 'k', 'LineWidth', 1.8);
yline(Ipick2, 'r--', 'Pickup');
xline(tfault, 'k--', 'Fault');
xline(t_acma, 'm--', 'CB2 opened');
ylabel('Line current (A)'); grid on
title('Figure 3 - Protection response (CB2)');
legend('Phase a','Phase b','Phase c','RMS (highest phase)','Location','northeast');
subplot(2,1,2);
stairs(tk, Tk, 'LineWidth', 1.5); grid on
ylim([-0.1 1.1]); yticks([0 1]); yticklabels({'No command','Trip'});
xlabel('Time (s)'); ylabel('Relay output');
xline(tfault, 'k--'); xline(t_acma, 'm--');
exportgraphics(f3, fullfile(root,'figures','grafik3_koruma_tepkisi.png'), 'Resolution', 200);