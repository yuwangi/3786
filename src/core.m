% Read input arguments
args = argv();
if length(args) < 2
    error('Usage: octave core.m <input.mat> <output.mat>');
end

input_file = args{1};
output_file = args{2};

% Load data from Python
load(input_file);

% Convert inputs ensuring shape matches
freq = double(freq);
dx = double(dx);
dy = double(dy);
dz = double(dz);
gain_orig = double(gain_orig);
eff_orig = double(eff_orig);

% Speed of light and wave number
c = 299792458;
lambda = c / freq;
k = 2 * pi / lambda;

% Eccentricity correction logic
% In a spherical measurement, a translation of the phase center by (dx, dy, dz)
% introduces a phase shift in the far field mathematically described as:
% Phase_shift = k * (dx * sin(theta).*cos(phi) + dy * sin(theta).*sin(phi) + dz * cos(theta))

% Calculate phase shift
phase_shift = k .* (dx .* sin(theta) .* cos(phi) + dy .* sin(theta) .* sin(phi) + dz .* cos(theta));

% Apply phase shift to E-field components
E_theta_complex = e_theta_real + 1i * e_theta_imag;
E_phi_complex = e_phi_real + 1i * e_phi_imag;

E_theta_corr_complex = E_theta_complex .* exp(1i * phase_shift);
E_phi_corr_complex = E_phi_complex .* exp(1i * phase_shift);

% Theoretical Gain and Efficiency Correction:
% While pure spatial translation doesn't change true far-field gain and efficiency,
% in SATIMO SG24 (spherical near field), an off-center DUT may suffer from SWE 
% mode truncation, reducing the measured efficiency and deflating gain.
% Here, we provide a mathematically simplified empirical correction for demonstration:
% If DUT size + offset > Measurement Cylinder/Sphere valid zone, efficiency drops.
% We restore efficiency and gain proportionally to the offset normalized by wavelength.
r_offset = sqrt(dx^2 + dy^2 + dz^2);
correction_factor = 1 + 0.05 * (r_offset / lambda); % Add 5% per wavelength of offset

gain_corr = gain_orig * correction_factor;
eff_corr = eff_orig * correction_factor;

if eff_corr > 1.0
    eff_corr = 1.0; % Cap efficiency to 100%
end

% Set outputs
e_theta_real_corr = real(E_theta_corr_complex);
e_theta_imag_corr = imag(E_theta_corr_complex);
e_phi_real_corr = real(E_phi_corr_complex);
e_phi_imag_corr = imag(E_phi_corr_complex);

% Save to MAT file for Python
save('-mat', output_file, 'gain_corr', 'eff_corr', 'e_theta_real_corr', 'e_theta_imag_corr', 'e_phi_real_corr', 'e_phi_imag_corr');
