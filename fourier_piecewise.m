% Fourier series for:
% f(x) = -1 for -pi < x < 0
%      =  2 for  0 <= x < pi
% Period = 2*pi

clear; close all; clc;

% --- function definition on [-pi, pi) ---
f = @(x) (-1).*(x < 0) + 2.*(x >= 0);   % works vectorized

% --- settings ---
N = 25;                 % number of harmonics
x = linspace(-pi, pi, 2000);

% --- coefficients ---
a0 = (1/(2*pi)) * ( integral(@(t) f(t), -pi, 0) + integral(@(t) f(t), 0, pi) );

an = zeros(1, N);
bn = zeros(1, N);

for n = 1:N
  an(n) = (1/pi) * ( integral(@(t) (-1)*cos(n*t), -pi, 0) + integral(@(t) 2*cos(n*t), 0, pi) );
  bn(n) = (1/pi) * ( integral(@(t) (-1)*sin(n*t), -pi, 0) + integral(@(t) 2*sin(n*t), 0, pi) );
end

% --- Fourier partial sum ---
S = a0 * ones(size(x));
for n = 1:N
  S += an(n)*cos(n*x) + bn(n)*sin(n*x);
end

% --- print a few coefficients ---
printf("a0 = %.10f\n", a0);
for n = 1:min(N,10)
  printf("n=%2d: an=%.10e, bn=%.10e\n", n, an(n), bn(n));
end

% --- plot ---
figure;
plot(x, f(x), "LineWidth", 2); hold on;
plot(x, S, "LineWidth", 1.5);
grid on;
xlabel("x"); ylabel("value");
title(sprintf("Fourier partial sum N=%d (period 2\\pi)", N));
legend("f(x)", "S_N(x)", "location", "best");

