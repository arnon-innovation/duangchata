"""Builds lib/ounrak_fate/astronomy/tables.rb. Run by hand; the gem does not need Python.

Inputs, in the folder given as the first argument:
  vsop/{mer,ven,ear,mar,jup,sat,ura,nep}  VSOP87D files from https://ftp.imcce.fr/pub/ephem/planets/vsop87/
  jpl/{pluto,chiron}.txt                  Horizons heliocentric vectors, ecliptic J2000, AU, CSV, 1899-2101
  jpl/moon_elements.txt                   Horizons geocentric elements of the Moon, ecliptic J2000, CSV, 1899-2101

Planets: the VSOP87D series, without the terms too small to matter between 1900 and 2100.
Pluto and Chiron: Chebyshev polynomials fitted to the JPL positions.
Moon's true node: a sine series in the Moon's arguments, fitted to the JPL orbit.
"""
import sys
import numpy as np

SRC, OUT = sys.argv[1], sys.argv[2]
MILLENNIA = 0.102          # furthest the range reaches from J2000
CUTOFF = 1.5e-7            # radians; about 0.03 arcseconds
PLANETS = dict(mer="mercury", ven="venus", ear="earth", mar="mars", jup="jupiter", sat="saturn", ura="uranus", nep="neptune")


def vsop(path):
    series = {v: {} for v in (1, 2, 3)}
    for line in open(path):
        if "VARIABLE" in line:
            variable, power = int(line.split("VARIABLE")[1].split()[0]), int(line.split("*T**")[1].split()[0])
            continue
        a, b, c = (float(x) for x in line[79:].split())
        series[variable].setdefault(power, []).append((a, b, c))
    distance = series[3][0][0][0]
    kept = {}
    for variable, powers in series.items():
        cutoff = CUTOFF * (distance if variable == 3 else 1)
        rows = [[t for t in powers[p] if t[0] * MILLENNIA**p > cutoff] for p in sorted(powers)]
        while rows and not rows[-1]:
            rows.pop()
        kept[variable] = rows
    return kept


def horizons(path):
    text = open(path).read().split("$$SOE")[1].split("$$EOE")[0].strip().splitlines()
    return [line.split(",") for line in text]


def chebyshev(path, years, degree):
    rows = horizons(path)
    jd = np.array([float(r[0]) for r in rows])
    xyz = np.array([[float(v) for v in r[2:5]] for r in rows])
    step = years * 365.25
    segments, worst = [], 0
    start = 2414655.5
    while start < jd[-1] - 1:
        inside = (jd >= start - 1e-6) & (jd <= start + step + 1e-6)
        x = 2 * (jd[inside] - start) / step - 1
        fit = [np.polynomial.chebyshev.chebfit(x, xyz[inside, k], degree) for k in range(3)]
        error = max(np.abs(np.polynomial.chebyshev.chebval(x, fit[k]) - xyz[inside, k]).max() for k in range(3))
        worst = max(worst, error / np.linalg.norm(xyz[inside], axis=1).min())
        segments.append(fit)
        start += step
    print(path, "worst fit", round(np.degrees(worst) * 3600, 3), "arcsec,", len(segments), "segments")
    return step, segments


def moon_arguments(t):
    d = 297.8501921 + 445267.1114034 * t - 0.0018819 * t**2
    m = 357.5291092 + 35999.0502909 * t - 0.0001536 * t**2
    mp = 134.9633964 + 477198.8675055 * t + 0.0087414 * t**2
    f = 93.2720950 + 483202.0175233 * t - 0.0036539 * t**2
    node = 125.0445479 - 1934.1362891 * t + 0.0020754 * t**2
    return np.radians([d, m, mp, f, node])


