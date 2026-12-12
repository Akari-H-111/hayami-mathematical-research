# The arclength metric and the leading Weyl term at Whitney cross-caps

These written arguments use the setting and notation of
[Paper 2](../../papers/legacy-geometry/bicomplex-signal-manifolds/successor/Pseudo_Laplacians_Whitney_Cross_Caps.tex).
They address two questions in its final section. The proofs use the paper's
adapted form, arclength lemma and counting corollary. They also use the
classical Weyl law on regular domains. The operator and cutoff files in the
Lean companion cover separate steps.

## The logarithmic term

Write the adapted map as $(x,h(x,y))$, with $Dh(0)=0$ and
$h_y=xv+2yw+O(x^2+y^2)$. Set
$$
 e=w/|w|,\quad v_\perp=v-(v\cdot e)e,\qquad d=|v_\perp|^2/(2|w|)>0.
$$
Use the paper's coordinates $(x,V)$, with $V=\int_0^y|h_y(x,s)|\,ds$
and $\rho=|(x,V)|$. In this chart the mixed entry satisfies
$$
 G_{12}=-\operatorname{sgn}(y)\,d\,x\log^+(|y|/|x|)+O(\rho),
 \qquad G_{11}=1+O(\rho),\qquad G_{22}=1 .
$$
Here $\log^+(t)=\max(0,\log t)$ for positive $t$. Set the logarithmic
term to zero on either axis. This coefficient refers to the chosen chart.

**Proof.** Put $n(x,s)=h_y(x,s)/|h_y(x,s)|$ off the origin.
The arclength lemma gives $\rho\asymp |x|+y^2$ and
$G_{12}=h_x(x,y)\cdot n(x,y)-V_x$.
Fix a sufficiently large constant $K$. When $|s|\ge K|x|$ and
$s\ne0$, expand the normalization map at $\operatorname{sgn}(s)e$
after dividing by $2|w||s|$. Its derivative is orthogonal projection
onto the line perpendicular to $e$. The uniform expansion is
$$
 n(x,s)=\operatorname{sgn}(s)e+
          \frac{xv_\perp}{2|w||s|}+O(|s|+x^2/s^2).
$$
Consequently $h_x(x,y)\cdot n(x,y)=|y|v\cdot e+O(\rho)$,
since $h_x=yv+O(|x|+y^2)$. For $|y|<K|x|$ the same estimate follows
from boundedness of $n$.

In $V_x=\int_0^y n(x,s)\cdot h_{xy}(x,s)\,ds$, the short interval
$|s|\le K|x|$ contributes $O(|x|)$. On the rest, use
$h_{xy}=v+O(|x|+|s|)$. The integrated error is $O(y^2+|x|)$,
since the integral of $x^2/s^2$ starts at $K|x|$.
The first term integrates to $|y|e\cdot v+O(|x|)$. The next gives
$\operatorname{sgn}(y)dx\log^+(|y|/|x|)+O(|x|)$.
Subtraction proves the formula. On the axis $x=0$ the same integral
uses $n(0,s)=\operatorname{sgn}(s)e+O(|s|)$ directly.
The diagonal estimates follow from the paper's formula for $G$.

It follows that $G-I=O(\rho\log(1/\rho))$, since $|x|\le\rho$,
$|y|\le C\sqrt\rho$, and $t\log(1/t)$ increases near zero.
On $x=y^2$ the mixed term has magnitude comparable to
$\rho\log(1/\rho)$. Thus the order is sharp for each full germ.
At boundary points the upper bound restricts to the sector. The sharpness
argument is for the extension and requires an admissible path in the sector
to give a corresponding lower bound there.

## Counting eigenvalues on the source

In either regime (D) or (N) of Paper 2, the Friedrichs operator and every
self-adjoint extension of the paper's fixed-boundary point restriction satisfy
$$
 N_H(\lambda)=\frac{\operatorname{Area}_g(\Sigma)}{4\pi}\lambda+o(\lambda).
$$
Area counts sheets on the source. In case (D) the outer boundary carries
the Dirichlet condition throughout.

