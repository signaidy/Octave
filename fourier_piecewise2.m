% fourier_func3_S25.m
clear; close all; clc;

N = 25;
x = linspace(-pi, pi, 9000);

% ---- f(x) por tramos en [-pi, pi) ----
f = zeros(size(x));
f(x >= -pi & x < -2) = -4;

idx = (x >= -2 & x < 0);
f(idx) = -(x(idx).^2);

idx = (x >= 0 & x < 2);
f(idx) = (x(idx).^2);

f(x >= 2 & x < pi) = 4;

% ---- coeficientes (a0=0, an=0; solo bn) ----
b = zeros(1, N);
for n = 1:N
  b(n) = (2/pi) * ( ...
    -4*((-1)^n)/n ...
    + 4*sin(2*n)/n^2 ...
    + 2*(cos(2*n) - 1)/n^3 ...
  );
endfor

% ---- S25 ----
S = zeros(size(x));
for n = 1:N
  S += b(n) * sin(n*x);
endfor

% ---- S5, S10, S25 ----
Ns = [5, 10, 25];
Sall = zeros(length(Ns), length(x));

for k = 1:length(Ns)
  Nk = Ns(k);
  Sk = zeros(size(x));
  for n = 1:Nk
    Sk += b(n) * sin(n*x);
  endfor
  Sall(k,:) = Sk;
endfor

% ---- Plot 1: f vs S25 ----
figure(1);
plot(x, f, "k", "LineWidth", 2); hold on;
plot(x, S, "r", "LineWidth", 1.5);
grid on; xlim([-pi, pi]);
title("Funcion 3: f(x) vs S_{25}(x) (Periodo 2\\pi)");
legend("f(x)", "S_{25}(x)", "Location", "best");
xlabel("x"); ylabel("y");
print("-dpng", "-r200", "func3_f_vs_S25.png");

% ---- Plot 2: f vs S5,S10,S25 ----
figure(2);
plot(x, f, "k", "LineWidth", 2); hold on;
plot(x, Sall(1,:), "LineWidth", 1.2);
plot(x, Sall(2,:), "LineWidth", 1.2);
plot(x, Sall(3,:), "LineWidth", 1.5);
grid on; xlim([-pi, pi]);
title("Funcion 3: Aproximaciones S5, S10, S25");
legend("f(x)", "S5", "S10", "S25", "Location", "best");
xlabel("x"); ylabel("y");
print("-dpng", "-r200", "func3_S5_S10_S25.png");

disp("Listo: se generaron func3_f_vs_S25.png y func3_S5_S10_S25.png");

