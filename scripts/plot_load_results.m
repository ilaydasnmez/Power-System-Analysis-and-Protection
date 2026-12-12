
root = fileparts(fileparts(mfilename('fullpath')));
T = readtable(fullfile(root,'results','yuk_analizi.csv'));
if ~exist(fullfile(root,'figures'),'dir'), mkdir(fullfile(root,'figures')); end

% Grafik 1: yuke gore gerilim profili
f1 = figure('Color','w');
yyaxis left
plot(T.Yuk_yuzde, T.V_sim_V, '-o', 'LineWidth',1.5); hold on
plot(T.Yuk_yuzde, T.V_hesap_V, 'x--', 'LineWidth',1.2);
ylabel('0.4 kV line voltage (V)');
yyaxis right
plot(T.Yuk_yuzde, T.V_sim_V/400, 'LineStyle','none');
ylabel('Voltage (pu)');
xlabel('Load level (%)'); grid on
legend('Simulation','Calculation','Location','northeast');
title('Figure 1 - Bus voltage vs. load');
exportgraphics(f1, fullfile(root,'figures','grafik1_gerilim_profili.png'), 'Resolution',200);

% Grafik 4: yuke gore kayiplar
f4 = figure('Color','w');
b = bar(T.Yuk_yuzde, T.Kayip_trafo_hat_W);
text(b.XEndPoints, b.YEndPoints, string(round(b.YData)), ...
     'HorizontalAlignment','center','VerticalAlignment','bottom');
xlabel('Load level (%)'); ylabel('Transformer + line copper loss (W)'); grid on
title('Figure 4 - Losses vs. load level');
exportgraphics(f4, fullfile(root,'figures','grafik4_kayiplar.png'), 'Resolution',200);