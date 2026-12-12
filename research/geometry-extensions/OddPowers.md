# Minimal smooth unfoldings for odd monomials

The source is `papers/legacy-geometry/stokes-caustic/notes/EXCEPTIONAL_GERM.md:366–383,451–458`.
Use finite-dimensional smooth parameters, moving sections and changes of coordinates that are the identity over parameter zero. In the restricted problem the germs have the prescribed form. The equivalences may leave that form.

For an integer $k\ge2$, put $m=2k+1$ and $h=xy^2+y^4+y^m$. Add the following terms to the second component of $(x,h)$.

| Class | Independent directions | Indices |
|---|---|---|
| Full | $x^j y$ | $0\le j<k$ |
| Restricted, $H(x,v,0)=v^{k-2}$ | $x^j y^5$ | $0\le j<k-2$ |

**Lower bounds.** Send a variation $(a,b)$ to the odd Taylor terms below degree $m$ of $(b-y^2a)(-2y^2,y)$. Source terms reduce to $m y^{m-1}\xi_2(-2y^2,y)$, whose first possible odd degree is $m$. Target fields see $(-2y^2,-y^4+y^m)$, even modulo $y^m$. The listed traces are $(-2)^j y^{2j+1}$ and $(-2)^j y^{2j+5}$ respectively. Differentiating a marked inducing equivalence gives the lower bounds. At $m=5$ the two full coordinates are $[y]b$ and $[y^3]b-2[xy]b$.

**Upper bounds.** Use the external Malgrange–Mather smooth division theorem in one variable with smooth auxiliary parameters as stated in [the quintic proof](Quintic.md), “Smooth division used below.” If the divisor has order $d$ on the central line, a remainder of degree below $d$ exists with smooth coefficients. No uniqueness of smooth remainders is needed.

1. Use the first component of the unfolding as a source coordinate, keeping the second source coordinate fixed. This is invertible by the inverse function theorem and equals the identity at $p=0$. Write the second as $h+R$, with $R=\sum p_i R_i$ by Hadamard's lemma. In the restricted case take each $R_i=y^5 B_i(x,y^2,p)$. Put $g=h+\sum a_j d_j+tR$ for the displayed directions $d_j$, $0\le t\le1$.
2. Work near $a=p=0$ and any $t_0$. Divide $g_x,g,R_i$ by $g_y$ in $y$ with parameters $(x,a,p,t)$. Its central order is three. In the remainders with rows $1,y,y^2$, eliminate the constant and quadratic rows using $1,g_x$. The quadratic entry for $g_x$ is 1 at the center. Write $P(f)$ for the surviving coefficient of $y$, so
   $$f=g_y C+U(x)+A(x)g_x+yP(f)(x).$$
   Parameters are suppressed. Use chosen decompositions and their linear combinations over smooth functions of $x$ and the parameters.
3. At $a=p=0$, the coefficient $P(g)$ has leading term
   $$\frac{4-m}{4}(-x/2)^k.$$
   Indeed $4h=yh_y+2xh_x+(4-m)y^m$. In weights $(2,1)$ for $(x,y)$ the initial divisor is $4y^3+2xy$. At weight $m$ the remainder of $y^m$ is $(-x/2)^k y$. The higher term $my^{m-1}$ in $h_y$ has weight above three. Comparing homogeneous components successively gives these jets for every choice of smooth division, since ordinary polynomial division by $4y^3+2xy$ has unique remainder at each weight.
4. In the full class divide $P(R_i)$ by $P(g)$ in $x$. The remainder has degree below $k$, with coefficients depending just on $(a,p,t)$. This eliminates every term except the stated directions, modulo $g_y C+U+A g_x+B g$. At the central fiber this also proves the exact full extended tangent dimension, since those four terms all come from source and target fields.
5. In the restricted class, for every nearby parameter, $g_x=y^2+O(y^5)$ and $g_y$ has the same weighted initial divisor. Thus $P(y^5 B_i)=x^2 B_i(0,0,p)/4+O(x^3)$ and $P(y^5)=x^2$ times a unit. Also $P(g)$ is divisible by $x^2$, by applying the same comparison to $4g-y g_y-2xg_x$, which is divisible by $y^5$. Hadamard division in $x$ is joint in the parameters. Divide $P(R_i)/P(y^5)$ by $P(g)/P(y^5)$ in $x$. The latter has central order $k-2$, hence is a unit for $k=2$. Multiplication back gives the restricted directions. This step avoids dividing by a parameter that could vanish.
6. The terms $U+A g_x+B g$ come from a horizontal source field $A$ together with a target field $(-A,U+Bz)$. Multiply the decompositions by $p_i$ and sum. Patch in $t$ with a finite partition of unity on the compact interval. On a smaller common neighborhood,
   $$g_t=g_y C+U+A g_x+B g+\nu\cdot g_a,$$
   where $U,A,B$ depend on $(x,a,p,t)$ and $\nu$ on $(a,p,t)$. Every coefficient vanishes at $p=0$. For $W_t=(x,g,a,p)$ integrate the source field $(-A,-C,-\nu,0)$ and target field $(-A,U+Bz,-\nu,0)$, where $z$ denotes the second target coordinate. The chain rule gives $W_t\Phi_t=\Psi_t W_0$. Smooth dependence and vanishing at $p=0$ give flows for the whole interval after shrinking. They cover the same parameter flow $\chi_t$. Start at $\chi_1^{-1}(0,p)$ to end at $(0,p)$. Both changes restrict to the identity at $p=0$.

**Cross-check.** The independent quintic calculation in [the quintic proof](Quintic.md) uses $y,y^3$. The trace sends $xy$ to $-2y^3$, so the bases agree up to scale. The order-two division above replaces the determinant of order six in that calculation. Neither argument extends through the even base by setting the leading odd coefficient to zero.
