function run_all
% Tüm testleri sırayla çalıştırır.
% Fonksiyon olduğu için betikler buradaki değişkenleri (t0, k vb.) ezemez.
sdir = fileparts(mfilename('fullpath'));
root = fileparts(sdir);
eski = cd(root);
geri = onCleanup(@() cd(eski));
addpath(sdir);
mdir = fullfile(root,'models');
if isfolder(mdir), addpath(mdir); end
assert(exist('Power_System_Analysis','file') == 4, ...
    'Power_System_Analysis.slx bulunamadı: models klasörüne taşı.');

if ~isfolder('results'), mkdir('results'); end
if ~isfolder('figures'), mkdir('figures'); end

betikler = {'hesap_temel', 'run_load_levels', 'plot_load_results', ...
    'run_fault_3ph', 'run_koruma_cb2', 'run_koruma_testleri', ...
    'grafik2_ariza_akim_gerilim', 'run_asiri_yuk_testi'};
n = numel(betikler);
durum = strings(n,1);  mesaj = strings(n,1);  sure_s = zeros(n,1);

for k = 1:n
    fprintf('\n=== [%d/%d] %s ===\n', k, n, betikler{k});
    t0 = tic;
    try
        evalin('base', 'params');   % her betik aynı parametrelerle başlar
        evalin('base', betikler{k});   % klasör değiştirmeden çalıştırır
        durum(k) = "OK";
    catch err
        durum(k) = "HATA";
        mesaj(k) = string(err.message);
        fprintf(2, '%s\n', err.message);
    end
    sure_s(k) = toc(t0);
end

disp(table(string(betikler'), durum, sure_s, mesaj, ...
    'VariableNames', {'betik','durum','sure_s','mesaj'}))
end