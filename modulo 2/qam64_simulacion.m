function qam64_simulacion(nsym, seed)
  % Simulacion de modulacion QAM64 (64-QAM) en Octave.
  % Muestra:
  %   1) Representacion polar (radio vs angulo)
  %   2) Representacion de senales generadas (I/Q y QAM pasabanda)
  %
  % Uso:
  %   qam64_simulacion()          % 40 simbolos aleatorios
  %   qam64_simulacion(64)        % numero de simbolos
  %   qam64_simulacion(64, 10)    % con semilla fija

  if nargin < 1 || isempty(nsym)
    nsym = 40;
  end
  if nargin < 2 || isempty(seed)
    seed = [];
  end

  if nsym <= 0 || floor(nsym) ~= nsym
    error('nsym debe ser un entero positivo.');
  end

  if ~isempty(seed)
    rand("seed", seed);
  end

  M = 64;
  k = log2(M);                  % bits por simbolo = 6

  % Parametros temporales para generar las senales
  Rs = 100;                     % tasa de simbolos [simbolos/s]
  Ts = 1 / Rs;                  % periodo de simbolo [s]
  fs = 20000;                   % frecuencia de muestreo [Hz]
  Ns = round(Ts * fs);          % muestras por simbolo
  fc = 1500;                    % frecuencia portadora [Hz]

  % Generacion de bits aleatorios y agrupacion en simbolos (6 bits por simbolo)
  bits = randi([0 1], 1, nsym * k);
  bit_groups = reshape(bits, k, nsym).';   % [nsym x 6]

  % Mapeo Gray 3 bits -> nivel 8-PAM en cada eje
  % Indices Gray (000,001,011,010,110,111,101,100)
  % Se convierten a niveles [-7 -5 -3 -1 1 3 5 7]
  levels = [-7 -5 -3 -1 1 3 5 7];
  gray_to_index = [0 1 3 2 7 6 4 5];       % binario -> indice Gray

  I = zeros(1, nsym);
  Q = zeros(1, nsym);

  for n = 1:nsym
    bI = bit_groups(n, 1:3);
    bQ = bit_groups(n, 4:6);

    idxI_bin = bI(1) * 4 + bI(2) * 2 + bI(3);
    idxQ_bin = bQ(1) * 4 + bQ(2) * 2 + bQ(3);

    idxI = gray_to_index(idxI_bin + 1) + 1;
    idxQ = gray_to_index(idxQ_bin + 1) + 1;

    I(n) = levels(idxI);
    Q(n) = levels(idxQ);
  end

  % Normalizacion de energia promedio para 64-QAM cuadrada: Es = 42
  I = I / sqrt(42);
  Q = Q / sqrt(42);

  % Coordenadas polares de los simbolos
  r = sqrt(I .^ 2 + Q .^ 2);
  theta = atan2(Q, I);

  % Rejilla ideal completa 64-QAM (8x8) para validar alineacion visual
  [I_grid, Q_grid] = meshgrid(levels / sqrt(42), levels / sqrt(42));
  ideal_points = I_grid(:) + 1i * Q_grid(:);
  r_ideal = abs(ideal_points);
  theta_ideal = angle(ideal_points);

  % Expansion temporal (pulso rectangular por simbolo)
  I_bb = kron(I, ones(1, Ns));
  Q_bb = kron(Q, ones(1, Ns));
  t = (0:(length(I_bb) - 1)) / fs;

  % Modulacion en cuadratura (senal pasabanda real)
  carrier_i = cos(2 * pi * fc * t);
  carrier_q = sin(2 * pi * fc * t);
  s = I_bb .* carrier_i - Q_bb .* carrier_q;

  % Ventana 1: representacion polar
  figure('Name', 'Representacion Polar 64-QAM', 'NumberTitle', 'off', ...
         'Position', [60 80 900 700]);
  h1 = polar(theta_ideal, r_ideal, 'bo');
  set(h1, 'LineStyle', 'none', 'MarkerSize', 6, ...
          'MarkerFaceColor', [0.1 0.6 0.9]);
  hold on;
  h2 = polar(theta, r, 'r.');
  set(h2, 'LineStyle', 'none', 'MarkerSize', 10);
  hold off;
  title('Representacion polar de la constelacion 64-QAM');

  % Ventana 2: senales generadas
  figure('Name', 'Senales Generadas QAM64', 'NumberTitle', 'off', ...
         'Position', [1000 80 1000 760]);
  nplot = min(length(t), 8 * Ns); % mostrar primeros 8 simbolos

  subplot(2, 1, 1);
  stairs(t(1:nplot), I_bb(1:nplot), 'LineWidth', 1.2);
  hold on;
  stairs(t(1:nplot), Q_bb(1:nplot), 'LineWidth', 1.2);
  hold off;
  grid on;
  xlabel('Tiempo (s)');
  ylabel('Amplitud');
  title('Senales en banda base I(t) y Q(t)');
  legend('I(t)', 'Q(t)', 'Location', 'best');

  subplot(2, 1, 2);
  plot(t(1:nplot), s(1:nplot), 'LineWidth', 1.0);
  grid on;
  xlabel('Tiempo (s)');
  ylabel('s(t)');
  title(sprintf('Senal QAM64 modulada (fc = %d Hz)', fc));
end
