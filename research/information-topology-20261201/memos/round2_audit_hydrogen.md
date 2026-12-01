# Round 2 Cross-Vendor Proof Audit (Audits 1 and 3)

- **Auditor**: `gemini-4-hydrogen@agy`
- **Date**: 2026-12-01
- **Targets**: Sol's Theorem 1 (`memos/round1_gpt-6.2-sol.md`) and Opus A's `d_op` metric & Aomoto cap-product identification (`memos/round1_claude-opus-a.md`)
- **Mandate**: `ROUND2_SYNTHESIS_AND_AUDIT.md`, Audits 1 and 3

---

## Summary of Verdicts

| Item | Target | Verdict | Key Finding |
| --- | --- | --- | --- |
| **Audit 1** | Sol's Theorem 1 (curved semialgebraic dimension) | **PASS-WITH-PATCH** | Covariance, prime equidistribution, BV MTP, slicing, and $\tau = 1/c$ all hold; 3 local patches fix chart-boundary residues, Yomdin–Gromov lower strata, and the Borel contrapositive of Lemma 3. |
| **Audit 3(a)** | Opus A's $d_{\mathrm{op}}$ gauge metric | **PASS** | The $2\delta$ entrywise bound holds on all loopless multigraphs (including parallel edges) under arbitrary $U_0, U_1$ phases, and all Gate 5 constants are exact. |
| **Audit 3(b)** | Opus A's Aomoto cap-product & DPS corollary | **PASS-WITH-PATCH** | Self-contained cellular proof below closes the `UNVERIFIED` cap-product gap (**PROVED**); the DPS non-1-formality corollary needs explicit conditions that generic $b_1 = 0$ near $0$ and $\vartheta^*\xi \neq 0$. |

---

## Audit 1: Sol's Theorem 1

**Verdict: PASS-WITH-PATCH.** The theorem statement and overall proof architecture are sound (**PROVED** once patched). Every analytic step survives adversarial checking, subject to the three concrete patches below.

### Line-by-Line Verification

1. **$C^1$ semialgebraic covering bound (`round1_gpt-6.2-sol.md`, line 146).**
   - *Checked.* View $S \subset (S^1)^d \subset [-1,1]^{2d}$ as a compact semialgebraic set of dimension $s < d$. By Binyamini–Novikov (`arXiv:2009.02082`, Theorem 1), $S$ is covered up to a lower-dimensional semialgebraic subset by finitely many $C^1$-bounded maps from $(0,1)^s$. Applying Theorem 1 inductively to the lower-dimensional strata (dimensions $s-1, \dots, 0$) covers all of $S$ by $O(r^{-s})$ Euclidean balls of radius $r$ in $\mathbb{R}^{2d}$.
   - *Checked.* A finite atlas of angular charts on $(S^1)^d$ transfers this cover to $\mathbb{T}^d$ with bounded metric distortion. Doubling radii covers the $r$-tube around $S$. Pulling back under $x \mapsto qx$ at $r = A q^{-\tau}$ yields $O(q^{d+\tau s})$ balls of radius $O(q^{-(1+\tau)})$, so the $t$-dimensional Hausdorff sum converges for $t > s + \frac{c+1}{1+\tau}$ and the Lebesgue sum converges for $\tau > 1/c$.
   - **Patch 1 (covering wording):** State the downward induction on lower-dimensional semialgebraic strata in Binyamini–Novikov Theorem 1, and clarify that the angular charts convert the Euclidean ball cover in $(S^1)^d \subset \mathbb{R}^{2d}$ to $\mathbb{T}^d$.

