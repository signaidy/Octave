% fourier_func1_S25.m
clear; close all; clc;

L = 2*pi;          % intervalo [-L, L] = [-2pi, 2pi]
N = 25;            % S25

% ----- malla -----
x = linspace(-2*pi, 2*pi, 6000);

% ----- funcion original (en [-2pi,2pi)) -----
f = zeros(size(x));
idx1 = (x >= -2*pi) & (x < -pi);  f(idx1) = 1;
idx2 = (x >= -pi)   & (x < 0);    f(idx2) = 0;
idx3 = (x >= 0)     & (x < pi);   f(idx3) = pi - x(idx3);
idx4 = (x >= pi)    & (x < 2*pi); f(idx4) = x(idx4) - pi;

% ----- coeficientes exactos -----
a0 = (1 + pi)/2;

a = zeros(1, N);
b = zeros(1, N);

for n = 1:N
  a(n) = (1/pi) * ( 2*(-1)^n - n*sin(pi*n/2) - 4*cos(pi*n/2) + 2 ) / (n^2);

  b(n) = (1/pi) * ( ((1-pi)*(-1)^n - cos(pi*n/2) + pi)/n ...
                    - (4*sin(pi*n/2))/(n^2) );
endfor

% ----- sumas parciales -----
S = (a0/2) * ones(size(x));
for n = 1:N
  S += a(n)*cos(n*x/2) + b(n)*sin(n*x/2);
endfor

% Opcional: otras sumas para comparar (S5, S10, S25)
Ns = [5, 10, 25];
Sall = zeros(length(Ns), length(x));
for k = 1:length(Ns)
  Nk = Ns(k);
  Sk = (a0/2) * ones(size(x));
  for n = 1:Nk
    Sk += a(n)*cos(n*x/2) + b(n)*sin(n*x/2);
  endfor
  Sall(k,:) = Sk;
endfor

% ----- PLOT 1: f(x) vs S25 -----
figure(1);
plot(x, f, "k", "LineWidth", 2); hold on;
plot(x, S, "r", "LineWidth", 1.5);
grid on;
xlim([-2*pi, 2*pi]);
title("Funcion original f(x) vs S_{25}(x) (Periodo 4\pi)");
legend("f(x)", "S_{25}(x)", "Location", "best");
xlabel("x"); ylabel("y");
print("-dpng", "-r200", "func1_f_vs_S25.png");

% ----- PLOT 2: comparacion S5, S10, S25 -----
figure(2);
plot(x, f, "k", "LineWidth", 2); hold on;
plot(x, Sall(1,:), "LineWidth", 1.2);
plot(x, Sall(2,:), "LineWidth", 1.2);
plot(x, Sall(3,:), "LineWidth", 1.5);
grid on;
xlim([-2*pi, 2*pi]);
title("Aproximaciones de Fourier: S5, S10, S25");
legend("f(x)", "S5", "S10", "S25", "Location", "best");
xlabel("x"); ylabel("y");
print("-dpng", "-r200", "func1_S5_S10_S25.png");

disp("Listo: se generaron func1_f_vs_S25.png y func1_S5_S10_S25.png");

