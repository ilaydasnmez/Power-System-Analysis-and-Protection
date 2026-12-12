%% Sistem parametreleri (varsayimsal, egitim modeli)
f = 50;  w = 2*pi*f;
VLL1 = 11e3;  VLL2 = 400;  Sn_tr = 160e3;

% 11 kV hat
Rline = 0.2;  Lline = 1e-3;

% Trafo (sargi basina pu)
pu_R = 0.01;  pu_X = 0.05;

% Yuk: 100 kW, cos(phi)=0.9, 400 V'ta sabit empedans (seri RL)
P100 = 100e3;  pf = 0.9;
S100 = P100/pf;
Zb   = VLL2^2/S100;
R100 = Zb*pf;
L100 = Zb*sqrt(1-pf^2)/w;

% Kaynak (varsayimsal): 11 kV'ta kisa devre gucu ve X/R
Ssc  = 250e6;  XR = 10;
Zsrc = VLL1^2/Ssc;
Rsrc = Zsrc/sqrt(1+XR^2);
Lsrc = (Rsrc*XR)/w;

% Aktif yuk degerleri (varsayilan %100)
Rload = R100;  Lload = L100;

% Ariza
Rfault = 1e-3;     % ariza direnci (ohm), 3 faz metalik kisa devreye yakin
tfault = 0.1;      % ariza baslangic zamani (s)

% Röle ayarları (CB2, 0,4 kV tarafı)
Ts      = 1e-5;     % çözücü adımı (s), Model Settings ile aynı olmalı
Ipick2  = 300;      % çalışma eşiği (A, RMS), trafo anma akımının (231 A) yaklaşık 1,3 katı
tdelay2 = 0.10;     % sabit süreli gecikme (s)

Ipick1  = 15;
tdelay1 = 0.4;