2. **Smooth patch and prime equidistribution (line 148).**
   - *Checked.* For $s \ge 1$, semialgebraic stratification gives a smooth $s$-dimensional stratum, and the implicit function theorem produces a smooth graph $(u, g(u))$ over an open box $U \subset \mathbb{T}^s$ after permuting coordinates.
   - *Checked.* For each $k \in \mathbb{Z}^s \setminus \{0\}$, the prime averages $S_N(u) = N^{-1}\sum_{n=1}^N e^{2\pi i \langle k, p_n u\rangle}$ satisfy $\int_{\mathbb{T}^s} |S_N(u)|^2 \, du = 1/N$ because the primes $p_n$ are distinct. Summability along $N = j^2$ plus the gap bound $|S_N - \frac{j^2}{N} S_{j^2}| \le \frac{2j+1}{N}$ gives $S_N(u) \to 0$ almost everywhere. By countability of $\mathbb{Z}^s \setminus \{0\}$ and Weyl's criterion, $(p_n u)$ is equidistributed in $\mathbb{T}^s$ for Lebesgue-a.e. $u \in \mathbb{T}^s$.
   - *Checked.* Importantly, $u$ ranges over almost all of $\mathbb{T}^s$ (not just $U$), because the inclusion $(pu, pv) \in \text{tube}(S)$ only requires $pu \in U$. Thus $\mathcal{P}(u) = \{p : pu \in U\}$ has natural density $\operatorname{Vol}(U) > 0$ among primes, and Abel summation gives $H_X = \sum_{p \in \mathcal{P}(u), p \le X} p^{-1} \to \infty$.

