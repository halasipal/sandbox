using System;
struct Point {
    public double t, s, v, a;
    public Point(double t, double s, double v, double a) {
        this.t = t; this.s = s; this.v = v; this.a = a;
    }
    public override string ToString() { return $"{t}\t{s}\t{v}\t{a}"; }
}
class Program {
    const double r = 1, g = 9.81, mu = 0.15, dt = 1e-3;
    static double d2s(double ds, double s) {
        // d2s(t) = a(t) = g*cos(fi(t)) - sign(v(t))*mu*{g*sin(fi(t))+v(t)^2/r}
        // 0 = d2s(t) + sign(ds(t))*mu/r*ds(t)^2 + g*{sign(ds(t))*mu*sin(fi(t))-cos(fi(t))}, s(t)=r*fi(t)
        return -(Math.Sign(ds) * mu / r * ds * ds + g * (Math.Sign(ds) * mu * Math.Sin(s / r) - Math.Cos(s / r)));
    }
    static void Main() {
        const string file = "data.txt";
        const double limit = 2 * Math.PI;
        const int steps = (int)(limit / dt);
        Point[] points = new Point[steps];
        // t(0) = s(0) = v(0) = 0, a(0) will be updated
        points[0] = new Point(0, 0, 0, 0);
        double t, s, v, a;
        for (int i = 1; i < steps; i++) {
            a = points[i - 1].a = d2s(points[i - 1].v, points[i - 1].s);
            v = points[i - 1].v + a * dt;
            s = points[i - 1].s + points[i - 1].v * dt + a * dt * dt / 2;
            t = points[i - 1].t + dt;
            points[i] = new Point(t, s, v, a);
            //Console.WriteLine(points[i]);
        }
        System.IO.File.WriteAllLines(file, Array.ConvertAll(points, point => point.ToString()));
        // can be visualized by Excel
        // level shifts of a(t) are valid in real physics: the sign changes immediately on stop (like on a slope)
        // thats why the object "hesitates", when run out of kinetical energy: getting a new, lower a(t) and lower slope of v(t)
    }
}
