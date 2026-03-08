% fourier_func2_S25.m
clear; close all; clc;

L = 2;       % intervalo [-2,2]
N = 25;      % S25

x = linspace(-2, 2, 8000);

% ---- f(x) por tramos en [-2,2) ----
f = zeros(size(x));
f(x >= -2 & x < -1) = 0;
f(x >= -1 & x <  0) = -2;
f(x >=  0 & x <  1) = 1;
f(x >=  1 & x <  2) = 0;

% ---- coeficientes ----
a0 = -1/2; % calculado exacto
a = zeros(1, N);
b = zeros(1, N);

for n = 1:N
  a(n) = -(1/(n*pi)) * sin(n*pi/2);
  b(n) = (3/(n*pi)) * (1 - cos(n*pi/2));
endfor

% ---- S25 ----
S = (a0/2) * ones(size(x));
for n = 1:N
  S += a(n)*cos(n*pi*x/2) + b(n)*sin(n*pi*x/2);
endfor

% ---- comparaciones S5, S10, S25 ----
Ns = [5, 10, 25];
Sall = zeros(length(Ns), length(x));
for k = 1:length(Ns)
  Nk = Ns(k);
  Sk = (a0/2) * ones(size(x));
  for n = 1:Nk
    Sk += a(n)*cos(n*pi*x/2) + b(n)*sin(n*pi*x/2);
  endfor
  Sall(k,:) = Sk;
endfor

% ---- Plot 1: f vs S25 ----
figure(1);
plot(x, f, "k", "LineWidth", 2); hold on;
plot(x, S, "r", "LineWidth", 1.5);
grid on; xlim([-2, 2]);
title("Funcion original f(x) vs S_{25}(x) (Periodo 4)");
legend("f(x)", "S_{25}(x)", "Location", "best");
xlabel("x"); ylabel("y");
print("-dpng", "-r200", "func2_f_vs_S25.png");

% ---- Plot 2: f vs S5,S10,S25 ----
figure(2);
plot(x, f, "k", "LineWidth", 2); hold on;
plot(x, Sall(1,:), "LineWidth", 1.2);
plot(x, Sall(2,:), "LineWidth", 1.2);
plot(x, Sall(3,:), "LineWidth", 1.5);
grid on; xlim([-2, 2]);
title("Aproximaciones de Fourier: S5, S10, S25");
legend("f(x)", "S5", "S10", "S25", "Location", "best");
xlabel("x"); ylabel("y");
print("-dpng", "-r200", "func2_S5_S10_S25.png");

disp("Listo: se generaron func2_f_vs_S25.png y func2_S5_S10_S25.png");