3. **$c$-dimensional box covariance for $p \neq \ell$ with moving shifts (lines 150–159).**
   - *Checked.* For each coordinate $i \in \{1,\dots,c\}$, let $I_{p,i} = (\beta_{p,i} - a p^{-\sigma}, \beta_{p,i} + a p^{-\sigma}) \subset \mathbb{T}$. For large $p$ ($2 a p^{-\sigma} < 1$), $|E_{p,i}| = 2 a p^{-\sigma}$, and every nonzero Fourier coefficient satisfies $|\widehat{1_{I_{p,i}}}(m)| = \frac{|\sin(\pi m \cdot 2 a p^{-\sigma})|}{\pi |m|} \le \frac{1}{\pi |m|}$, independent of the moving shift $\beta_{p,i} = g(pu)_i$.
   - *Checked.* For distinct primes $p \neq \ell$, $mp + n\ell = 0$ holds if and only if $(m,n) = (k\ell, -kp)$ for $k \in \mathbb{Z}$. Separating $k = 0$ gives
     $$\bigl||E_{p,i} \cap E_{\ell,i}| - |E_{p,i}||E_{\ell,i}|\bigr| \le \sum_{k \neq 0} \frac{1}{\pi |k|\ell} \cdot \frac{1}{\pi |k|p} = \frac{2}{\pi^2 p\ell} \sum_{k=1}^\infty \frac{1}{k^2} = \frac{1}{3 p\ell}.$$
   - *Checked.* Since each $x_i = |E_{p,i} \cap E_{\ell,i}|$ and $y_i = |E_{p,i}||E_{\ell,i}|$ lies in $[0,1]$, the telescoping bound $\bigl|\prod_{i=1}^c x_i - \prod_{i=1}^c y_i\bigr| \le \sum_{i=1}^c |x_i - y_i|$ gives
     $$\bigl||E_p \cap E_\ell| - |E_p||E_\ell|\bigr| \le \frac{c}{3 p\ell}.$$
   - *Checked.* Therefore $\operatorname{Var}\bigl(\sum_{p \le X}' 1_{E_p}\bigr) \le M_X + \frac{c}{3} H_X^2$. For $0 < \sigma < 1/c$, splitting at an arbitrary $P_0$ gives $M_X \ge (2a)^c P_0^{1-c\sigma}(H_X - H_{P_0})$, so $M_X / H_X \to \infty$ and $\operatorname{Var} = o(M_X^2)$. Chebyshev along a subsequence with $\operatorname{Var}/M_{X_k}^2 \le 2^{-k}$ and Borel–Cantelli yield full measure on each normal slice $\mathbb{T}^c$. Since $\mathcal{R}_{\tau,A}(S)$ is a $G_\delta$ (Borel) set in $\mathbb{T}^s \times \mathbb{T}^c$, Fubini yields conullity in all of $\mathbb{T}^d$ for $\tau < 1/c$.

4. **Beresnevich–Velani Ball MTP (Theorem 2) and Slicing (Lemma 3) (line 161).**
   - *Checked.* Fix $\tau > 1/c$ and $\sigma \in (0, 1/c)$, and set $t = \frac{c(1+\sigma)}{1+\tau} < c$. For fixed $u$ with $(pu)$ equidistributed, we work in the open chart $(0,1)^c \subset \mathbb{T}^c$ with a lift $\widetilde{\beta}_p \in [0,1)^c$ of $g(pu)$.
   - **Patch 2 (Euclidean chart constants and boundary residues):**
     1. If $\operatorname{dist}$ on $(S^1)^d$ is the chord metric rather than flat $d_{\mathbb{T}}$, the shrunk Euclidean ball radius must be $r_p = a' p^{-(1+\tau)}$ with $a' = A/(2\pi)$ (or $a' = A$ for $d_{\mathbb{T}}$). Then the inflated radius $(r_p)^{t/c} = (a')^{t/c} p^{-(1+\sigma)}$ contains the box $\{v : \|pv - \beta_p\|_{\mathbb{T},\infty} < a'' p^{-\sigma}\}$ provided $a'' < (a')^{t/c}/\sqrt{c}$.
     2. If $\widetilde{\beta}_p$ lies in $[0,1)^c$, restricting $m$ strictly to $\{0,\dots,p-1\}^c$ can miss points $v \in (0,1)^c$ near $\partial [0,1]^c$ when $pv$ wraps across $0 \pmod 1$. Instead, allow $m \in \{-1, 0, \dots, p\}^c$ (or apply Beresnevich–Velani Theorem 3 directly on the Ahlfors $c$-regular space $\mathbb{T}^c$).
   - *Checked.* With Patch 2, the inflated limsup set has full $\mathcal{L}^c$-measure in every ball inside $(0,1)^c$, and $r_p \to 0$. Thus Beresnevich–Velani (2006, *Ann. Math.*, Theorem 2) with dimension function $f(r) = r^t$ ($r^{-c} f(r) = r^{t-c}$ decreasing) gives $\mathcal{H}^t(\text{slice}_u) = \mathcal{H}^t((0,1)^c) = \infty$.
   - **Patch 3 (Borel contrapositive of BV Lemma 3 and $s=0$ case):**
     Explicitly state that $\mathcal{R}_{\tau,A}(S) \cap (0,1)^d$ is Borel ($G_\delta$) and apply Beresnevich–Velani (`math/0507369`, Lemma 3) in contrapositive form: if $\mathcal{H}^{s+t}(A) < \infty$, then $\mathcal{H}^t(A_u) < \infty$ for $\mathcal{L}^s$-a.e. $u$; hence $\mathcal{H}^t(A_u) = \infty$ for $\mathcal{L}^s$-a.e. $u$ forces $\mathcal{H}^{s+t}(A) = \infty$, so $\dim_{\mathrm{H}} \mathcal{R}_{\tau,A}(S) \ge s + t$. (For $s=0$, $c=d$, omit Fubini and slicing and apply BV Theorem 2 directly on $(0,1)^d$.) Letting $\sigma \uparrow 1/c$ yields $s + \frac{c+1}{1+\tau}$.

5. **Critical exponent $\tau = 1/c$ and exact-hit removal (lines 144, 161).**
   - *Checked.* By monotonicity, $\mathcal{R}_{\tau',A}(S) \subseteq \mathcal{R}_{1/c,A}(S)$ for all $\tau' > 1/c$, so $\dim_{\mathrm{H}} \mathcal{R}_{1/c,A}(S) \ge \sup_{\tau' > 1/c} \bigl(s + \frac{c+1}{1+\tau'}\bigr) = s + c = d$.
   - *Checked.* Multiplication by $q$ on $\mathbb{T}^d$ is a $q^d$-to-$1$ local similarity, so each exact-hit preimage $m_q^{-1}(S)$ has Hausdorff dimension $s$ and Lebesgue measure $0$. By countable stability, the union $E_{\mathrm{exact}}$ of all exact hits has dimension $s$ and measure $0$. Since $c = d - s \ge 1$ and $\tau < \infty$, we have $\min\{d, s + \frac{c+1}{1+\tau}\} > s$, so removing $E_{\mathrm{exact}}$ preserves both dimension and conullity/nullity.

---

## Audit 3: Opus A's Gauge Metric $d_{\mathrm{op}}$ and Aomoto Cap-Product Identification

### Part 3(a): The $d_{\mathrm{op}}$ Gauge Metric (`memos/round1_claude-opus-a.md`, §3)

**Verdict: PASS.** All claims and explicit constants in Gates 1 and 5(a)–(c) are **PROVED**.

1. **Metric axioms on gauge classes.** Let $\mathcal{G} = U(1)^{|V|} \times U(1)^{|E|}$ act on $\mathbb{C}^{|V|\times|E|}$ by $(U_0, U_1)\cdot M = U_0 M U_1^*$. Because the operator norm is unitarily invariant and $\mathcal{G}$ is compact, $d_{\mathrm{op}}([M],[M']) = \min_{g \in \mathcal{G}} \|M - g\cdot M'\|_{\mathrm{op}}$ is a genuine metric on $\mathcal{G}$-orbits.

2. **Loopless parallel edges and the $U_1$ edge phase.**
   Let $G$ be a finite connected loopless multigraph ($s(e) \neq t(e)$ for every $e \in E$). Each edge $e$ indexes a **distinct column** of $\partial^y$, even when parallel edges share endpoints. In column $e$ (for $e : s \to t$), row $t$ has entry $+1$, row $s$ has entry $-h_e(y)$, and all other rows are $0$ (because $s \neq t$).
   For $U_0 = \operatorname{diag}(\phi_v)_{v\in V}$ and $U_1 = \operatorname{diag}(\psi_e)_{e\in E}$ minimizing $\|\partial^y - U_0 \partial^{y'} U_1^*\|_{\mathrm{op}} = \delta$, every matrix entry has modulus at most $\delta$:
   - From row $t$, column $e$: $|1 - \phi_t \overline{\psi_e}| \le \delta$.
   - From row $s$, column $e$: $|h_e(y) - \phi_s \overline{\psi_e} h_e(y')| \le \delta$.
   Since $|\phi_t| = |\phi_s| = |h_e(y')| = 1$, we have $|\overline{\psi_e} - \overline{\phi_t}| = |\phi_t \overline{\psi_e} - 1| \le \delta$, and therefore
   $$|h_e(y) - \overline{\phi_t}\phi_s h_e(y')| \le |h_e(y) - \phi_s \overline{\psi_e} h_e(y')| + |\phi_s h_e(y')|\,|\overline{\psi_e} - \overline{\phi_t}| \le 2\delta.$$
   For a backward traversal of $e$ (holonomy $\overline{h_e(y)}$), conjugation preserves the bound: $|\overline{h_e(y)} - \phi_t \overline{\phi_s}\overline{h_e(y')}| \le 2\delta$. Around any closed walk $v_0 \to v_1 \to \dots \to v_k = v_0$, the vertex phases telescope to $\prod_{j=1}^k (\phi_{v_{j-1}}\overline{\phi_{v_j}}) = |\phi_{v_0}|^2 = 1$.

3. **Gate 5 constants.**
   - *Upper bound:* In the spanning-tree gauge ($\alpha = 0$ on $T$), tree columns of $\partial^y - \partial^{y'}$ vanish and each non-tree column $e_i$ has one nonzero entry of size $|e^{2\pi i \langle \gamma_i, y-y'\rangle} - 1| \le 2\pi |\gamma_i|\,d_{\mathbb{T}}(y,y')$. Hence $\|\partial^y - \partial^{y'}\|_{\mathrm{op}} \le \|\partial^y - \partial^{y'}\|_F \le 2\pi A\, d_{\mathbb{T}}(y,y')$.
   - *Lower bound:* Each fundamental cycle has length $\le |V|$. Unimodular telescoping gives $|e^{2\pi i \langle \gamma_i, y\rangle} - e^{2\pi i \langle \gamma_i, y'\rangle}| \le 2|V|\delta$. Then $|e^{2\pi i\theta} - 1| \ge 4\|\theta\|_{\mathbb{R}/\mathbb{Z}}$ gives $\|\langle \gamma_i, y-y'\rangle\|_{\mathbb{R}/\mathbb{Z}} \le |V|\delta/2$, and $e_j = \sum_i m_{ji}\gamma_i$ yields $d_{\mathbb{T}}(y,y') \le \frac{1}{2}M|V|\delta$.
   - *Gate 5(b)–(c):* The closed walk of length $L \le 2|V|-1$ traverses each edge at most twice, giving $|1-h_i|^2|\psi_v|^2 \le 2L\langle\psi,\Delta\psi\rangle \le 4|V|\langle\psi,\Delta\psi\rangle$. Combining with $|\psi_v|^2 \ge 1/|V|$ and Gate 5(a) recovers every displayed constant in §3 of Opus A's memo. (When $y'=0$, loops give $|1-h_e(y)| \le \delta$ directly, so Gate 5(c) also holds with loops.)

---

### Part 3(b): Self-Contained Cellular Proof of the Aomoto Cap-Product Identification (`memos/round1_claude-opus-a.md`, §5.2)

**Verdict: PASS-WITH-PATCH.** Below is a complete, self-contained cellular proof of $c_\xi = \pm 2\pi i (\cdot \cap \vartheta^* \xi)$ (**PROVED**), closing the `UNVERIFIED` label in §5.2. One minor patch is needed in the non-1-formality corollary (line 406).

#### Theorem (Cellular Cap-Product Identification, PROVED)
*Let $K$ be a connected finite CW complex with $\pi = \pi_1(K, v_0)$, surjective homomorphism $\vartheta: \pi \to \mathbb{Z}^d$, and real direction $\xi \in \mathbb{R}^d$. Define $\partial_k^{t\xi}$ via the local system $\rho_{t\xi}(g) = e^{2\pi i t \chi_\xi(g)}$ (or $e^{-2\pi i t \chi_\xi(g)}$), where $\chi_\xi(g) = \langle \vartheta(g), \xi \rangle$. Then the homology map $c_\xi = [\partial'_\bullet(0)] : H_k(K; \mathbb{C}) \to H_{k-1}(K; \mathbb{C})$ satisfies*
$$c_\xi([z]) = \pm 2\pi i \bigl([z] \cap \vartheta^* \xi\bigr) \qquad \text{for all } k \ge 1 \text{ and } [z] \in H_k(K; \mathbb{C}),$$
*with a single global sign independent of $k$ and $[z]$.*

#### Proof
1. **Universal cover and twisting commutator.** Fix one cellular lift $\widetilde{e}_\alpha^k$ in the universal cover $p : \widetilde{K} \to K$ for each cell $e_\alpha^k$ of $K$. Then $\{g\cdot \widetilde{e}_\alpha^k : g \in \pi\}$ is a $\mathbb{Z}$-basis of $C_k(\widetilde{K})$. Write $\partial_{\widetilde{K}} \widetilde{e}_\alpha^k = \sum_{\beta, g} n_{\alpha,\beta,g} (g \cdot \widetilde{e}_\beta^{k-1})$. Define the $\mathbb{C}$-linear operator $M_\psi : C_\bullet(\widetilde{K}; \mathbb{C}) \to C_\bullet(\widetilde{K}; \mathbb{C})$ by
   $$M_\psi(g \cdot \widetilde{e}_\alpha^k) := \chi_\xi(g)\,(g \cdot \widetilde{e}_\alpha^k).$$
   For any $h \in \pi$ and chain $c \in C_\bullet(\widetilde{K}; \mathbb{C})$, the additivity $\chi_\xi(hg) = \chi_\xi(h) + \chi_\xi(g)$ gives $M_\psi(h\cdot c) = h\cdot M_\psi(c) + \chi_\xi(h)(h\cdot c)$. Because $\partial_{\widetilde{K}}$ commutes with $h$, the commutator $[M_\psi, \partial_{\widetilde{K}}] := M_\psi \partial_{\widetilde{K}} - \partial_{\widetilde{K}} M_\psi$ is $\pi$-equivariant. Under the augmentation projection $\pi_{\mathrm{triv}} : C_\bullet(\widetilde{K}; \mathbb{C}) \to C_\bullet(K; \mathbb{C})$ ($g \cdot \widetilde{e}_\alpha^k \mapsto e_\alpha^k$), we have $M_\psi(\widetilde{e}_\alpha^k) = 0$ and hence
   $$\pi_{\mathrm{triv}}\bigl([M_\psi, \partial_{\widetilde{K}}](\widetilde{e}_\alpha^k)\bigr) = \sum_{\beta, g} n_{\alpha,\beta,g}\,\chi_\xi(g)\,e_\beta^{k-1} = \pm \frac{1}{2\pi i} \partial'_k(0)(e_\alpha^k),$$
   where the sign depends only on whether $\rho_{t\xi}(g) = e^{\pm 2\pi i t \chi_\xi(g)}$. Thus $[M_\psi, \partial_{\widetilde{K}}]$ descends to $\pm \frac{1}{2\pi i} \partial'_\bullet(0)$ on $C_\bullet(K; \mathbb{C})$.

2. **A cellular cocycle representing $\vartheta^*\xi$.** Define $\varphi \in C^0(\widetilde{K}; \mathbb{R})$ on $0$-cells by $\varphi(g\cdot \widetilde{e}_\alpha^0) := \chi_\xi(g)$ (and $0$ in degrees $\ge 1$). For any $0$-chain $c$, $\varphi(h\cdot c) = \varphi(c) + \chi_\xi(h)\varepsilon(c)$, where $\varepsilon(g\cdot \widetilde{e}_\alpha^0) = 1$ is the augmentation. Since every $1$-cell $\sigma$ of $\widetilde{K}$ satisfies $\varepsilon(\partial_{\widetilde{K}}\sigma) = 0$, the coboundary $\omega := \varphi \circ \partial_{\widetilde{K}} \in C^1(\widetilde{K}; \mathbb{R})$ is $\pi$-invariant and descends to a cellular $1$-cocycle $\omega \in C^1(K; \mathbb{R})$. Around any loop $\gamma$ based at $v_0$ representing $g \in \pi$, its lift $\widetilde{\gamma}$ satisfies $\partial_{\widetilde{K}} \widetilde{\gamma} = g^{\pm 1}\widetilde{v}_0 - \widetilde{v}_0$, so $\omega(\gamma) = \pm \chi_\xi(g)$. Hence $[\omega] = \pm \vartheta^*\xi$ in $H^1(K; \mathbb{R})$.

3. **Equivariant cellular diagonal.** Let $\Delta : K \to K \times K$ be a cellular approximation of $\operatorname{diag}_K$ fixing $K^{(0)}$, via a homotopy $H_{\mathrm{diag}} : K \times I \to K \times K$. Lift $H_{\mathrm{diag}}$ to $\widetilde{H}_{\mathrm{diag}} : \widetilde{K} \times I \to \widetilde{K} \times \widetilde{K}$ starting at $\operatorname{diag}_{\widetilde{K}}$; by unique path lifting, its $t=1$ slice $\widetilde{\Delta} : \widetilde{K} \to \widetilde{K} \times \widetilde{K}$ is $\pi$-equivariant for the diagonal action. Write $\widetilde{\Delta}(\sigma) = \sum \sigma_{(1)} \otimes \sigma_{(2)}$ on $C_\bullet(\widetilde{K})$. Projecting $H_{\mathrm{diag}}$ onto the second factor and applying relative cellular approximation gives a cellular homotopy $\mathrm{id}_K \simeq p_2 \circ \Delta$, whose lift yields a $\pi$-equivariant chain homotopy $\widetilde{H} : C_\bullet(\widetilde{K}) \to C_{\bullet+1}(\widetilde{K})$ such that
   $$G_0 := (\varepsilon \otimes \mathrm{id}) \circ \widetilde{\Delta} = \mathrm{id} + \partial_{\widetilde{K}}\widetilde{H} + \widetilde{H}\partial_{\widetilde{K}}.$$

4. **Chain-homotopy comparison.** Define $F : C_k(\widetilde{K}; \mathbb{C}) \to C_k(\widetilde{K}; \mathbb{C})$ by $F := (\varphi \otimes \mathrm{id}) \circ \widetilde{\Delta}$. Then:
   - *Equivariance cancellation:* $F(h\cdot \sigma) = h\cdot F(\sigma) + \chi_\xi(h)\,h\cdot G_0(\sigma)$, while $(M_\psi G_0)(h\cdot\sigma) = h\cdot (M_\psi G_0)(\sigma) + \chi_\xi(h)\,h\cdot G_0(\sigma)$. Hence $D_0 := F - M_\psi \circ G_0$ is **strictly $\pi$-equivariant** and descends to $\overline{D}_0 : C_\bullet(K; \mathbb{C}) \to C_\bullet(K; \mathbb{C})$.
   - *Commutator with $\partial_{\widetilde{K}}$:* Because $\varphi$ vanishes in degrees $\ge 1$, applying $\varphi \otimes \mathrm{id}$ to $\widetilde{\Delta}(\partial_{\widetilde{K}}\sigma) = \sum \bigl(\partial_{\widetilde{K}}\sigma_{(1)} \otimes \sigma_{(2)} + (-1)^{\deg\sigma_{(1)}} \sigma_{(1)} \otimes \partial_{\widetilde{K}}\sigma_{(2)}\bigr)$ gives
     $$(F \partial_{\widetilde{K}} - \partial_{\widetilde{K}} F)(\sigma) = \sum_{\deg \sigma_{(1)} = 1} \varphi(\partial_{\widetilde{K}}\sigma_{(1)})\,\sigma_{(2)} = \sum_{\deg \sigma_{(1)} = 1} \omega(\sigma_{(1)})\,\sigma_{(2)}.$$
   Since $G_0 \partial_{\widetilde{K}} = \partial_{\widetilde{K}} G_0$, descending $[D_0, \partial_{\widetilde{K}}] = [F, \partial_{\widetilde{K}}] - [M_\psi, \partial_{\widetilde{K}}] \circ G_0$ to $C_\bullet(K; \mathbb{C})$ gives
   $$\overline{D}_0 \partial_K - \partial_K \overline{D}_0 = (\cdot \cap_{\mathrm{cell}} \omega) \mp \frac{1}{2\pi i} \partial'_\bullet(0) \circ \overline{G}_0,$$
   where $(\cdot \cap_{\mathrm{cell}} \omega)$ is the cellular cap product $(\omega \otimes \mathrm{id})\Delta_*$ (which agrees on homology with the singular cap product up to convention sign). On any $k$-cycle $z$, $\overline{D}_0 \partial_k z - \partial_k \overline{D}_0 z = -\partial_k(\overline{D}_0 z)$ is a boundary, and $[\overline{G}_0 z] = [z]$ since $\overline{G}_0 \simeq \mathrm{id}$. Passing to $H_\bullet(K; \mathbb{C})$ proves $c_\xi = \pm 2\pi i (\cdot \cap \vartheta^* \xi)$. $\blacksquare$

#### Patch for §5.2 Perturbation & DPS Corollary
- *Schur complement check:* The expansion $\lambda_{\min}(\Delta_k^{t\xi}) = t^2 \mu_k(\xi) + O(t^3)$ with $\mu_k(\xi) = \lambda_{\min}(c_\xi^* c_\xi + c_\xi c_\xi^*)$ holds whenever $H_k(K;\mathbb{C}) \neq 0$, because $(I - \Pi_{\operatorname{im} D_0}) D_1 P$ splits orthogonally into $\Pi_{\mathcal{H}_{k-1}}\partial'_k|_H = c_\xi$ and $\Pi_{\mathcal{H}_{k+1}}(\partial'_{k+1})^*|_H = c_\xi^*$. By universal coefficients over $\mathbb{C}$, $\mu_k(\xi) = 0 \iff H_k(H_\bullet, c_\xi) \neq 0 \iff H^k(H^\bullet, \cup \vartheta^*\xi) \neq 0 \iff \vartheta^*\xi \in \mathcal{R}^k_1(K)$.
- **Patch 4 (Hypotheses in the non-1-formality criterion, line 406):**
  The criterion "Suppose that $\Sigma_1 = \{0\}$ near $0$ but some ray has exponent $\ge 2$" requires two explicit conditions so that $r_1(\xi) \ge 2$ contradicts 1-formality via Dimca–Papadima–Suciu (`arXiv:0902.1250`, Theorem A):
  1. $\Sigma_1$ must denote the **absolute** rank-1 jump locus $\{y \in \mathbb{T}^d : b_1(K; \mathcal{L}_y) \ge 1\}$ (equivalently, generic $b_1 = 0$), rather than jumps relative to a positive generic $b_1^{\mathrm{gen}} \ge 1$. Under $b_1(K; \mathcal{L}_{t\xi}) = 0$ for small $t \neq 0$, $g_1(t\xi) = \min(F_1(t\xi)^{-1}, F_0(t\xi)^{-1}) \le F_1(t\xi)^{-1} = O(t^2)$ forces $\mu_1(\xi) = 0$.
  2. One needs $\vartheta^*\xi \neq 0$ in $H^1(K;\mathbb{R})$ (automatic whenever $\vartheta : \pi_1(K) \to \mathbb{Z}^d$ is surjective and $\xi \neq 0$). Then $\exp(2\pi i t \vartheta^*\xi) \in \mathcal{V}_1^1(K) \cap \mathbb{T}^d$ for small real $t$ if $\pi_1(K)$ were 1-formal, contradicting $\Sigma_1^{\mathrm{abs}} = \{0\}$ near $0$.
  *(Editorial note: in §5.3 and `round1_claude-opus-a_checks.py`, the matrix `d2` is stored as the transpose $\partial_2^T$ with rows as 2-cell boundaries; the nonzero singular values are unaffected.)*
