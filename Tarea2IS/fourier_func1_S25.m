% fourier_s21_png_fix.m
% Genera f(t), calcula Fourier (trapz) y GUARDA PNG robustamente.

clear; close all; clc;

% ---------------------------
% 0) Forzar toolkit (intenta gnuplot, si no, qt)
% ---------------------------
try
  graphics_toolkit("gnuplot");
catch
  graphics_toolkit("qt");
end_try_catch

fprintf("Toolkit actual: %s\n", graphics_toolkit());

% ---------------------------
% 1) Parámetros
% ---------------------------
T = 2;
w0 = 2*pi/T;     % pi
N  = 21;
Npts = 80000;

outdir = "plots_png";
if ~exist(outdir, "dir")
  mkdir(outdir);
endif

t = linspace(0, T, Npts+1);
t(end) = [];

% ---------------------------
% 2) Señal f(t)
% ---------------------------
x = t - 1;
base = sqrt(max(0, 1 - x.^2));

f = zeros(size(t));
f(t < 1)  =  base(t < 1);
f(t >= 1) = -base(t >= 1);

% ---------------------------
% 3) Coeficientes Fourier (trapz)
% ---------------------------
a0 = trapz(t, f);
a = zeros(N, 1);
b = zeros(N, 1);

for n = 1:N
  a(n) = trapz(t, f .* cos(n*w0*t));
  b(n) = trapz(t, f .* sin(n*w0*t));
endfor

coef = [(1:N)', a, b];
csvwrite(fullfile(outdir, "coeficientes_an_bn.csv"), coef);

% ---------------------------
% 4) Reconstrucción S_N(t)
% ---------------------------
S = (a0/2) * ones(size(t));
for n = 1:N
  S = S + a(n)*cos(n*w0*t) + b(n)*sin(n*w0*t);
endfor

% ---------------------------
% 5) Guardado robusto de figuras
% ---------------------------
function must_save_png(fig, filepath)
  % Asegurar tamaño razonable
  set(fig, "paperpositionmode", "auto");

  % Intento 1: print explícito con handle
  try
    print(fig, filepath, "-dpng", "-r200");
  catch err
    fprintf("print() falló: %s\n", err.message);
  end_try_catch

  % Intento 2 (fallback): saveas
  if ~exist(filepath, "file")
    try
      saveas(fig, filepath);
    catch err
      fprintf("saveas() falló: %s\n", err.message);
    end_try_catch
  endif

  % Validación
  if exist(filepath, "file")
    info = dir(filepath);
    fprintf("OK: %s (%.1f KB)\n", filepath, info.bytes/1024);
  else
    fprintf("ERROR: No se creó %s\n", filepath);
  endif
endfunction

% ---------------------------
% 6) Figuras (SIN zoom Gibbs)
% ---------------------------

% Figura 1: f(t) vs S21(t)
fig1 = figure();
plot(t, f, "LineWidth", 2); hold on;
plot(t, S, "--", "LineWidth", 2);
grid on;
xlim([0 2]); ylim([-1.2 1.2]);
xlabel("t (s)"); ylabel("Amplitud");
title(sprintf("f(t) vs S_{%d}(t), T=2", N));
legend("f(t)", sprintf("S_%d(t)", N), "Location", "northeast");
must_save_png(fig1, fullfile(outdir, "figure1_f_vs_S21.png"));
close(fig1);

% Figura 2: Error
fig2 = figure();
plot(t, f - S, "LineWidth", 2);
grid on; xlim([0 2]);
xlabel("t (s)"); ylabel("Error");
title(sprintf("Error: f(t) - S_{%d}(t)", N));
must_save_png(fig2, fullfile(outdir, "figure2_error.png"));
close(fig2);

% Figura 3: |a_n|
fig3 = figure();
stem(1:N, abs(a), "filled");
grid on;
xlabel("n"); ylabel("|a_n|");
title("|a_n| (ideal ~ 0 por simetría)");
must_save_png(fig3, fullfile(outdir, "figure3_abs_an.png"));
close(fig3);

% Figura 4: |b_n|
fig4 = figure();
stem(1:N, abs(b), "filled");
grid on;
xlabel("n"); ylabel("|b_n|");
title("|b_n|");
must_save_png(fig4, fullfile(outdir, "figure4_abs_bn.png"));
close(fig4);

% ---------------------------
% 7) Resumen
% ---------------------------
fprintf("\nListo.\n");
fprintf("PNG guardados en: %s/\n", outdir);
fprintf("CSV guardado en:  %s/coeficientes_an_bn.csv\n", outdir);
fprintf("a0 = %.12f\n", a0);

