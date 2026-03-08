function sine_1hz(f, A, phi, duration)
  % Configurable sinusoidal wave with defaults:
  % sine_1hz() -> 1 Hz, amplitude 1, phase 0, duration 2 s
  % sine_1hz(f, A, phi, duration)
  if nargin < 1 || isempty(f), f = 1; end
  if nargin < 2 || isempty(A), A = 1; end
  if nargin < 3 || isempty(phi), phi = 0; end
  if nargin < 4 || isempty(duration), duration = 2; end

  dt = 0.001; % Time step
  t = 0:dt:duration;
  y = A * sin(2 * pi * f * t + phi);

  figure;
  plot(t, y, 'LineWidth', 1.5);
  grid on;
  xlabel('Time (s)');
  ylabel('Amplitude');
  title(sprintf('Sinusoidal Wave: %.3g Hz, A=%.3g, \\phi=%.3g rad', f, A, phi));
end
