clear; clc;

% Moving solar system: the sun translates while two planets orbit it.
[x, y, z] = sphere(19);
points = [x(:)'; y(:)'; z(:)'; ones(1, numel(x))];
angles = -360:18000;
steps = numel(angles);
centers = zeros(steps, 3, 3);
radii = [3, 1, 2];
colors = [1 0.7 0; 0.2 0.7 0.3; 0.2 0.4 1];

fig = figure(1); clf(fig);
ax = axes('Parent', fig);
hold(ax, 'on'); grid(ax, 'minor'); axis(ax, 'square');
xlabel(ax, 'x'); ylabel(ax, 'y'); zlabel(ax, 'z');
view(ax, [0 0 90]);
for body = 1:3
    surfaces(body) = surf(ax, x * radii(body), y * radii(body), z * radii(body), ...
        'FaceColor', colors(body, :), 'EdgeColor', 'none'); %#ok<SAGROW>
    trails(body) = plot3(ax, NaN, NaN, NaN, 'Color', colors(body, :)); %#ok<SAGROW>
end

for step = 1:steps
    if ~isgraphics(fig), break; end
    psi = angles(step);
    sunX = -30 + step * 0.1;
    centers(step, :, 1) = [sunX, 0, 0];
    centers(step, :, 2) = orbitCenter(sunX, 5, 2 * psi, -10);
    centers(step, :, 3) = orbitCenter(sunX, 11, 3 * psi, 20);
    tilts = [10, -10, -30];
    spins = [psi, 2 * psi, 5 * psi];
    for body = 1:3
        transformed = rotationY(tilts(body)) * rotationZ(spins(body)) * points;
        center = centers(step, :, body);
        set(surfaces(body), ...
            'XData', reshape(transformed(1, :), size(x)) * radii(body) + center(1), ...
            'YData', reshape(transformed(2, :), size(y)) * radii(body) + center(2), ...
            'ZData', reshape(transformed(3, :), size(z)) * radii(body) + center(3));
        set(trails(body), 'XData', centers(1:step, 1, body), ...
            'YData', centers(1:step, 2, body), 'ZData', centers(1:step, 3, body));
    end
    axis(ax, [-25 + psi / 10, 25 + psi / 10, -25, 25, -25, 25]);
    drawnow limitrate;
end

function center = orbitCenter(sunX, radius, angle, tilt)
    position = rotationY(tilt) * [radius * cosd(angle); radius * sind(angle); 0; 1];
    center = [sunX + position(1), position(2), position(3)];
end

function matrix = rotationY(angle)
    matrix = [cosd(angle) 0 sind(angle) 0; 0 1 0 0; ...
        -sind(angle) 0 cosd(angle) 0; 0 0 0 1];
end

function matrix = rotationZ(angle)
    matrix = [cosd(angle) -sind(angle) 0 0; sind(angle) cosd(angle) 0 0; ...
        0 0 1 0; 0 0 0 1];
end
