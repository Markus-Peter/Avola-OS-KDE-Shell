// Sunrise and sunset for a place, from the NOAA solar calculation (accurate to
// about a minute, which is plenty for a wallpaper). Plain JavaScript without
// any Plasma import, so tests/desktop-logic-test.js runs the same code with node.
//
//   sunTimes(date, lat, lon) -> { rise, set, polar }
//     rise, set: Date objects of the local calendar day that contains `date`,
//                or null when the sun does not rise or set that day
//     polar:     "day" (sun up all day), "night" (sun down all day) or null
//   isNight(date, sun) -> true between sunset and the next sunrise
//
// lat is degrees north, lon degrees east.
.pragma library

function rad(d) { return d * Math.PI / 180; }
function deg(r) { return r * 180 / Math.PI; }

// Solar declination (radians) and equation of time (minutes) for T, the
// number of Julian centuries since J2000.
function sunDeclinationAndEquation(T) {
    var L0 = (280.46646 + T * (36000.76983 + T * 0.0003032)) % 360;
    var M = 357.52911 + T * (35999.05029 - 0.0001537 * T);
    var e = 0.016708634 - T * (0.000042037 + 0.0000001267 * T);
    var mRad = rad(M);
    var C = Math.sin(mRad) * (1.914602 - T * (0.004817 + 0.000014 * T))
          + Math.sin(2 * mRad) * (0.019993 - 0.000101 * T)
          + Math.sin(3 * mRad) * 0.000289;
    var trueLong = L0 + C;
    var omega = 125.04 - 1934.136 * T;
    var appLong = trueLong - 0.00569 - 0.00478 * Math.sin(rad(omega));
    var obliq0 = 23 + (26 + (21.448 - T * (46.815 + T * (0.00059 - T * 0.001813))) / 60) / 60;
    var obliq = obliq0 + 0.00256 * Math.cos(rad(omega));
    var decl = Math.asin(Math.sin(rad(obliq)) * Math.sin(rad(appLong)));
    var y = Math.pow(Math.tan(rad(obliq) / 2), 2);
    var l0r = rad(L0);
    var eqTime = 4 * deg(y * Math.sin(2 * l0r)
                         - 2 * e * Math.sin(mRad)
                         + 4 * e * y * Math.sin(mRad) * Math.cos(2 * l0r)
                         - 0.5 * y * y * Math.sin(4 * l0r)
                         - 1.25 * e * e * Math.sin(2 * mRad));
    return { decl: decl, eqTime: eqTime };
}

// Sunrise and sunset in minutes after 00:00 UTC of the given calendar date.
function sunEvents(year, month, day, lat, lon) {
    var jdNoon = Date.UTC(year, month, day, 12) / 86400000 + 2440587.5;
    var T = (jdNoon - 2451545.0) / 36525;
    var s = sunDeclinationAndEquation(T);
    var latR = rad(lat);
    // 90.833 degrees: the upper edge of the sun, with refraction
    var cosHa = Math.cos(rad(90.833)) / (Math.cos(latR) * Math.cos(s.decl))
              - Math.tan(latR) * Math.tan(s.decl);
    if (cosHa > 1) return { polar: "night" };
    if (cosHa < -1) return { polar: "day" };
    var ha = deg(Math.acos(cosHa));
    var noon = 720 - 4 * lon - s.eqTime;   // solar noon, minutes UTC
    return { riseMin: noon - 4 * ha, setMin: noon + 4 * ha, polar: null };
}

function sunTimes(date, lat, lon) {
    var y = date.getFullYear(), m = date.getMonth(), d = date.getDate();
    // The formulas break down at the poles; a wallpaper does not need them there.
    var la = Math.max(-89.9, Math.min(89.9, Number(lat)));
    var ev = sunEvents(y, m, d, la, Number(lon));
    if (ev.polar) return { rise: null, set: null, polar: ev.polar };
    var midnightUtc = Date.UTC(y, m, d);
    return {
        rise: new Date(midnightUtc + ev.riseMin * 60000),
        set: new Date(midnightUtc + ev.setMin * 60000),
        polar: null
    };
}

function isNight(date, sun) {
    if (sun.polar) return sun.polar === "night";
    return date < sun.rise || date >= sun.set;
}
