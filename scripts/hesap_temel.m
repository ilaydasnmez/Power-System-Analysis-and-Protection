%% Temel elle hesap (Y-Y trafo, sabit empedans yük, ideal kaynak)
f = 50;  w = 2*pi*f;
VLL1 = 11e3;  VLL2 = 400;  Sn = 160e3;
Rline = 0.2;  Lline = 1e-3;          % 11 kV tarafi
pu_R = 0.01 + 0.01;  pu_X = 0.05 + 0.05;
Rload = 1.296;  Lload = 1.996e-3;    % 0.4 kV tarafi, faz basina

a      = VLL2/VLL1;
Zline  = (Rline + 1j*w*Lline)*a^2;   % 0.4 kV tarafina indirgenmis
Zbase  = VLL2^2/Sn;
Ztr    = (pu_R + 1j*pu_X)*Zbase;
Zload  = Rload + 1j*w*Lload;
Ztot   = Zline + Ztr + Zload;

Vph    = VLL2/sqrt(3);
I      = abs(Vph/Ztot);
VloadLL = sqrt(3)*I*abs(Zload);
Pload  = 3*I^2*Rload;
Qload  = 3*I^2*w*Lload;
PlossTr   = 3*I^2*real(Ztr);
PlossLine = 3*I^2*real(Zline);
Ihv    = I*a;

fprintf('Yuk akimi RMS      : %.1f A (tepe %.1f A)\n', I, I*sqrt(2));
fprintf('11 kV akimi RMS    : %.2f A\n', Ihv);
fprintf('Yuk gerilimi (LL)  : %.1f V\n', VloadLL);
fprintf('Yuk P / Q          : %.1f kW / %.1f kvar\n', Pload/1e3, Qload/1e3);
fprintf('Trafo kaybi        : %.2f kW\n', PlossTr/1e3);
fprintf('Hat kaybi          : %.1f W\n', PlossLine);