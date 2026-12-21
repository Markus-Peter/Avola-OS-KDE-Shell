.pragma library
// The sun for the world clock (NOAA's simple formulas, good to a few minutes):
// where it stands, when it rises and sets, and whether it is day somewhere.

var RAD = Math.PI / 180;

// declination (radians) and equation of time (minutes) for a Date
function _parts(date) {
    var start = Date.UTC(date.getUTCFullYear(), 0, 0);
    var doy = (date.getTime() - start) / 86400000;            // day of the year, with the time
    var g = 2 * Math.PI / 365 * (doy - 1);
    var eqt = 229.18 * (0.000075 + 0.001868 * Math.cos(g) - 0.032077 * Math.sin(g)
              - 0.014615 * Math.cos(2 * g) - 0.040849 * Math.sin(2 * g));
    var decl = 0.006918 - 0.399912 * Math.cos(g) + 0.070257 * Math.sin(g) - 0.006758 * Math.cos(2 * g)
               + 0.000907 * Math.sin(2 * g) - 0.002697 * Math.cos(3 * g) + 0.00148 * Math.sin(3 * g);
    return { decl: decl, eqt: eqt };
}

// the point where the sun stands straight overhead: { lat, lon } in degrees
function subsolar(date) {
    var p = _parts(date);
    var utcMin = date.getUTCHours() * 60 + date.getUTCMinutes() + date.getUTCSeconds() / 60;
    var lon = -(utcMin + p.eqt - 720) / 4;
    lon = ((lon + 540) % 360) - 180;
    return { lat: p.decl / RAD, lon: lon };
}

// is the sun up at lat/lon (degrees)?
function isDay(lat, lon, date) {
    var s = subsolar(date);
    var la = lat * RAD, sl = s.lat * RAD;
    return Math.sin(la) * Math.sin(sl) + Math.cos(la) * Math.cos(sl) * Math.cos((lon - s.lon) * RAD) > -0.0145;
}

// sunrise / sunset in local minutes of that place's day (offset = minutes east of UTC):
// { from, to }; polar night { from: 0, to: 0 }, midnight sun { from: 0, to: 1440 }
function daylight(lat, lon, date, offset) {
    var p = _parts(date);
    var la = lat * RAD;
    var cosH = Math.cos(90.833 * RAD) / (Math.cos(la) * Math.cos(p.decl)) - Math.tan(la) * Math.tan(p.decl);
    if (cosH > 1) return { from: 0, to: 0 };
    if (cosH < -1) return { from: 0, to: 1440 };
    var ha = Math.acos(cosH) / RAD;
    return { from: 720 - 4 * (lon + ha) - p.eqt + offset, to: 720 - 4 * (lon - ha) - p.eqt + offset };
}
