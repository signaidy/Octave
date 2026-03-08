function modulaciones_digitales(byte_val)
  % Simulacion de modulaciones digitales ASK, FSK y PSK usando 1 byte.
  % Uso:
  %   modulaciones_digitales()       % usa 0xA5 por defecto
  %   modulaciones_digitales(173)    % cualquier valor entre 0 y 255

  if nargin < 1 || isempty(byte_val)
    byte_val = hex2dec('A5');
  end

  if byte_val < 0 || byte_val > 255 || floor(byte_val) ~= byte_val
    error('El byte debe ser un entero entre 0 y 255.');
  end

  bits = bitget(uint8(byte_val), 8:-1:1); % MSB -> LSB

  % Parametros
  Rb = 100;              % tasa de bit [bits/s]
  Tb = 1 / Rb;           % duracion por bit [s]
  fs = 10000;            % frecuencia de muestreo [Hz]
  Ns = round(Tb * fs);   % muestras por bit

  fc = 1000;             % portadora base [Hz]
  f0 = 700;              % FSK para bit 0
  f1 = 1300;             % FSK para bit 1
  A0 = 0.25;             % ASK para bit 0
  A1 = 1.0;              % ASK para bit 1

  nbits = length(bits);
  t = (0:(nbits * Ns - 1)) / fs;

  baseband = zeros(1, nbits * Ns);
  ask = zeros(1, nbits * Ns);
  fsk = zeros(1, nbits * Ns);
  psk = zeros(1, nbits * Ns);

  for k = 1:nbits
    idx = (k - 1) * Ns + (1:Ns);
    tk = t(idx);
    b = bits(k);

    baseband(idx) = b;

    % ASK binaria (OOK con A0 > 0 para mejor visualizacion)
    Ak = A0 + (A1 - A0) * b;
    ask(idx) = Ak * sin(2 * pi * fc * tk);

    % FSK binaria
    fk = f0 + (f1 - f0) * b;
    fsk(idx) = sin(2 * pi * fk * tk);

    % BPSK (0 -> pi, 1 -> 0)
    phik = pi * (1 - b);
    psk(idx) = sin(2 * pi * fc * tk + phik);
  end

  byte_bin = dec2bin(byte_val, 8);

  figure('Name', 'Simulacion ASK/FSK/PSK con 1 byte', 'NumberTitle', 'off');

  subplot(4, 1, 1);
  stairs(t, baseband, 'LineWidth', 1.4);
  ylim([-0.2 1.2]);
  grid on;
  ylabel('Bit');
  title(sprintf('Byte modulador: 0x%02X (%s)', byte_val, byte_bin));

  subplot(4, 1, 2);
  plot(t, ask, 'LineWidth', 1.1);
  grid on;
  ylabel('ASK');
  title('Amplitude Shift Keying (ASK)');

  subplot(4, 1, 3);
  plot(t, fsk, 'LineWidth', 1.1);
  grid on;
  ylabel('FSK');
  title('Frequency Shift Keying (FSK)');

  subplot(4, 1, 4);
  plot(t, psk, 'LineWidth', 1.1);
  grid on;
  ylabel('PSK');
  xlabel('Tiempo (s)');
  title('Phase Shift Keying (BPSK)');
end
