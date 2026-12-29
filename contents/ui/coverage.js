.pragma library

// Share (0-100) of the screen that the windows cover together. Overlapping windows count once, parts outside the
// screen not at all. Both take objects with x, y, width and height.
function percent(screen, windows) {
    var area = screen.width * screen.height;
    if (!(area > 0)) return 0;

    var rects = [];
    var edges = [];
    for (var i = 0; i < windows.length; i++) {
        var w = windows[i];
        var left = Math.max(w.x, screen.x), right = Math.min(w.x + w.width, screen.x + screen.width);
        var top = Math.max(w.y, screen.y), bottom = Math.min(w.y + w.height, screen.y + screen.height);
        if (!(right > left && bottom > top)) continue;
        rects.push({ left: left, right: right, top: top, bottom: bottom });
        edges.push(left, right);
    }
    edges.sort(function (a, b) { return a - b; });
    rects.sort(function (a, b) { return a.top - b.top; });

    // Vertical strips between neighbouring window edges: in each one the covered height is constant
    var covered = 0;
    for (var e = 1; e < edges.length; e++) {
        var width = edges[e] - edges[e - 1];
        if (width <= 0) continue;
        var height = 0, reached = -Infinity;
        for (var r = 0; r < rects.length; r++) {
            if (rects[r].left > edges[e - 1] || rects[r].right < edges[e]) continue;
            height += Math.max(0, rects[r].bottom - Math.max(rects[r].top, reached));
            reached = Math.max(reached, rects[r].bottom);
        }
        covered += width * height;
    }
    return covered / area * 100;
}
