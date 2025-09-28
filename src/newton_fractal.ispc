#define SX 1111
#define SY 1111

// #define SX 10200
// #define SY 10200

#define TOLERANCE 0.0000001d
#define SQ3 1.7320508075688772

struct Complex {
    double x, y;
};

inline Complex operator*(const Complex& a, const Complex& b) {
    Complex r;
    r.x = a.x * b.x - a.y * b.y;
    r.y = a.x * b.y + a.y * b.x;
    return r;
}

inline Complex operator-(const Complex& a, const Complex& b) {
    Complex r;
    r.x = a.x - b.x;
    r.y = a.y - b.y;
    return r;
}

inline Complex operator/(const Complex& a, const Complex& b) {
    Complex r;
    double denom = b.x * b.x + b.y * b.y;
    r.x = (a.x * b.x + a.y * b.y) / denom;
    r.y = (a.y * b.x - a.x * b.y) / denom;
    return r;
}

inline double distC(const Complex& c) {
    return c.x * c.x + c.y * c.y;
}

inline Complex expNC(const Complex& c, uniform int n) {
    Complex res = c;
    for (uniform int i = 1; i < n; ++i)
        res = res * c;
    return res;
}

inline Complex poly(const Complex& z, uniform int n) {
    Complex res = expNC(z, n);
    res.x -= 1.0;
    return res;
}

inline Complex dpoly(const Complex& z, uniform int n) {
    Complex res = expNC(z, n - 1);
    res.x *= n;
    res.y *= n;
    return res;
}

export void drawit(uniform double gr_r[SY * SX],
                   uniform double gr_g[SY * SX],
                   uniform double gr_b[SY * SX],
                   uniform int n)
{

    foreach (idx = 0 ... SY * SX) {
        int y = idx / SY;
        int x = idx % SX;
        Complex z, w;
        z.x = x * (10.0 / SX) - 5.0;
        z.y = -(y * (10.0 / SY) - 5.0);

        w = poly(z, n);

        double f = 1.0;
        while (f > TOLERANCE && distC(w) > TOLERANCE) {
            f *= 0.95;
            w = poly(z, n);
            z = z - w / dpoly(z, n);
        }

        z = z - w / dpoly(z, n);
        for (uniform int k = 0; k < 10; ++k) {
            Complex t = poly(z, n);
            z = z - t / dpoly(z, n);
        }

        Complex t = z * z;
        t.x *= f;
        t.y *= f;
        double r = distC(z);
        z.x = t.x / r;
        z.y = t.y / r;

        gr_r[idx] = 0.5 * f + 0.24 * z.x - (SQ3 * 0.24) * z.y;
        gr_g[idx] = 0.5 * f + 0.24 * z.x + (SQ3 * 0.24) * z.y;
        gr_b[idx] = 0.5 * f - 0.48 * z.x;
    }
}