**Proof.** We use the regular Dirichlet Weyl law on compact smooth domains,
for instance [Bandara, Nursultanov and Rowlett, Corollary 1.2](https://arxiv.org/pdf/1811.08217#page=5).
The smooth interior away from the finite exceptional set exhausts the
area. Extend functions on smooth relatively compact interior subdomains
by zero. The variational principle and exhaustion give the lower limit.

For the upper limit fix a small radius $r>0$. Around each exceptional
point use a disjoint arclength disk of radius $2r$, in the extended
surface at a boundary point. Choose a smooth partition with sum of squares
one, one cutoff per disk and a regular remainder. Each disk cutoff is one
near its center and supported inside the disk. Such cutoffs exist in the
original smooth structure because the coordinates are homeomorphisms.
For instance normalize a nonnegative partition by its Euclidean norm.
For this fixed $r$, all derivatives of the cutoffs are supported away
from the exceptional points, so $\sum |d\chi_j|_g^2\le C_r$.

On the paper's form core, send $u$ to the direct sum of the
$\chi_j u$. In each disk use zero extension across the outer boundary.
The image lies in the Dirichlet form domain of the full disk with metric
$G$. Indeed core functions vanish near the missing points and any
Dirichlet boundary, and the chart is a $C^1$ diffeomorphism elsewhere.
Uniform ellipticity gives the usual Sobolev norm there. This argument
requires no regularity of the sector after the coordinate change.

The regular remainder has compact support away from the exceptional set.
Enclose that support in a smooth regular domain of area at most
$\operatorname{Area}_g(\Sigma)+\epsilon$. For a boundary surface,
extend the regular metric through the boundary in local charts and patch
the extensions by a partition of unity. A thin outer collar has arbitrarily
small area since the piecewise smooth boundary has area zero. Smooth
intermediate domains exist by taking a regular level of a smooth cutoff
inside this neighborhood. Use zero extension again. In the closed case
one may use any smooth enclosure away from the exceptional points.

This direct sum map is an isometry in the mass norm. The product rule
and $\sum\chi_j d\chi_j=0$ give
$$
 \sum q_j(\chi_j u) = q(u)+\int |u|^2 \sum |d\chi_j|_g^2\,dA_g
 \le q(u)+C_r\|u\|^2.
$$
The map extends by completion. By min–max the total count at
$\lambda$ is at most the sum of the local counts at $\lambda+C_r$.
The arclength lemma gives uniform comparison of each disk's energy and
mass with Euclidean ones, independent of $r$. Its count is bounded by
the Euclidean Dirichlet count at $C(\lambda+C_r)$. Hence each disk
contributes at most $O(r^2)$ to the upper limit after division by
$\lambda$. Apply the regular Weyl law to the remainder, then send
$\epsilon,r$ to zero. This proves the limit for $H_F$.
Paper 2's counting corollary bounds the difference for the other
extensions by the number of interior points. This proves the same limit.

The argument gives no heat-trace correction or remainder rate. The
compact-core operator with a free outer boundary has a different
extension problem.

## Additional estimates

In the same chart put $a=|x|$, $b=|y|$, $L=|V|$,
$\sigma=\operatorname{sgn}y$ and $J=\log^+(b/a)$, with zero
products on the axes. Then
$$
 \rho^2-\rho_e^2=dLx^2J+O(\rho^3).
$$
The coefficient $d$ is unchanged by adapted coordinate changes
$y=\psi(x,Y)$ with the same longitudinal coordinate. At the origin
$w'=\psi_Y^2 w$ and $v'=\psi_Y(v+2\psi_x w)$.
An orthogonal normal frame change or a reversal of $x$ also preserves it.

**Radii proof.** Integrate $|h_y(x,\sigma t)|-\sigma e\cdot h_y(x,\sigma t)$ from 0 to $b$. The initial interval up to $Ka$ contributes $O(a^2)$, as does $h(x,0)$. For $t\ge Ka$ the integrand equals
$$\frac{|(h_y)_\perp|^2}{|h_y|+\sigma e\cdot h_y}
=\frac{|v_\perp|^2 x^2}{4|w|t}+O(at+t^3+a^3/t^2+a^2).$$
Indeed the numerator is $|v_\perp|^2x^2+O(at^2+t^4)$ and the denominator is $4|w|t+O(a+t^2)$, bounded below by a positive multiple of $t$. The integrated error is $O(\rho^2)$. Therefore
$$L-e\cdot h=(d/2)x^2J+O(\rho^2).$$
Also $|h_\perp|=O(a^2+ab+b^3)=O(\rho^{3/2})$. Expand $L^2-|h|^2$ about $e\cdot h=L$. The square of the preceding difference is $O(\rho^4\log^2(1/\rho))=O(\rho^3)$, giving the claimed formula.

Uniformly $aJ=O(\rho\log(1/\rho))$ since $a\le\rho$ and $b<1$. Hence $G-I$ and $\rho_e/\rho-1$ are both $O(\rho\log(1/\rho))$. On $x=y^2$, $L\sim|w|y^2$ and $J=\log(1/|y|)$. Both leading terms survive since $v,w$ are independent. The standard germ has $d=1/2$.

## Smooth source cutoffs

The paper establishes that the arclength map is $C^1$ away from zero. To get smooth source cutoffs directly, take $r=(x^2+y^4)^{1/2}$ in the adapted chart. The inverse metric bounds give
$$|dr|_g^2\le C(|r_x|^2+|r_y|^2/(x^2+y^2))\le 5C$$
since $|r_x|\le1$ and $|r_y|\le2|y|$. The ball $r\le t$ lies in $|x|\le t$, $|y|\le\sqrt t$, where the area density is $O(\sqrt t)$. Its area is $O(t^2)$.

Choose a smooth $0\le\chi\le1$ equal to one up to 1 and zero from 2 onward. For large $N$, extend this average by zero outside the chart.
$$\phi_N=N^{-1}\sum_{j=N}^{2N-1}\chi(2^j r).$$
Every summand is constant near the origin. Its energy is $O(4^j)O(4^{-j})=O(1)$, and the derivative annuli have disjoint interiors. Thus $q(\phi_N)=O(1/N)$ and $\|\phi_N\|_2^2=O(4^{-N})$. For a smooth source function $u$, the term $u\,d\phi_N$ tends to zero in norm. The term $\phi_N\,du$ does too, by integrability of the energy density $O((x^2+y^2)^{-1/2})$ and shrinking support. This proves the claimed density by localizing at the finitely many interior points. An $L^2$ estimate on shrinking bumps alone would leave the energy term open.
