"""Exact identities for the new coordinates and finite checks on odd jets."""
from functools import lru_cache
import sympy as s

if not __debug__:
    raise RuntimeError("Run without optimization")


def check_ruled():
    a, b, l, r, x, y, v = s.symbols("a b l r x y v")
    n = r**2 - r + 1
    d = r**3 + r**2 + r + 2
    t = r**2 * (r-1)**2 + 3 - 2*r
    p = (a+l)**2 * (2-a)/a
    q = (a-l)**2 * (1-a**2)/a**2
    u = 2*(1-l) - x - 2*l**2/y
    w = 2*l - x + 2*l/y - l**2*x/y**2
    det = s.Matrix([u,w]).jacobian([x,y]).det()
    sol = {l:n/d, x:2*(r**2+r+1)/d, y:n/(r*d)}
    h = v**3 + 7*v**2 + 3*v + 5
    checks = [
        (p-p.subs(a,b))/(a-b) - u.subs({x:a+b, y:a*b}),
        (q-q.subs(a,b))/(a-b) - w.subs({x:a+b, y:a*b}),
        u.subs(sol), w.subs(sol), det.subs(sol)-2*r**2*t/n,
        s.diff(n/d,r) + t/d**2,
        (y-l*x+l**2).subs(sol)-2*(1-r**2)*n/(r*d**2),
        (x**2-4*y).subs(sol)-8*(1+r**2)*(r**2+r-1)/(r*d**2),
        (1-x+y).subs(sol)-(1-r)**2*(r**2+r+1)/(r*d),
        s.diff(p,a)-2*(a+l)*(a-a**2-l)/a**2,
        s.diff(q,a)-2*(a-l)*(l-a**3)/a**3,
        sol[l].subs(r,(1-v)/(1+v))-(1+v)*(1+3*v**2)/h,
        sol[x].subs(r,(1-v)/(1+v))-2*(1+v)*(3+v**2)/h,
        sol[y].subs(r,(1-v)/(1+v))-(1+v)**2*(1+3*v**2)/((1-v)*h),
    ]
    for index, expr in enumerate(checks):
        assert s.cancel(expr) == 0, (index, s.factor(expr))
    print(f"PASS Ruled: {len(checks)} rational identities")


def check_quintic():
    x, y, v, a, b = s.symbols("x y v a b")
    h = s.Function("H")(x, v)
    g = x*y**2+y**4+y**5*h.subs(v,y**2)
    c, u, w = (expr.subs(v,y**2) for expr in (h, h.diff(x), h.diff(v)))
    ell = 2*x+4*y**2+y**3*(5*c+2*y**2*w)
    t2 = y**2*(1+y*(5*c+2*y**2*w)/4)
    unit = 1+y**3*u
    X = -2*y**2-s.Rational(5,2)*y**3
    Z = -y**4-s.Rational(3,2)*y**5
    base = x*y**2+y**4+y**5
    trace = s.expand((a*y+b*x*y).subs(x,X))
    checks = [
        g.diff(y)-y*ell,
        g.diff(x)-y**2*unit,
        base.diff(y)-2*y*(x-X),
        base.subs(x,X)-Z,
        y**4+3*X*y**2-5*Z,
        y**5-2*X*y**2+4*Z,
        g-y**2*ell/2+y**4+3*y**5*c/2+y**7*w,
        -y**2-3*y**3*c/2-y**5*w+t2*unit-y**3*(-c/4-y**2*w/2+t2*u),
        trace.coeff(y,1)-a,
        trace.coeff(y,3)+2*b,
        (a*y**2+b*Z).expand().coeff(y,3),
    ]
    for index, expr in enumerate(checks):
        assert s.expand(expr) == 0, (index, expr)
    print(f"PASS Stokes: {len(checks)} quintic identities")


def check_odd(k):
    x, y = s.symbols("x y")
    m = 2*k+1

    @lru_cache(None)
    def reduce_term(i,j):
        if 2*i+j > m:
            return 0
        if j < 3:
            return x**i*y**j
        return -s.Rational(1,2)*reduce_term(i+1,j-2)-s.Rational(m,4)*reduce_term(i,j+m-4)

    pivot = reduce_term(1,2)+reduce_term(0,4)+reduce_term(0,m)
    assert s.expand(pivot).coeff(y,1) == s.Rational(4-m,4)*(-x/2)**k
    assert s.expand(reduce_term(k-2,5)).coeff(y,1) == x**k/4
    full = [(-2*y**2)**j*y for j in range(k)]
    restricted = [(-2*y**2)**j*y**5 for j in range(k-2)]
    assert restricted == [term/4 for term in full[2:]]


if __name__ == "__main__":
    check_ruled()
    check_quintic()
    for k in range(2, 21):
        check_odd(k)
    print("PASS Stokes: weighted jets for odd degrees 5 through 41")
