# Marked smooth versality at the selected odd Stokes germ

**Proved.** For $f_1(x,y)=(x,g(x,y))$, where
$g=xy^2+y^4+y^5$, the extended smooth $\mathcal A$-normal space
has basis $[(0,y)],[(0,y^3)]$. The family
$$
 F_{a,b}(x,y)=(x,g(x,y)+a y+b y^3)
$$
is marked smooth $\mathcal A$-versal with moving sections. Two parameters
are necessary in the unrestricted category.

**Proved.** In the class of Section 7 of [the proof note](../../papers/legacy-geometry/stokes-caustic/notes/EXCEPTIONAL_GERM.md), every
jointly smooth family with special coefficient $H(x,v,0)\equiv1$ is
marked equivalent to the constant family $f_1$. The minimal parameter
count in this class is zero. Every allowed infinitesimal direction vanishes
in the unrestricted normal space, so no family in this class is unrestricted
versal. The two polynomial directions above change the fixed four-jet.

## Smooth division used below

Use the Malgrange–Mather smooth division theorem in one distinguished
variable. If $D(u,t)$ is smooth and $D(0,t)$ has finite order $d$,
each smooth germ $Q(u,t)$ has the form
$$
 Q=D L+\sum_{j=0}^{d-1} c_j(u)t^j
