

clear; close all; clc;

% -----------------------------
% Parametros
% -----------------------------
L = 4;          % semiperiodo
N = 25;         % S25
Npts = 40000;   % puntos para integrar

% Mallado en [0, L) para integrales (evita duplicar borde)
x = linspace(0, L, Npts+1);
x(end) = [];

% -----------------------------
% Definir f(x) en [0,4):
%   (0,2): x^2
%   (2,4): 4
% -----------------------------
f = zeros(size(x));
idx1 = (x >= 0) & (x < 2);
idx2 = (x >= 2) & (x < 4);
f(idx1) = x(idx1).^2;
f(idx2) = 4;

% -----------------------------
% Coeficientes b_n (n=1..25)
% b_n = (2/L) * int_0^L f(x) sin(n*pi*x/L) dx
% -----------------------------
bn = zeros(N,1);
for n = 1:N
  s = sin(n*pi*x/L);
  bn(n) = (2/L) * trapz(x, f .* s);
endfor

% -----------------------------
% Construir S1 y S25 en [-L, L]
% -----------------------------
xplot = linspace(-L, L, 6000);

S1  = bn(1) * sin(1*pi*xplot/L);

S25 = zeros(size(xplot));
for n = 1:N
  S25 += bn(n) * sin(n*pi*xplot/L);
endfor

% -----------------------------
% Funcion original f(x) en [-4,4]
% -----------------------------
ftrue = zeros(size(xplot));
a = xplot;

ftrue((a >= -4) & (a < -2)) = -4;

m1 = (a >= -2) & (a < 0);
ftrue(m1) = -(a(m1).^2);

m2 = (a >= 0) & (a < 2);
ftrue(m2) = (a(m2).^2);

ftrue((a >= 2) & (a <= 4)) = 4;

% -----------------------------
% Grafica
% -----------------------------
figure(1);
plot(xplot, ftrue, "linewidth", 1.8); hold on;
plot(xplot, S1,   "linewidth", 1.2);
plot(xplot, S25,  "linewidth", 1.2);
grid on;

xlabel("x"); ylabel("y");
title("Funcion original vs S_1 y S_{25} (Periodo 8)");
legend("f(x)", "S_1(x)", "S_{25}(x)", "location", "northwest");

% -----------------------------
% Guardar PNG en la misma carpeta del script
% -----------------------------
script_dir = fileparts(mfilename("fullpath"));
out_png = fullfile(script_dir, "fourier_f_S1_S25.png");
print(1, out_png, "-dpng", "-r200");

printf("PNG guardado en: %s\n", out_png);

