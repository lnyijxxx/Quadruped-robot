%% ========================================================================
%  FOUR-BAR LINKAGE LEG SIMULATION
%  Method: numerical circle-circle intersection 
%  To Run: press F5, or CTRL + enter
% =========================================================================

clear; clc; close all;

%% --------PARAMETERS & SETUP ---------------------
% Link lengths (cm)
L1 = 8.0;   % Ground (A to D, both fixed)
L2 = 4.0;   % Input crank (A to B)
L3 = 6.0;   % Coupler (B to C)
L4 = 7.5;   % Rocker (D to C)

% Fixed pivot points (ground link lies on the x-axis)
A = [0, 0];
D = [L1, 0];

% --is this actually a crank-rocker? Grashof condition ---
lens = sort([L1 L2 L3 L4]);
s = lens(1); l = lens(4); p = lens(2); q = lens(3);
if s + l < p + q
    fprintf('Grashof linkage confirmed: crank can rotate a full 360 deg.\n');
else
    warning('NOT Grashof -- crank may not fully rotate. Check your lengths.');
end

% Crank sweep: 0 to 360 degrees (drop the duplicate 360 = 0 frame)
nFrames   = 180;                      % animation resolution
thetaVec  = linspace(0, 2*pi, nFrames+1);
thetaVec(end) = [];

%% ---------------------SOLVE THE LINKAGE -----------------------
% For every crank angle, compute B (known, direct geometry) then solve for
% C using circle-circle intersection:
%   circle 1: center B, radius L3 (coupler)
%   circle 2: center D, radius L4 (rocker)
% Two solutions exist (the "open" and "crossed" assembly). We keep the
% branch continuous by picking whichever solution is closer to the
% previous frame's C.

Bpts = zeros(nFrames, 2);
Cpts = zeros(nFrames, 2);

Cprev = A + [ (L2+L3+ (0)) , 5];  % arbitrary seed above the ground line,
                                   % just biases the very first pick
for i = 1:nFrames
    theta = thetaVec(i);
    B = A + L2 * [cos(theta), sin(theta)];

    [C1, C2, isValid] = circleCircleIntersect(B, L3, D, L4);
    if ~isValid
        error('Linkage geometry is invalid at theta = %.1f deg (circles do not intersect).', rad2deg(theta));
    end

    % Pick the branch closest to the previous frame -> no mid-animation flip
    if norm(C1 - Cprev) <= norm(C2 - Cprev)
        C = C1;
    else
        C = C2;
    end

    Bpts(i, :) = B;
    Cpts(i, :) = C;
    Cprev = C;
end

%% ---------------------- HOUR 2: ADD THE LEG -----------------------------
% The foot is a point rigidly attached to the COUPLER (link B-C), extended
% past C at a fixed offset angle. Because it's rigidly attached to a
% coupler link (not the rocker), it traces an interesting curved path --
% this is the same trick real leg mechanisms (Jansen/Klann-style) use.

legLen   = 5.0;              % length of the extra leg segment, C -> Foot (cm)
legAngle = deg2rad(25);      % fixed offset angle from the coupler direction