$$
with smooth germs $L,c_j$. All remaining variables are included in $u$.
This is the classical input for smooth division with parameters. See
J. N. Mather, [*Stability of $C^\infty$ mappings I. The division theorem*](https://annals.math.princeton.edu/1968/87-1/p05),
Ann. of Math. (2) **87** (1968), 89–104.

One consequence used here is that an even smooth germ in $t$, with any
smooth parameters $r$, is a smooth function of $(t^2,r)$. Apply division
to the germ with an extra variable $v$ and divisor $t^2-v$. Substitute
$v=t^2$ and take the even part. Taking the odd part gives $t$ times
a smooth function of $(t^2,r)$. In both cases the coefficient is a germ
on an open neighborhood of $v=0$.

## Extended tangent quotient

Write $E$ for the ring of smooth real germs in $(x,y)$. The linear
map $(a,b)\mapsto b-y^2 a$ eliminates the horizontal source velocity.
Its kernel consists of the vectors $df_1(a,0)$. The remaining source
image is the ideal $(g_y)$, and the scalar target image is
$B(x,g)-y^2 A(x,g)$. Here $A,B$ range over smooth target germs.

Put
$$
 X(y)=-2y^2-\tfrac52 y^3,\qquad Z(y)=-y^4-\tfrac32 y^5.
$$
Then $g_y=2y(x-X(y))$ and $g(X(y),y)=Z(y)$. A scalar germ that
vanishes on $y=0$ and $x=X(y)$ is in $(g_y)$. Divide first by
$y$ using Hadamard's lemma. The quotient vanishes on $x=X(y)$ for
$y\ne0$, and by continuity also at $y=0$. Divide by $x-X(y)$
in the smooth coordinates $(x-X(y),y)$.

Given a scalar representative $q$, subtract the target term $q(x,0)$.
Its remaining trace is
$$
 r(y)=q(X(y),y)-q(X(y),0).
$$
Every germ divisible by $y$ occurs as such a trace. For a scalar target
vector, the trace is $Z B_1(X,Z)-y^2 A(X,Z)$, where
$B(x,z)-B(x,0)=z B_1(x,z)$. Hadamard's lemma gives
$A(X,Z)=A(0,0)+X A_1(X,Z)+Z A_2(X,Z)$. Thus every target trace is
$-A(0,0)y^2$ plus a smooth multiple of $y^4$.

For the converse, set
$t=y\sqrt{1+5y/4}$, a smooth coordinate with $X=-2t^2$.
In this coordinate every smooth germ in $y$ is
$c(X)+t d(X)$, by smooth division. The odd part of $y(t)$ is
$t e(X)$ with $e(0)=1$. Hence the same germs are spanned by
$1,y$ over the ring of functions of $X$. The exact identities
$$
 y^4=-3X y^2+5Z,\qquad y^5=2X y^2-4Z
$$
show that every smooth multiple of $y^4$ is a target trace using
$A=A(x)$ and $B(x,z)=zB_1(x)$. A constant $A$ gives the
$y^2$ term. The target traces therefore form exactly
$\mathbb R y^2+y^4 C^\infty(\mathbb R,0)$. The coefficients of $y$
and $y^3$ in the Taylor expansion of $r$ give the two quotient
coordinates. This calculation holds for flat germs as well.
The alternative direction $(0,xy)$ has trace
$X(y)y=-2y^3-\tfrac52y^4$, so its class is $-2[(0,y^3)]$.

The same calculation shows that the smaller scalar module
$$
 E\big/\big((g_y)+C^\infty(x)\cdot 1+
 C^\infty(x)\cdot g+C^\infty(x)\cdot g_x\big)
\tag{1}
$$
has that basis. Multiplication by $x^2$ kills (1), because on its
trace representatives it multiplies $r\in yC^\infty$ by $X^2$.
The necessary lower bound of two unrestricted parameters follows from the
chain rule applied to the inducing equivalences for $g+\epsilon y$
and $g+\epsilon y^3$. Marking makes the two coordinate changes the
identity at $\epsilon=0$, so their velocities enter the extended
tangent space computed above.

## Smooth induction for arbitrary marked unfoldings

Let an arbitrary jointly smooth unfolding have parameters $p\in\mathbb R^m$.
Use its first component as the first source coordinate, keeping $y$
and $p$ unchanged. The inverse function theorem with parameters gives
a change of coordinates that is the identity at $p=0$.
The resulting map is $(x,g+R(x,y,p))$ with $R(x,y,0)=0$.
By Hadamard's lemma write $R=\sum_i p_i R_i$. For
$r=(a,b,p)$ and $0\le s\le1$, set
$$
 w=g+a y+b y^3+s R,qquad W_s=(x,w).
$$

Fix $s_0\in[0,1]$ and use parameters $u=(r,s-s_0)$ for germs at
$(x,y,u)=0$. Let $S=C^\infty(x,u)$ and let $M$ be the quotient
of $C^\infty(x,y,u)$ by $(w_y)$ and the $S$-span of
$1,w,w_x$. It is an $S$-module. Since $w_y$ has order three
in $y$ at $x=u=0$, smooth division generates $M$ over $S$
by the images of $1,y,y^2$. Reduction by the parameter ideal
$(u)$ gives (1). This follows from restriction to $u=0$ and
Hadamard's lemma for its kernel.

Let $m$ be the column of these three generators. Since $x^2$
kills the special quotient, $(x^2 I-D)m=0$ for a matrix $D$
with entries in $(u)S$. The adjugate identity gives a scalar
annihilator $\det(x^2 I-D)$ for $M$. At $u=0$ it equals
$x^6$. A second application of smooth division, this time in $x$,
makes $M$ finite over $C^\infty(u)$. Nakayama's lemma over that
local ring now gives generators $y,y^3$ for $M$ over
$C^\infty(u)$. This step ensures that the coefficients of those
directions depend on the parameters alone.

Apply this spanning result to each $R_i$, then multiply the resulting
identities by $p_i$ and sum. This gives
$$
 \partial_s w=w_y C+B_0+w B_1+w_x A+\nu_a y+\nu_b y^3.
\tag{2}
$$
Here $C$ depends on $(x,y,r,s)$. The functions $B_0,B_1,A$
depend on $(x,r,s)$, and $\nu_a,\nu_b$ depend on $(r,s)$.
All vanish at $p=0$. Take a finite cover of the homotopy interval
by neighborhoods of the local identities and a partition of unity in
$s$. Their weighted sum gives (2) on a common neighborhood over the
whole interval. Multiplication by weights that depend only on $s$
preserves the indicated dependence of the coefficients.

Let $\mathcal W_s(x,y,r)=(W_s(x,y,r),r)$.
The source and target fields on these total spaces are
$$
 \Xi_s=(A,C,\nu_a,\nu_b,0),\qquad
 \eta_s=(-A,B_0+zB_1,-\nu_a,-\nu_b,0).
$$
Equation (2) says $\partial_s\mathcal W_s
=d\mathcal W_s\,\Xi_s+\eta_s\circ\mathcal W_s$.
Integrate $-\Xi_s$ and $\eta_s$, giving flows $\Phi_s$ and
$\Psi_s$ starting from the identity. Both fields vanish at $p=0$
and the flows exist on a smaller common neighborhood for the compact
time interval. The chain rule and uniqueness of solutions give
$\mathcal W_s\circ\Phi_s=\Psi_s\circ\mathcal W_0$.
The flows cover the same parameter diffeomorphism $\chi_s$, given
by the field $(-\nu_a,-\nu_b,0)$ on $r$.
Choose initial parameters $(a(p),b(p),p)=\chi_1^{-1}(0,0,p)$.
On these slices the identity induces the given unfolding from
$F_{a(p),b(p)}$ by jointly smooth source and target diffeomorphisms.
Both changes are the identity on the special fiber, and $a(0)=b(0)=0$.

## Triviality in the fixed-even-part class

Let $H=1+\sum_i p_i K_i$ and take $H_s=1+s\sum_i p_i K_i$.
Write $h=xy^2+y^4+y^5 H_s(x,y^2,p)$. On a neighborhood of
the parameter interval, $h_y=y L$ where
$$
 L=2x+4y^2+y^3(5H_s+2y^2 H_{s,v}).
$$
The equation $L=0$ solves for $x=X(y,p,s)$ by the implicit
function theorem because $L_x(0,0,p,s)=2$. Shrink the
neighborhood so that $L/(x-X)$ extends to a smooth unit by
Hadamard's lemma. Thus a smooth germ vanishing on both critical
branches is divisible by $h_y$, by the same two divisions as above.

In the rest of this calculation $H_s$ and its partials are evaluated
along $(X,y^2,p)$. The branch value $Z=h(X,y,p,s)$, the normalized
first coordinate $t$, and the horizontal derivative satisfy
$$
 \begin{aligned}
 X&=-2y^2-\tfrac12y^3(5H_s+2y^2H_{s,v})=-2t^2,\\
 t&=y\sqrt{1+\tfrac y4(5H_s+2y^2H_{s,v})},\\
 Z&=-y^4-\tfrac32y^5H_s-y^7H_{s,v},\\
 h_x(X,y)&=y^2 U,\\
 U&=1+y^3H_{s,x}.
 \end{aligned}
$$
The ratio $P=Z/(y^2 U)$ extends smoothly across $y=0$.
An exact identity gives
$$
 P+t^2=\frac{y^3}{U}
 \left(-\tfrac14 H_s-\tfrac12 y^2 H_{s,v}+t^2 H_{s,x}\right).
\tag{3}
$$
The coordinate $t$ has derivative one in $y$ at zero.
By (3), the odd part of $P$ in $t$ has the form $t^3 J(t^2,p,s)$
with $J(0,p,s)=-H_s(0,0,p)/4$. Smooth division gives the quotient
coefficient, and $J$ is a unit near the special fiber.

For each $K_i$, the branch trace of $y^5 K_i$ divided by
$h_x(X,y)$ is the smooth germ $D_i=y^3 K_i(X,y^2,p)/U$.
Its odd part is $t^3 J_i(t^2,p,s)$. Choose
$B_i(x,p,s)=(J_i/J)(-x/2,p,s)$.
The difference $D_i-P B_i(X,p,s)$ is even in $t$, so it equals
$A_i(X,p,s)$ for a smooth germ $A_i$. Multiplication by
$h_x(X,y)$ gives the trace identity
$$
 y^5 K_i(X,y^2,p)=h_x(X,y)A_i(X,p,s)+Z B_i(X,p,s).
$$
Both sides also vanish on $y=0$ when written as
$y^5 K_i(x,y^2,p)$ and $h_x A_i+h B_i$.
Their difference is therefore $h_y C_i$ for a jointly smooth
germ $C_i$. Multiplying the identities by $p_i$ and summing
gives $\partial_s h=h_y C+h_x A+h B_1$ with coefficients zero at
$p=0$. Use a partition of unity in $s$ as in (2) if the
local divisions use different neighborhoods along the interval.
The same two flows, now with zero parameter velocity, give the marked
equivalence to $f_1$. The construction uses the nonzero odd coefficient
through $J$ and applies near $H\equiv1$.

## A check against the general versality criterion

[Kabata, §2.4, Definitions 2.12–2.14 and Theorem 2.15](https://eprints.lib.hokudai.ac.jp/dspace/bitstream/2115/65334/1/Yutaro_Kabata.pdf#page=14)
uses smooth changes that unfold the identity. The tangent calculation also
gives the unrestricted result directly by that criterion. The restricted
zero-parameter conclusion uses the separate construction above.

## Replay and evidence

- Written proof above gives both smooth induction statements. The classical
  smooth division theorem is an external input.
- `companions/lean/stokes-caustic-v5/StokesV5/OddVersality.lean`
  certifies the derivative and critical trace identities, the two exact
  tangent generators, their jet obstruction and the identity in (3).
- The existing `verify_restricted_symmetry_breaking.py` checks the
  previous even-base certificates. Eleven exact SymPy checks passed for
  the new derivatives, critical values, trace generators, jets and (3).
- The pinned baseline verifier passed its 268-theorem build, smoke test,
  axiom audit and proof-hole scan. All ten new certificates passed with
  warnings treated as errors. Replay from `companions/lean/stokes-caustic-v5`
  with `lake env lean -j1 -DwarningAsError=true StokesV5/OddVersality.lean`.