def node_terms(path):
    rows = horizons(path)
    jd = np.array([float(r[0]) for r in rows])
    inclination, node = (np.radians([float(r[k]) for r in rows]) for k in (4, 5))
    t = (jd - 2451545.0) / 36525
    # Turn the pole of the orbit from the ecliptic of J2000 to the ecliptic of date.
    sec = np.pi / 648000
    eta = (47.0029 * t - 0.03302 * t**2) * sec
    pi_ = np.radians(174.876384) - (869.8089 * t - 0.03536 * t**2) * sec
    p = (5029.0966 * t + 1.11113 * t**2) * sec
    lon, lat = node - np.pi / 2, np.pi / 2 - inclination
    a = np.cos(eta) * np.cos(lat) * np.sin(pi_ - lon) - np.sin(eta) * np.sin(lat)
    b = np.cos(lat) * np.cos(pi_ - lon)
    true = p + pi_ - np.arctan2(a, b) + np.pi / 2
    mean = np.radians(125.0445479 - 1934.1362891 * t + 0.0020754 * t**2)
    difference = np.degrees((true - mean + np.pi) % (2 * np.pi) - np.pi)

    arguments = moon_arguments(t)
    combos = [(i, j, k, l, 0) for i in range(-6, 7) for j in range(-2, 3) for k in range(-3, 4) for l in (0, 2, 4)
              if (l, i, j, k) > (0, 0, 0, 0)]
    # The Earth's flattening tilts the orbit a little as the node goes round.
    combos += [(i, 0, k, l, n) for i in (-2, 0, 2) for k in (-1, 0, 1) for l in (0, 1, 2) for n in (-1, 1, 2) if (i, k, l, n) != (0, 0, 0, -1)]
    def solve(chosen):
        matrix = np.column_stack([np.sin(np.dot(c, arguments)) for c in chosen] + [np.ones_like(t), t])
        solution = np.linalg.lstsq(matrix, difference, rcond=None)[0]
        return solution, difference - matrix @ solution
    solution, _ = solve(combos)
    chosen = [c for c, s in zip(combos, solution) if abs(s) > 0.0012]
    solution, rest = solve(chosen)
    print("true node:", len(chosen), "terms, offset", solution[-2:], "rms", round(rest.std() * 3600, 1), "worst", round(np.abs(rest).max() * 3600, 1), "arcsec")
    return sorted(((round(s, 5), *c) for c, s in zip(chosen, solution)), key=lambda r: -abs(r[0]))


def ruby(rows, digits):
    return "[ " + ", ".join("[ " + ", ".join(f"{v:.{d}f}" for v, d in zip(r, digits)) + " ]" for r in rows) + " ]"


out = ["# Generated by tools/build_ephemeris.py. Do not edit by hand.",
       "module OunrakFate", "  module Astronomy", "    module Tables",
       "      # Heliocentric longitude, latitude (radians) and distance (AU): [ amplitude, phase, frequency ],",
       "      # one list per power of time in Julian millennia. Source: VSOP87D, Bretagnon and Francou (1988).",
       "      VSOP87 = {"]
count = 0
for code, name in PLANETS.items():
    out.append(f"        {name}: [")
    for variable, rows in vsop(f"{SRC}/vsop/{code}").items():
        count += sum(map(len, rows))
        out.append("          [")
        out += [f"            {ruby(r, (8, 5, 5)) if r else '[]'}," for r in rows]
        out[-1] = out[-1].rstrip(",")
        out.append("          ]" + ("," if variable < 3 else ""))
    out.append("        ]" + ("" if code == "nep" else ","))
out.append("      }.freeze")
print("VSOP87 terms kept:", count)

out += ["", "      # Heliocentric x, y, z (AU, ecliptic of J2000), one Chebyshev set per time segment.",
        "      # Fitted to NASA JPL Horizons positions.", "      CHEBYSHEV = {"]
for name, years, degree in (("pluto", 29, 26), ("chiron", 14.5, 24)):
    step, segments = chebyshev(f"{SRC}/jpl/{name}.txt", years, degree)
    out.append(f"        {name}: {{ start: 2414655.5, days: {step}, segments: [")
    out += ["          [ " + ", ".join("[ " + ", ".join(f"{v:.7f}" for v in axis) + " ]" for axis in s) + " ]" + ("," if i < len(segments) - 1 else "") for i, s in enumerate(segments)]
    out.append("        ] }" + ("," if name == "pluto" else ""))
out.append("      }.freeze")

out += ["", "      # True minus mean node: [ degrees, multiples of D, M, M', F and the mean node ], each times a sine.",
        "      # Fitted to the Moon's orbit from NASA JPL Horizons.", "      NODE = ["]
terms = node_terms(f"{SRC}/jpl/moon_elements.txt")
out += [f"        [ {s:.5f}, {i}, {j}, {k}, {l}, {o} ]" + ("," if n < len(terms) - 1 else "") for n, (s, i, j, k, l, o) in enumerate(terms)]
out += ["      ].freeze", "    end", "  end", "end"]
open(OUT, "w").write("\n".join(out) + "\n")