Fpts = zeros(nFrames, 2);
for i = 1:nFrames
    B = Bpts(i, :);
    C = Cpts(i, :);
    couplerDir = (C - B) / norm(C - B);
    R = [cos(legAngle) -sin(legAngle); sin(legAngle) cos(legAngle)];
    legDir = (R * couplerDir')';
    Fpts(i, :) = C + legLen * legDir;
end

%% ---------------------- ANIMATE + POLISH -------------------------
fig = figure('Color', 'w', 'Position', [100 100 800 700]);
ax = axes(fig); hold(ax, 'on'); grid(ax, 'on'); axis(ax, 'equal');

% Fixed plot bounds so the animation doesn't jitter/rescale every frame
allX = [Bpts(:,1); Cpts(:,1); Fpts(:,1); A(1); D(1)];
allY = [Bpts(:,2); Cpts(:,2); Fpts(:,2); A(2); D(2)];
pad = 2;
xlim(ax, [min(allX)-pad, max(allX)+pad]);
ylim(ax, [min(allY)-pad, max(allY)+pad]);
xlabel(ax, 'X (cm)'); ylabel(ax, 'Y (cm)');
title(ax, 'Four-Bar Linkage Leg Mechanism');

% Colors for each link
groundColor  = [0.5 0.5 0.5];
crankColor   = [0.85 0.20 0.20];
couplerColor = [0.20 0.45 0.85];
rockerColor  = [0.20 0.65 0.30];
legColor     = [0.60 0.20 0.75];
footColor    = [0.95 0.55 0.10];

% Static ground link (A-D never moves)
plot(ax, [A(1) D(1)], [A(2) D(2)], '-', 'Color', groundColor, 'LineWidth', 4);

% Graphics handles that get updated every frame
hCrank   = plot(ax, nan, nan, '-o', 'Color', crankColor,   'LineWidth', 3, 'MarkerFaceColor', crankColor);
hCoupler = plot(ax, nan, nan, '-o', 'Color', couplerColor, 'LineWidth', 3, 'MarkerFaceColor', couplerColor);
hRocker  = plot(ax, nan, nan, '-o', 'Color', rockerColor,  'LineWidth', 3, 'MarkerFaceColor', rockerColor);
hLeg     = plot(ax, nan, nan, '-o', 'Color', legColor,     'LineWidth', 3, 'MarkerFaceColor', legColor);
hFootPt  = plot(ax, nan, nan, 'o', 'Color', footColor, 'MarkerFaceColor', footColor, 'MarkerSize', 8);
hTrace   = plot(ax, nan, nan, '.', 'Color', footColor, 'MarkerSize', 6);   % foot trajectory trail

% Joint labels (A, D fixed; B, C, Foot updated each frame)
textOffset = 0.4;
textA = text(ax, A(1)+textOffset, A(2)-textOffset, 'A', 'FontWeight', 'bold', 'FontSize', 12);
textD = text(ax, D(1)+textOffset, D(2)-textOffset, 'D', 'FontWeight', 'bold', 'FontSize', 12);
textB = text(ax, nan, nan, 'B', 'FontWeight', 'bold', 'FontSize', 12);
textC = text(ax, nan, nan, 'C', 'FontWeight', 'bold', 'FontSize', 12);
textF = text(ax, nan, nan, 'Foot', 'FontWeight', 'bold', 'FontSize', 11, 'Color', footColor);

% Link name labels (positioned once, roughly, updated with midpoints)
labelCrank   = text(ax, nan, nan, 'Crank',   'Color', crankColor,   'FontSize', 9);
labelCoupler = text(ax, nan, nan, 'Coupler', 'Color', couplerColor, 'FontSize', 9);
labelRocker  = text(ax, nan, nan, 'Rocker',  'Color', rockerColor,  'FontSize', 9);
labelLeg     = text(ax, nan, nan, 'Leg',     'Color', legColor,     'FontSize', 9);

angleText = text(ax, min(allX)-pad+0.3, max(allY)+pad-0.5, '', 'FontSize', 11, 'FontWeight', 'bold');

legend(ax, [hCrank hCoupler hRocker hLeg hFootPt], ...
    {'Crank (AB)', 'Coupler (BC)', 'Rocker (DC)', 'Leg (C-Foot)', 'Foot'}, ...
    'Location', 'southoutside', 'Orientation', 'horizontal');

% --- GIF export setup ---
gifFilename = 'four_bar_leg.gif';
firstFrame = true;

footTraceX = [];
footTraceY = [];

for i = 1:nFrames
    B = Bpts(i, :);
    C = Cpts(i, :);
    F = Fpts(i, :);

    set(hCrank,   'XData', [A(1) B(1)], 'YData', [A(2) B(2)]);
    set(hCoupler, 'XData', [B(1) C(1)], 'YData', [B(2) C(2)]);
    set(hRocker,  'XData', [D(1) C(1)], 'YData', [D(2) C(2)]);
    set(hLeg,     'XData', [C(1) F(1)], 'YData', [C(2) F(2)]);
    set(hFootPt,  'XData', F(1),        'YData', F(2));

    footTraceX(end+1) = F(1); %#ok<SAGROW>
    footTraceY(end+1) = F(2); %#ok<SAGROW>
    set(hTrace, 'XData', footTraceX, 'YData', footTraceY);

    set(textB, 'Position', [B(1)+textOffset, B(2)+textOffset]);
    set(textC, 'Position', [C(1)+textOffset, C(2)+textOffset]);
    set(textF, 'Position', [F(1)+textOffset, F(2)+textOffset]);

    set(labelCrank,   'Position', [(A(1)+B(1))/2, (A(2)+B(2))/2 + 0.3]);
    set(labelCoupler, 'Position', [(B(1)+C(1))/2, (B(2)+C(2))/2 + 0.3]);
    set(labelRocker,  'Position', [(D(1)+C(1))/2, (D(2)+C(2))/2 + 0.3]);
    set(labelLeg,     'Position', [(C(1)+F(1))/2, (C(2)+F(2))/2 + 0.3]);

    set(angleText, 'String', sprintf('Crank angle: %6.1f deg', rad2deg(thetaVec(i))));

    drawnow;

    % --- capture frame for GIF ---
    frame = getframe(fig);
    im = frame2im(frame);
    [imind, cm] = rgb2ind(im, 256);
    if firstFrame
        imwrite(imind, cm, gifFilename, 'gif', 'Loopcount', inf, 'DelayTime', 0.03);
        firstFrame = false;
    else
        imwrite(imind, cm, gifFilename, 'gif', 'WriteMode', 'append', 'DelayTime', 0.03);
    end
end

fprintf('Done. Animation saved as %s\n', gifFilename);

