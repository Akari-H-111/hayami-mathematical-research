# A shorter converse and analytic cross-cap charts

The source is `papers/legacy-geometry/orthogonal-circle-ruled-surface/notes/SELF_INTERSECTION.md:31–117,246–379`. Use its notation for $S,I_\varepsilon,h,L,x,y,\Delta$. The zero second coordinate gives the symmetry segment and the seam. They meet at $(0,1)$ in the source. Elsewhere the sign of the second coordinate fixes the half. Reflect to the positive half.

## A converse without the squared eliminant

Let $a=1-\cos t>0$, $l=1-S_1$, so $u=(a-l)/(2a)$. Equal $a$ already fixes the label. For distinct offsets $a,b$, one must have $l>0$. Otherwise $u$ is positive and nonincreasing in $a$, and $S_3=u\sqrt{1-a^2}$ strictly decreases. Set
$$P=4S_2^2=(a+l)^2(2-a)/a,\qquad Q=4S_3^2=(a-l)^2(1-a^2)/a^2.$$
Here $Q$ denotes the squared component, distinct from the endpoint chart coordinate. Both original signs are fixed on this half. With $x=a+b$, $y=ab$, $r=l/y$, the differences at $a,b$ divided by $a-b$ are
$$A=2(1-l)-x-2l^2/y,\qquad B=2l-x+2l/y-l^2 x/y^2.$$
Solving $A=B=0$ gives, with $D=r^3+r^2+r+2$ and $N=r^2-r+1$,
$$l=N/D,\qquad x=2(r^2+r+1)/D,\qquad y=N/(rD).$$
All denominators are positive. The physical and reality tests are
$$ (a-l)(b-l)=\frac{2(1-r^2)N}{rD^2},\qquad (a-b)^2=\frac{8(r^2+1)(r^2+r-1)}{rD^2}.$$
Thus $\alpha=(\sqrt5-1)/2<r\le1$. With $v=(1-r)/(1+r)$ these are exactly the source formulas on $0\le v<\sqrt5-2$. The endpoint $r=1$ gives $a,b=1,1/5$ in either order. Conversely both roots lie in $(0,1]$ since $x<2$ and $1-x+y=(1-r)^2(r^2+r+1)/(rD)$. They are both at least $l$ since $x-2l=4r/D>0$. The same divided differences therefore give equality with the correct signs. Finally
$$l'(r)=-T/D^2,\qquad T=r^2(r-1)^2+3-2r>0.$$
The first image coordinate recovers $r$ even at the coalescent value. This proves the two-label bound and the singleton at $r=\alpha$. The quotient of the compact rectangle by these fibers maps continuously and bijectively to the image. The image is Hausdorff, hence the map is a homeomorphism. The squared eliminant on its own loses a sign. The inequalities above keep it.

## Arcs, endpoints and tangent planes

Use $c=\sqrt5-2$, $v=c-s^2$, $|s|\le\sqrt c$. Since $1-4v-v^2=s^2(v+c+4)$, set
$$a(s)=\frac{x(v)+s\sqrt{16(1+v)^3(1+v^2)(v+c+4)/((1-v)h(v)^2)}}2.$$
Take $t=\varepsilon\arccos(1-a)$ and $u=(a-L)/(2a)$. The image $I_\varepsilon(v)$ determines $|s|$ and $a$ distinguishes the two signs. Compactness gives an embedding once continuity holds. At zero $a'(0)>0$. Away from zero the derivative of $1-L(c-s^2)$ is $2sL'(v)\ne0$, which proves immersion in any valid smooth source chart. At zero the first image coordinate has quadratic coefficient $L'(c)>0$. The involution is $s\mapsto-s$. This parameter avoids the Bernstein calculations in §6.

- At $s=+\sqrt c$, $u=2/5$. The signed extension of the completed coordinate is $I_3(v)/u$, with derivative $\sqrt6$ in $v$ at zero. On the physical side it equals $\sqrt{1-a^2}$. Taking a two-sided nonnegative square root directly would introduce an absolute value.
- At $s=-\sqrt c$, $a=1/5$ and $u=0$. Here $du/dv=1$ and $da/dv=12/25$ at zero. Both endpoints are transverse to their respective source edges.
- For $0<v<c$ the target chart $(l,P,Q)$ is nonsingular. At fixed $l$ the determinant of $\partial(A,B)/\partial(x,y)$ is $2r^2 T/N>0$ on the family. Undoing the divided differences and the sum and product multiplies this determinant by $(a-b)^3$. Thus the two tangent vectors at fixed $l$ span the plane $dl=0$. Each sheet also has a direction with $dl\ne0$, so the tangent planes are transverse.
- At $v=0$ use the original target. On the positive edge the two tangent vectors are $(0,0,2/5),(2,-1,0)$. The base tangent $(-3/5,4/5,0)$ completes a basis. Reflection gives the other crossing.
- On the seam with $0<a<1$, write $q=\sqrt{1-a^2}$. The common tangent $(1,0,-a/q)$ and the two ruling directions $(2a,\pm\sin |t|,q)$ span three dimensions since $q+2a^2/q>0$. At $a=1$ take $(0,0,1)$ and $(2,\pm1,0)$ in the completed charts. Thus every distinct-label crossing is transverse in the smooth extensions.

## Analytic charts at the coalescence

At $(l,a)=(\alpha^3,\alpha)$ the source coordinates $(l,a)$ and target coordinates $(l,P,Q)$ are analytic charts. Directly,
$$P_a=2(a+l)(a-a^2-l)/a^2,\qquad Q_a=2(a-l)(l-a^3)/a^3.$$
Both vanish. Their gradients are independent because $3\alpha^2-(1-2\alpha)\ne0$, and $P_{aa}<0$. Solve $P_a=0$ for $a=a_0(l)$. Factor $P_0(l)-P=(a-a_0(l))^2 U$, where $P_0=P(l,a_0(l))$ and $U>0$ is analytic. Put $w=(a-a_0)\sqrt U$. Split the convergent series $Q=E(l,w^2)+wO(l,w^2)$. Then $O=0$ at the point and $O_l\ne0$ there, since $O(l,0)=Q_a(l,a_0(l))/\sqrt{U(l,a_0(l))}$ has a simple zero by gradient independence. With $b_0=P_0(l)-P$, use
$$ (O(l,w^2),w)\quad\text{and}\quad(O(l,b_0),b_0,Q-E(l,b_0)) $$
as source and target charts. Both are invertible by the inverse function theorem. They give $(X,Y)\mapsto(X,Y^2,XY)$ on a full neighborhood. This supplies the charts at both interior labels. The Whitney recognition result already appears in the Bicomplex application, paper 2 lines 734–744.
