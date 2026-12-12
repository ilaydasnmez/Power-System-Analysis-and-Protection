%% Grafik 2: Arıza anında akım ve gerilim (S1: yük barasında 3 faz arıza)
load('results/koruma_testleri.mat','T','out');
o = out(1);
[ti,i] = getsig(o,'Iload');
[tv,v] = getsig(o,'Vload');
tf = T.t_ariza_s(1);  tk = T.t_kesici2_s(1);

figure('Position',[100 100 900 700]);
tiledlayout(2,1,'TileSpacing','compact');

nexttile; hold on; grid on;
plot(ti, i, 'LineWidth',1);
xline(tf,'k--','Fault','LabelVerticalAlignment','bottom');
xline(tk,'m--','CB2 opened','LabelVerticalAlignment','top','LabelHorizontalAlignment','left');
xlim([0 0.4]); ylabel('Line current (A)');
legend('Phase a','Phase b','Phase c','Location','northeast');
title('Figure 2 - Fault current and voltage (S1, 0.4 kV load bus)');

nexttile; hold on; grid on;
plot(tv, v, 'LineWidth',1);
xline(tf,'k--'); xline(tk,'m--');
xlim([0 0.4]); ylabel('Line voltage (V)'); xlabel('Time (s)');
legend('V_{ab}','V_{bc}','V_{ca}','Location','northeast');

if ~exist('figures','dir'), mkdir figures; end
exportgraphics(gcf,'figures/grafik2_ariza_akim_gerilim.png','Resolution',200);

function [t,y] = getsig(o,name)
    s = o.get(name);
    if isa(s,'timeseries'), t = s.Time(:); y = squeeze(s.Data);
    elseif isstruct(s),     t = s.time(:); y = squeeze(s.signals.values);
    else, error('%s için beklenmeyen veri biçimi', name); end
    if ~isvector(y) && size(y,1) ~= numel(t), y = y.'; end
end