function [C1, C2, isValid] = circleCircleIntersect(centerP, radiusP, centerQ, radiusQ)
% Find the intersection point(s) of two circles.
%   Circle P: center = centerP, radius = radiusP
%   Circle Q: center = centerQ, radius = radiusQ
% Returns both intersection points C1, C2, and a validity flag.

    d = norm(centerQ - centerP);

    % No solution if circles are too far apart or one is inside the other
    if d > (radiusP + radiusQ) || d < abs(radiusP - radiusQ) || d == 0
        C1 = [NaN NaN]; C2 = [NaN NaN]; isValid = false;
        return;
    end

    a = (radiusP^2 - radiusQ^2 + d^2) / (2*d);
    hSq = radiusP^2 - a^2;
    if hSq < 0
        C1 = [NaN NaN]; C2 = [NaN NaN]; isValid = false;
        return;
    end
    h = sqrt(hSq);

    midPoint = centerP + a * (centerQ - centerP) / d;
    perp = [-(centerQ(2) - centerP(2)), (centerQ(1) - centerP(1))] / d;

    C1 = midPoint + h * perp;
    C2 = midPoint - h * perp;
    isValid = true;
end
